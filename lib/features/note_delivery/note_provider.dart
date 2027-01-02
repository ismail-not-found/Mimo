/// Mimo — Not teslimatı state management (Riverpod).
/// Çevrimdışı kuyruk desteğiyle: internet yoksa not yerel olarak saklanır,
/// bağlantı döndüğünde otomatik tekrar gönderilir.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/core/services/offline_queue_service.dart';
import 'package:mimo/core/services/widget_channel.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/data/models/profile.dart';
import 'package:mimo/data/datasources/profile_remote.dart';
import 'package:mimo/data/repositories/note_repository.dart';
import 'package:mimo/data/datasources/note_remote.dart';
import 'package:uuid/uuid.dart';

/// Note repository provider.
final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository(NoteRemoteDataSource());
});

/// Connectivity servisi Riverpod provider'ı.
/// İnternet bağlantısı değişikliklerini dinlemek için kullanılır.
final connectivityServiceProvider = Provider((ref) {
  ref.onDispose(() {
    ConnectivityService.instance.stopListening();
  });
  ConnectivityService.instance.startListening();
  return ConnectivityService.instance;
});

/// Geçerli kullanıcıya ait gönderilen ve alınan notları yükler.
/// Family kullanımı, farklı oturumlar arasında eski kullanıcının notlarının
/// ekranda kalmasını engeller.
final userNotesProvider = FutureProvider.family<List<Note>, String>((
  ref,
  userId,
) {
  return ref.watch(noteRepositoryProvider).getNotesForUser(userId);
});

final userNotesStreamProvider = StreamProvider.family<List<Note>, String>((
  ref,
  userId,
) {
  return ref.watch(noteRepositoryProvider).subscribeToNotes(userId);
});

final noteFeedProvider = StreamProvider.family<List<NoteFeedEntry>, String>((
  ref,
  userId,
) {
  final profileCache = <String, Profile?>{};
  return ref.watch(userNotesStreamProvider(userId).stream).asyncMap((
    notes,
  ) async {
    final profileRemote = ProfileRemoteDataSource();
    final participantIds = notes
        .where((note) => note.senderId != note.recipientId)
        .map(
          (note) => note.senderId == userId ? note.recipientId : note.senderId,
        )
        .toSet();
    final profiles = <String, Profile?>{};
    await Future.wait(
      participantIds.where((id) => !profileCache.containsKey(id)).map((
        id,
      ) async {
        try {
          profileCache[id] = await profileRemote.getProfile(id);
        } catch (_) {
          profileCache[id] = null;
        }
      }),
    );
    profiles.addAll(profileCache);
    final entries = notes
        .map((note) {
          final isPersonal = note.senderId == note.recipientId;
          final otherUserId = isPersonal
              ? null
              : note.senderId == userId
              ? note.recipientId
              : note.senderId;
          return NoteFeedEntry(
            note: note,
            otherUser: otherUserId == null ? null : profiles[otherUserId],
            isIncoming: !isPersonal && note.recipientId == userId,
          );
        })
        .toList(growable: false);
    NoteFeedEntry? widgetEntry;
    for (final entry in entries) {
      if (entry.isIncoming || entry.isPersonal) {
        widgetEntry = entry;
        break;
      }
    }
    if (widgetEntry != null) {
      try {
        await WidgetChannelService.saveWidgetData(
          senderNickname: widgetEntry.isPersonal
              ? 'Kendin'
              : widgetEntry.displayName,
          notePreview: widgetEntry.note.content ?? '',
          imageUrl: widgetEntry.note.imageUrl,
          paperColor: widgetEntry.note.backgroundColor,
          createdAt: widgetEntry.note.createdAt.toUtc().toIso8601String(),
        );
      } catch (e) {
        debugPrint('Gelen not widget ile eşitlenemedi: $e');
      }
    }
    return entries;
  });
});

class NoteFeedEntry {
  const NoteFeedEntry({
    required this.note,
    required this.otherUser,
    required this.isIncoming,
  });

  final Note note;
  final Profile? otherUser;
  final bool isIncoming;
  bool get isPersonal => note.senderId == note.recipientId;
  String get displayName =>
      isPersonal ? 'Kendin' : otherUser?.nickname ?? 'Bağlantın';
}

/// Not gönderme işlemi. Çevrimdışıysa notı kuyraya alır.
final sendNoteProvider =
    StateNotifierProvider<SendNoteNotifier, AsyncValue<void>>((ref) {
      return SendNoteNotifier(ref.read(noteRepositoryProvider), ref);
    });

class SendNoteNotifier extends StateNotifier<AsyncValue<void>> {
  final NoteRepository _repository;
  final Ref ref;

  SendNoteNotifier(this._repository, this.ref) : super(const AsyncValue.data(null));

  Future<void> sendNote({
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    String backgroundColor = '#FEFBF4',
    Uint8List? imageBytes,
    String? senderNickname,
    DateTime? expirationDate,
  }) async {
    state = const AsyncValue.loading();
    final noteId = const Uuid().v4();

    // İnternet yoksa direkt kuyruğa al
    if (!ConnectivityService.instance.isOnline.value) {
      try {
        await _queueNote(
          noteId: noteId,
          senderId: senderId,
          recipientId: recipientId,
          type: type,
          content: content,
          imageUrl: imageUrl,
          backgroundColor: backgroundColor,
          imageBytes: imageBytes,
          senderNickname: senderNickname,
          expirationDate: expirationDate,
        );
        state = const AsyncValue.data(null);
        ref.invalidate(userNotesStreamProvider(senderId));
        ref.invalidate(noteFeedProvider(senderId));
      } catch (e, st) {
        state = AsyncValue.error(e, st);
        rethrow;
      }
      return;
    }

    try {
      await _repository.sendNote(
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
      state = const AsyncValue.data(null);
      ref.invalidate(userNotesStreamProvider(senderId));
      ref.invalidate(noteFeedProvider(senderId));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Notu çevrimdışı kuyruğa ekler.
  Future<void> _queueNote({
    required String noteId,
    required String senderId,
    required String recipientId,
    required NoteType type,
    String? content,
    String? imageUrl,
    required String backgroundColor,
    Uint8List? imageBytes,
    String? senderNickname,
    DateTime? expirationDate,
  }) async {
    final pending = <String, dynamic>{
      'id': noteId,
      'senderId': senderId,
      'recipientId': recipientId,
      'type': type.value,
      'content': content,
      'imageUrl': imageUrl,
      'backgroundColor': backgroundColor,
      if (imageBytes != null) 'imageBytes': base64Encode(imageBytes),
      'senderNickname': senderNickname,
      'expirationDate': expirationDate?.toUtc().toIso8601String(),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'queuedAt': DateTime.now().toUtc().toIso8601String(),
      'retryCount': 0,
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
