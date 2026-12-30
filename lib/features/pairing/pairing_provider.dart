library pairing_provider;

/// Mimo — Pairing state management (Riverpod).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/data/repositories/pairing_repository.dart';
import 'package:mimo/data/models/relationship.dart';
import 'package:mimo/data/models/invitation.dart';
import 'package:mimo/data/models/profile.dart';
import 'package:mimo/data/datasources/profile_remote.dart';
import 'package:mimo/data/datasources/relationship_remote.dart';
import 'package:mimo/features/authentication/auth_provider.dart';

/// Kullanıcının ilişkileri provider'ı.
final relationshipsProvider = StreamProvider.family<List<Relationship>, String>(
  (ref, userId) {
    return RelationshipRemoteDataSource().subscribeToRelationships(userId);
  },
);

final connectedPeopleProvider =
    StreamProvider.family<List<ConnectedPerson>, String>((ref, userId) {
      final profileCache = <String, Profile?>{};
      return ref.watch(relationshipsProvider(userId).stream).asyncMap((
        relationships,
      ) async {
        final active = relationships.where((r) => r.isActive).toList();
        final profileRemote = ProfileRemoteDataSource();
        final otherUserIds = active
            .map((relationship) => relationship.otherUserId(userId))
            .toSet();
        await Future.wait([
          ...otherUserIds.where((id) => !profileCache.containsKey(id)).map((
            id,
          ) async {
            try {
              profileCache[id] = await profileRemote.getProfile(id);
            } catch (_) {
              profileCache[id] = null;
            }
          }),
        ]);
        return active
            .map((relationship) {
              final otherUserId = relationship.otherUserId(userId);
              return ConnectedPerson(
                currentUserId: userId,
                relationship: relationship,
                profile: profileCache[otherUserId],
              );
            })
            .toList(growable: false);
      });
    });

class ConnectedPerson {
  const ConnectedPerson({
    required this.currentUserId,
    required this.relationship,
    required this.profile,
  });

  final String currentUserId;
  final Relationship relationship;
  final Profile? profile;
  String get userId => relationship.otherUserId(currentUserId);
  String get nickname => profile?.nickname ?? 'Bağlantın';
}

/// İki kullanıcı arasında aktif ilişki olup olmadığını kontrol eder.
final activeRelationshipFutureProvider =
    FutureProvider.family<Relationship?, Map<String, String>>((ref, ids) async {
      final repo = ref.watch(pairingRepositoryProvider);
      return await repo.getActiveRelationship(ids['userAId']!, ids['userBId']!);
    });

/// Pairing notifier — davet/create/accept/disconnect/block işlemleri.
class PairingNotifier extends StateNotifier<AsyncValue<void>> {
  final PairingRepository _repository;

  PairingNotifier(this._repository) : super(const AsyncValue.data(null));

  /// Yeni davet kodu oluşturur.
  Future<Invitation?> createInvitation({
    required String inviterId,
    required String code,
    required DateTime expiresAt,
  }) async {
    state = const AsyncValue.loading();
    try {
      final invitation = await _repository.createInvitation(
        inviterId: inviterId,
        code: code,
        expiresAt: expiresAt,
      );
      state = const AsyncValue.data(null);
      return invitation;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Daveti koda göre getirir.
  Future<Invitation?> getInvitationByCode(String code) async {
    state = const AsyncValue.loading();
    try {
      final invitation = await _repository.getInvitationByCode(code);
      state = const AsyncValue.data(null);
      return invitation;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Daveti kabul eder ve ilişkiyi aktifleştirir.
  Future<bool> acceptInvitation({
    required String invitationId,
    required String inviteeId,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.acceptInvitation(
        invitationId: invitationId,
        inviteeId: inviteeId,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Daveti reddeder.
  Future<bool> rejectInvitation(String invitationId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.rejectInvitation(invitationId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Bağlantıyı keser.
  Future<bool> disconnect(String relationshipId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.disconnect(relationshipId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Kullanıcıyı engeller.
  Future<bool> block(String relationshipId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.block(relationshipId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final pairingNotifierProvider =
    StateNotifierProvider<PairingNotifier, AsyncValue<void>>((ref) {
      final repo = ref.watch(pairingRepositoryProvider);
      return PairingNotifier(repo);
    });
