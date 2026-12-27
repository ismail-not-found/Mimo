library invitation_remote;

import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/invitation.dart';

class InvitationRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();

  /// Yeni davet oluşturur.
  Future<Invitation> createInvitation({
    required String inviterId,
    required String code,
    required DateTime expiresAt,
  }) async {
    final response = await _supabase.client
        .from('invitations')
        .insert({
          'code': code,
          'inviter_id': inviterId,
          'status': 'pending',
          'expires_at': expiresAt.toUtc().toIso8601String(),
        })
        .select()
        .single();

    return Invitation.fromJson(response);
  }

  /// Koda göre daveti getirir.
  Future<Invitation?> getInvitationByCode(String code) async {
    final response = await _supabase.client.rpc(
      'lookup_invitation_by_code',
      params: {'p_code': code.trim().toUpperCase()},
    );

    if (response == null) return null;
    return Invitation.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Kullanıcının gönderdiği davetleri getirir.
  Future<List<Invitation>> getInvitationsByInviter(String inviterId) async {
    final response = await _supabase.client
        .from('invitations')
        .select()
        .eq('inviter_id', inviterId)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Invitation.fromJson(e)).toList();
  }

  /// Daveti kabul eder: invitee'yi atar, ilişkiyi oluşturur.
  Future<void> acceptInvitation({
    required String invitationId,
    required String inviteeId,
  }) async {
    if (_supabase.currentUserId != inviteeId) {
      throw StateError(
        'Davet yalnızca oturumdaki kullanıcı tarafından kabul edilebilir.',
      );
    }
    await _supabase.client.rpc(
      'accept_invitation',
      params: {'p_invitation_id': invitationId},
    );
  }

  /// Daveti reddeder.
  Future<void> rejectInvitation(String invitationId) async {
    await _supabase.client
        .from('invitations')
        .update({'status': 'rejected'})
        .eq('id', invitationId);
  }
}
