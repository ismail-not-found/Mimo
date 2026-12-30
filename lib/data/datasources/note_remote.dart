/// Mimo — Note remote datasource (Supabase).
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/models/note_asset.dart';

class NoteRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();
  final Map<String, _CachedSignedUrl> _signedImageUrls = {};

  /// Yeni bir not gönderir (notes + note_assets).
  Future<Note> sendNote({
    String? noteId,
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    String backgroundColor = '#FEFBF4',
    Uint8List? imageBytes,
    DateTime? expirationDate,
  }) async {
    if (noteId != null) {
      final existing = await getNoteById(noteId);
      if (existing != null) {
        if (existing.senderId != senderId ||
            existing.recipientId != recipientId) {
          throw StateError('Not kimliği başka bir gönderim için kullanılmış.');
        }
        return existing;
      }
    }

    if (imageBytes != null) {
      final path = '$senderId/${DateTime.now().microsecondsSinceEpoch}.png';
      await _supabase.client.storage
          .from('note-images')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(
              contentType: 'image/png',
              // Each image gets a unique path. Avoid upsert because Storage
              // requires SELECT and UPDATE policies for upsert requests.
              upsert: false,
            ),
          );
      imageUrl = path;
    }

    final response = await _supabase.client
        .from('notes')
        .insert({
          if (noteId != null) 'id': noteId,
          'sender_id': senderId,
          'recipient_id': recipientId,
          'type': type.value,
          'content': content,
          'image_url': imageUrl,
          'background_color': backgroundColor,
          'expiration_date': expirationDate?.toUtc().toIso8601String(),
          'delivery_status': 'sent',
        })
        .select()
        .single();

    return _resolveImageUrl(Note.fromJson(response));
  }

  /// Kullanıcıya ait notları getirir (gönderilen + alınan).
  Future<List<Note>> getNotesForUser(String userId) async {
    final response = await _supabase.client
        .from('notes')
        .select()
        .or('sender_id.eq.$userId,recipient_id.eq.$userId')
        .order('created_at', ascending: false);

    final notes = (response as List).map((e) => Note.fromJson(e)).toList();
    return Future.wait(notes.map(_resolveImageUrl));
  }

  Future<Note?> getNoteById(String noteId) async {
    final response = await _supabase.client
        .from('notes')
        .select()
        .eq('id', noteId)
        .maybeSingle();
    if (response == null) return null;
    return _resolveImageUrl(Note.fromJson(response));
  }

  Future<void> deleteNote(String noteId) async {
    final row = await _supabase.client
        .from('notes')
        .select('image_url')
        .eq('id', noteId)
        .maybeSingle();
    if (row == null) return;

    final imagePath = row['image_url'] as String?;
    if (imagePath != null && !imagePath.startsWith('http')) {
      await _supabase.client.storage.from('note-images').remove([imagePath]);
    }
    await _supabase.client.from('notes').delete().eq('id', noteId);
  }

  Future<Note> _resolveImageUrl(Note note) async {
    final storedUrl = note.imageUrl;
    if (storedUrl == null) {
      return note;
    }
    var path = storedUrl;
    if (storedUrl.startsWith('http://') || storedUrl.startsWith('https://')) {
      final uri = Uri.tryParse(storedUrl);
      const marker = '/storage/v1/object/public/note-images/';
      if (uri == null || !uri.path.contains(marker)) return note;
      path = Uri.decodeComponent(
        uri.path.substring(uri.path.indexOf(marker) + marker.length),
      );
    }
    try {
      final cached = _signedImageUrls[path];
      if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
        return note.copyWith(imageUrl: cached.url);
      }
      final signedUrl = await _supabase.client.storage
          .from('note-images')
          .createSignedUrl(path, 60 * 60 * 24 * 30);
      _signedImageUrls[path] = _CachedSignedUrl(
        url: signedUrl,
        expiresAt: DateTime.now().add(const Duration(days: 29)),
      );
      return note.copyWith(imageUrl: signedUrl);
    } catch (_) {
      return note.copyWith(clearImageUrl: true);
    }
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

    await _supabase.client.from('notes').update(updates).eq('id', noteId);
  }

  /// Not varlığını (asset) ekler.
  Future<NoteAsset> addNoteAsset({
    required String noteId,
    required String assetUrl,
    required AssetType assetType,
  }) async {
    final response = await _supabase.client
        .from('note_assets')
        .insert({
          'note_id': noteId,
          'asset_url': assetUrl,
          'asset_type': assetType.value,
        })
        .select()
        .single();

    return NoteAsset.fromJson(response);
  }

  /// Notlara gerçek zamanlı abone olur (Supabase Realtime).
  Stream<List<Note>> subscribeToNotes(String userId) async* {
    try {
      yield* _supabase.client.from('notes').stream(primaryKey: ['id']).asyncMap(
        (event) async {
          final notes = (event).map((e) => Note.fromJson(e)).toList();
          final resolved = await Future.wait(notes.map(_resolveImageUrl));
          resolved.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return resolved;
        },
      );
    } catch (error) {
      // Keep notes visible if Realtime publication/configuration is missing.
      debugPrint('Not Realtime akışı kullanılamadı, sorguya dönülüyor: $error');
      yield await getNotesForUser(userId);
    }
  }
}

class _CachedSignedUrl {
  const _CachedSignedUrl({required this.url, required this.expiresAt});

  final String url;
  final DateTime expiresAt;
}
