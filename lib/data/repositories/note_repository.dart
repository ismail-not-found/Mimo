/// Mimo — Note repository.
import 'package:mimo/data/datasources/note_remote.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/models/note_asset.dart';

class NoteRepository {
  final NoteRemoteDataSource _remote;

  NoteRepository(this._remote);

  Future<Note> sendNote({
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    DateTime? expirationDate,
  }) async {
    return await _remote.sendNote(
      senderId: senderId,
      recipientId: recipientId,
      type: type,
      content: content,
      imageUrl: imageUrl,
      expirationDate: expirationDate,
    );
  }

  Future<List<Note>> getNotesForUser(String userId) async {
    return await _remote.getNotesForUser(userId);
  }

  Future<void> updateDeliveryStatus({
    required String noteId,
    required DeliveryStatus status,
  }) async {
    await _remote.updateDeliveryStatus(noteId: noteId, status: status);
  }

  Future<NoteAsset> addNoteAsset({
    required String noteId,
    required String assetUrl,
    required AssetType assetType,
  }) async {
    return await _remote.addNoteAsset(
      noteId: noteId,
      assetUrl: assetUrl,
      assetType: assetType,
    );
  }

  Stream<List<Note>> subscribeToNotes(String userId) {
    return _remote.subscribeToNotes(userId);
  }
}
