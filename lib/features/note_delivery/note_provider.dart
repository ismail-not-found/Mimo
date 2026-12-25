/// Mimo — Not teslimatı state management (Riverpod).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/services/widget_channel.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/repositories/note_repository.dart';
import 'package:mimo/data/datasources/note_remote.dart';

/// Note repository provider.
final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository(NoteRemoteDataSource());
});

/// Kullanıcının notları (gönderilen + alınan).
final notesProvider = StateNotifierProvider<NotesNotifier, AsyncValue<List<Note>>>(
  (ref) {
    return NotesNotifier(ref.watch(noteRepositoryProvider));
  },
);

/// Notları yükler.
class NotesNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  final NoteRepository _repository;

  NotesNotifier(this._repository) : super(const AsyncValue.data([]));

  Future<void> loadNotes(String userId) async {
    state = const AsyncValue.loading();
    try {
      final notes = await _repository.getNotesForUser(userId);
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

/// Not gönderme işlemi.
final sendNoteProvider = StateNotifierProvider<SendNoteNotifier, AsyncValue<void>>(
  (ref) {
    return SendNoteNotifier(ref.watch(noteRepositoryProvider));
  },
);

class SendNoteNotifier extends StateNotifier<AsyncValue<void>> {
  final NoteRepository _repository;

  SendNoteNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> sendNote({
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    DateTime? expirationDate,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.sendNote(
        senderId: senderId,
        recipientId: recipientId,
        type: type,
        content: content,
        imageUrl: imageUrl,
        expirationDate: expirationDate,
      );
      await WidgetChannelService.saveWidgetData(
        senderNickname: senderId,
        notePreview: content ?? '',
        imageUrl: imageUrl,
        paperColor: '#F7DDE8',
        createdAt: DateTime.now().toIso8601String(),
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
