/// Mimo — Not teslimatı state management (Riverpod).
/// Çevrimdışı kuyruk desteğiyle: internet yoksa not yerel olarak saklanır,
/// bağlantı döndüğünde otomatik tekrar gönderilir.
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/core/services/offline_queue_service.dart';
import 'package:mimo/core/services/widget_channel.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/repositories/note_repository.dart';
import 'package:mimo/data/datasources/note_remote.dart';
import 'package:uuid/uuid.dart';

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

/// Not gönderme işlemi. Çevrimdışıysa notı kuyraya alır.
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

    // İnternet yoksa direkt kuyruğa al
    if (!ConnectivityService.instance.isOnline.value) {
      await _queueNote(
        senderId: senderId,
        recipientId: recipientId,
        type: type,
        content: content,
        imageUrl: imageUrl,
        expirationDate: expirationDate,
      );
      state = const AsyncValue.data(null);
      return;
    }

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
      // Sunucu hatasıysa da kuyruğa al (ör. sunucu kapalı)
      await _queueNote(
        senderId: senderId,
        recipientId: recipientId,
        type: type,
        content: content,
        imageUrl: imageUrl,
        expirationDate: expirationDate,
        error: e.toString(),
      );
      state = AsyncValue.data(null);
    }
  }

  /// Notu çevrimdışı kuyruğa ekler.
  Future<void> _queueNote({
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    DateTime? expirationDate,
    String? error,
  }) async {
    final pending = <String, dynamic>{
      'id': const Uuid().v4(),
      'senderId': senderId,
      'recipientId': recipientId,
      'type': type.value,
      'content': content,
      'imageUrl': imageUrl,
      'expirationDate': expirationDate?.toUtc().toIso8601String(),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'queuedAt': DateTime.now().toUtc().toIso8601String(),
      'retryCount': 0,
      if (error != null) 'lastError': error,
    };

    await OfflineQueueService.instance.add(pending);
    debugPrint('OfflineQueue: Not çevrimdışı kuyraya alındı: ${pending['id']}');
  }

  /// Bekleyen notları tekrar dener (bağlantı restored olduğunda çağrılır).
  Future<void> retryPending() async {
    await OfflineQueueService.instance.retryPending();
  }

  /// Kuyruktaki not sayısı.
  int get pendingCount => OfflineQueueService.instance.pendingCount;
}
