library pairing_provider;

/// Mimo — Pairing state management (Riverpod).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/data/repositories/pairing_repository.dart';
import 'package:mimo/data/datasources/relationship_remote.dart';
import 'package:mimo/data/datasources/invitation_remote.dart';
import 'package:mimo/data/models/relationship.dart';
import 'package:mimo/data/models/invitation.dart';

/// Pairing repository provider.
final pairingRepositoryProvider = Provider<PairingRepository>((ref) {
  return PairingRepository(
    relationshipRemote: RelationshipRemoteDataSource(),
    invitationRemote: InvitationRemoteDataSource(),
  );
});

/// Kullanıcının ilişkileri provider'ı.
final relationshipsProvider = StreamProvider.family<List<Relationship>, String>((ref, userId) async* {
  // Supabase Realtime yerine şu an polling ile basit bir stream
  final repo = ref.watch(pairingRepositoryProvider);
  final relationships = await repo.getRelationships(userId);
  yield relationships;
});

/// İki kullanıcı arasında aktif ilişki olup olmadığını kontrol eder.
final activeRelationshipFutureProvider =
    FutureProvider.family<Relationship?, Map<String, String>>((ref, ids) async {
  final repo = ref.watch(pairingRepositoryProvider);
  return await repo.getActiveRelationship(ids['userAId']!, ids['userBId']!);
});

/// Gelen bekleyen davetler (henüz invitee atanmamış).
final pendingInvitationsProvider = FutureProvider<List<Invitation>>((ref) async {
  final repo = ref.watch(pairingRepositoryProvider);
  return await repo.getPendingInvitationsForInvitee();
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

final pairingNotifierProvider = StateNotifierProvider<PairingNotifier, AsyncValue<void>>(
  (ref) {
    final repo = ref.watch(pairingRepositoryProvider);
    return PairingNotifier(repo);
  },
);
