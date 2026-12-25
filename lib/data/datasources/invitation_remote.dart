library invitation_remote;

/// Mimo — Invitation remote datasource (Supabase).
import 'package:supabase_flutter/supabase_flutter.dart';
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
    final response = await _supabase.client.from('invitations').insert({
      'code': code,
      'inviter_id': inviterId,
      'status': 'pending',
      'expires_at': expiresAt.toUtc().toIso8601String(),
    }).select().single();

    return Invitation.fromJson(response);
  }

  /// Koda göre daveti getirir.
  Future<Invitation?> getInvitationByCode(String code) async {
    final response = await _supabase.client
        .from('invitations')
        .select()
        .eq('code', code)
        .maybeSingle();

    if (response == null) return null;
    return Invitation.fromJson(response);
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

  /// Kullanıcının gelen davetlerini getirir (henüz invitee atanmamışlar).
  Future<List<Invitation>> getPendingInvitationsForInvitee() async {
    final userId = _supabase.currentUserId;
    if (userId == null) return [];

    final response = await _supabase.client
        .from('invitations')
        .select()
        .filter('invitee_id', 'is', null)
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    return (response as List).map((e) => Invitation.fromJson(e)).toList();
  }

  /// Daveti kabul eder: invitee'yi atar, ilişkiyi oluşturur.
  Future<void> acceptInvitation({
    required String invitationId,
    required String inviteeId,
  }) async {
    final invitation = await _supabase.client
        .from('invitations')
        .select()
        .eq('id', invitationId)
        .single();

    final inviterId = invitation['inviter_id'] as String;

    // İlişki oluştur
    final relationship = await _supabase.client.from('relationships').insert({
      'user_a_id': inviterId,
      'user_b_id': inviteeId,
      'status': 'active',
    }).select().single();

    // Daveti güncelle
    await _supabase.client.from('invitations').update({
      'invitee_id': inviteeId,
      'status': 'accepted',
      'accepted_at': DateTime.now().toUtc().toIso8601String(),
      'relationship_id': relationship['id'],
    }).eq('id', invitationId);
  }

  /// Daveti reddeder.
  Future<void> rejectInvitation(String invitationId) async {
    await _supabase.client
        .from('invitations')
        .update({'status': 'rejected'})
        .eq('id', invitationId);
  }
}
