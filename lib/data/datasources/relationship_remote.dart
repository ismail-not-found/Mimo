library relationship_remote;

import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/relationship.dart';

class RelationshipRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();

  /// Kullanıcının aktif (veya bekleyen) ilişkilerini getirir.
  Future<List<Relationship>> getRelationships(String userId) async {
    final response = await _supabase.client
        .from('relationships')
        .select()
        .or('user_a_id.eq.$userId,user_b_id.eq.$userId')
        .order('created_at', ascending: false);

    return (response as List).map((e) => Relationship.fromJson(e)).toList();
  }

  Stream<List<Relationship>> subscribeToRelationships(String userId) {
    return _supabase.client
        .from('relationships')
        .stream(primaryKey: ['id'])
        .map((rows) {
          final relationships = rows
              .map((row) => Relationship.fromJson(row))
              .toList();
          relationships.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return relationships;
        });
  }

  /// İki kullanıcı arasında aktif ilişki var mı?
  Future<Relationship?> getActiveRelationship(
    String userAId,
    String userBId,
  ) async {
    final response = await _supabase.client
        .from('relationships')
        .select()
        .or(
          '(and(user_a_id.eq.$userAId,user_b_id.eq.$userBId),'
          'and(user_a_id.eq.$userBId,user_b_id.eq.$userAId))',
        )
        .eq('status', 'active')
        .maybeSingle();

    if (response == null) return null;
    return Relationship.fromJson(response);
  }

  /// Yeni bağlantı oluşturur (durum: pending).
  Future<Relationship> createRelationship({
    required String userAId,
    required String userBId,
  }) async {
    final response = await _supabase.client
        .from('relationships')
        .insert({
          'user_a_id': userAId,
          'user_b_id': userBId,
          'status': 'pending',
        })
        .select()
        .single();

    return Relationship.fromJson(response);
  }

  /// İlişki durumunu günceller (active / disconnected / blocked).
  Future<void> updateStatus(String relationshipId, String status) async {
    await _supabase.client
        .from('relationships')
        .update({
          'status': status,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', relationshipId);
  }

  /// Bağlantıyı keser (disconnected).
  Future<void> disconnect(String relationshipId) async {
    await updateStatus(relationshipId, 'disconnected');
  }

  /// Engeller (blocked).
  Future<void> block(String relationshipId) async {
    await updateStatus(relationshipId, 'blocked');
  }
}
