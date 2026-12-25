/// Mimo — Note remote datasource (Supabase).
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/models/note_asset.dart';

class NoteRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();

  /// Yeni bir not gönderir (notes + note_assets).
  Future<Note> sendNote({
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    DateTime? expirationDate,
  }) async {
    final response = await _supabase.client.from('notes').insert({
      'sender_id': senderId,
      'recipient_id': recipientId,
      'type': type.value,
      'content': content,
      'image_url': imageUrl,
      'expiration_date': expirationDate?.toUtc().toIso8601String(),
      'delivery_status': 'sent',
    }).select().single();

    return Note.fromJson(response);
  }

  /// Kullanıcıya ait notları getirir (gönderilen + alınan).
  Future<List<Note>> getNotesForUser(String userId) async {
    final response = await _supabase.client
        .from('notes')
        .select()
        .or('sender_id.eq.$userId,recipient_id.eq.$userId')
        .order('created_at', ascending: false);

    return (response as List).map((e) => Note.fromJson(e)).toList();
  }

  /// Notun delivery status'ını günceller.
  Future<void> updateDeliveryStatus({
    required String noteId,
    required DeliveryStatus status,
  }) async {
    final updates = <String, dynamic>{
      'delivery_status': status.value,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (status == DeliveryStatus.delivered) {
      updates['delivered_at'] = DateTime.now().toUtc().toIso8601String();
    }
    if (status == DeliveryStatus.seen) {
      updates['seen_at'] = DateTime.now().toUtc().toIso8601String();
    }

    await _supabase.client
        .from('notes')
        .update(updates)
        .eq('id', noteId);
  }

  /// Not varlığını (asset) ekler.
  Future<NoteAsset> addNoteAsset({
    required String noteId,
    required String assetUrl,
    required AssetType assetType,
  }) async {
    final response = await _supabase.client.from('note_assets').insert({
      'note_id': noteId,
      'asset_url': assetUrl,
      'asset_type': assetType.value,
    }).select().single();

    return NoteAsset.fromJson(response);
  }

  /// Notlara gerçek zamanlı abone olur (Supabase Realtime).
  Stream<List<Note>> subscribeToNotes(String userId) {
    return _supabase.client
        .from('notes')
        .stream(primaryKey: ['id'])
        .eq('recipient_id', userId)
        .map((event) {
          return (event as List).map((e) => Note.fromJson(e)).toList();
        });
  }
}
