library invitation_notifier;

/// Mimo — Invitation state management (Riverpod).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/invitation.dart';
import 'package:mimo/data/repositories/pairing_repository.dart';
import 'package:mimo/features/authentication/auth_provider.dart';

class InvitationNotifier extends StateNotifier<AsyncValue<List<Invitation>>> {
  final PairingRepository _repository;

  InvitationNotifier(this._repository) : super(const AsyncValue.data([]));

  String? get _inviterId => SupabaseService().currentUserId;

  /// Kullanıcının gönderdiği davetleri yükler.
  Future<void> loadInvitations() async {
    state = const AsyncValue.loading();
    try {
      final inviterId = _inviterId;
      if (inviterId == null) {
        state = const AsyncValue.data([]);
        return;
      }
      final invitations = await _repository.getInvitationsByInviter(inviterId);
      state = AsyncValue.data(invitations);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Yeni bir davet kodu oluşturur.
  Future<void> createInvitation({
    required String code,
    required DateTime expiresAt,
  }) async {
    final previous = state.value ?? const <Invitation>[];
    state = const AsyncValue.loading();
    try {
      final inviterId = _inviterId;
      if (inviterId == null) throw Exception('Kullanıcı oturumu bulunamadı');
      final invitation = await _repository.createInvitation(
        inviterId: inviterId,
        code: code,
        expiresAt: expiresAt,
      );
      state = AsyncValue.data([...previous, invitation]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Daveti koda göre doğrular (dönüş: invitation veya null).
  Future<Invitation?> getInvitationByCode(String code) async {
    return await _repository.getInvitationByCode(code);
  }

  /// Daveti kabul eder: invitee'yi atar ve ilişkiyi oluşturur.
  Future<void> acceptInvitation({
    required String invitationId,
    required String inviteeId,
  }) async {
    final previous = state.value ?? const <Invitation>[];
    state = const AsyncValue.loading();
    try {
      await _repository.acceptInvitation(
        invitationId: invitationId,
        inviteeId: inviteeId,
      );
      state = AsyncValue.data(previous);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Daveti reddeder.
  Future<void> rejectInvitation(String invitationId) async {
    final previous = state.value ?? const <Invitation>[];
    state = const AsyncValue.loading();
    try {
      await _repository.rejectInvitation(invitationId);
      state = AsyncValue.data(
        previous.where((invitation) => invitation.id != invitationId).toList(),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final invitationNotifierProvider =
    StateNotifierProvider<InvitationNotifier, AsyncValue<List<Invitation>>>((
      ref,
    ) {
      return InvitationNotifier(ref.watch(pairingRepositoryProvider));
    });
