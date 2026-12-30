import 'dart:typed_data';

import 'package:mimo/data/datasources/note_remote.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/models/note_asset.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Mimo — Note repository.
/// Supabase not çağrılarını sarmalayan, hataları merkezi yöneten repository.
class NoteRepository {
  final NoteRemoteDataSource _remote;

  NoteRepository(this._remote);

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
    try {
      return await _remote.sendNote(
        noteId: noteId,
        senderId: senderId,
        recipientId: recipientId,
        type: type,
        content: content,
        imageUrl: imageUrl,
        backgroundColor: backgroundColor,
        imageBytes: imageBytes,
        expirationDate: expirationDate,
      );
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Not gönderiminde beklenmeyen hata: $e');
    }
  }

  /// Kullanıcıya ait notları getirir (gönderilen + alınan).
  Future<List<Note>> getNotesForUser(String userId) async {
    try {
      return await _remote.getNotesForUser(userId);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Notları yüklerken beklenmeyen hata: $e');
    }
  }

  Future<Note?> getNoteById(String noteId) async {
    try {
      return await _remote.getNoteById(noteId);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Notu yüklerken beklenmeyen hata: $e');
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      await _remote.deleteNote(noteId);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Not silinirken beklenmeyen hata: $e');
    }
  }

  /// Notun delivery status'ını günceller.
  Future<void> updateDeliveryStatus({
    required String noteId,
    required DeliveryStatus status,
  }) async {
    try {
      await _remote.updateDeliveryStatus(noteId: noteId, status: status);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Durum güncellenirken beklenmeyen hata: $e');
    }
  }

  /// Not varlığını (asset) ekler.
  Future<NoteAsset> addNoteAsset({
    required String noteId,
    required String assetUrl,
    required AssetType assetType,
  }) async {
    try {
      return await _remote.addNoteAsset(
        noteId: noteId,
        assetUrl: assetUrl,
        assetType: assetType,
      );
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Varlık eklenirken beklenmeyen hata: $e');
    }
  }

  /// Notlara gerçek zamanlı abone olur (Supabase Realtime).
  Stream<List<Note>> subscribeToNotes(String userId) {
    return _remote.subscribeToNotes(userId);
  }
}
