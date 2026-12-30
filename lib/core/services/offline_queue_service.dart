/// Mimo — Çevrimdışı kuyruk servisi (Hive, not-başına ayrı kayıt).
/// İnternet yokken notları yerel olarak saklar, bağlantı döndüğünde tekrar gönderir.
/// Her bekleyen not kendi Hive anahtarında ('pending_note_<id>') tutulur,
/// böylece tek bir notun bozulması diğerlerini etkilemez.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/data/datasources/note_remote.dart';
import 'package:mimo/data/models/note.dart';

/// Çevrimdışı not kuyruğu.
class OfflineQueueService {
  OfflineQueueService._();
  static final OfflineQueueService instance = OfflineQueueService._();

  static const String _boxName = 'offline_queue';
  static String _noteKey(String id) => 'pending_note_$id';

  Box? _box;
  bool _isProcessing = false;

  /// Hive kutusunu açar. Uygulama başlatılında çağrılmalı.
  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  /// Kuyruktaki not sayısı.
  int get pendingCount {
    final keys =
        _box?.keys.where((k) => k.toString().startsWith('pending_note_')) ?? [];
    return keys.length;
  }

  /// Kuyruğa not ekler.
  Future<void> add(Map<String, dynamic> pendingNote) async {
    final id = pendingNote['id'] as String?;
    if (id == null) {
      debugPrint('OfflineQueue: Not eklenemedi (id yok)');
      return;
    }
    await _box?.put(_noteKey(id), jsonEncode(pendingNote));
    debugPrint('OfflineQueue: Not kuyraya eklendi: $id');
  }

  /// Tüm bekleyen notları getirir.
  List<Map<String, dynamic>> getAllAsMaps() {
    final keys =
        _box?.keys.where((k) => k.toString().startsWith('pending_note_')) ?? [];
    final result = <Map<String, dynamic>>[];
    for (final key in keys) {
      final data = _box?.get(key);
      if (data == null) continue;
      try {
        final map = jsonDecode(data) as Map<String, dynamic>;
        result.add(map);
      } catch (e) {
        debugPrint('OfflineQueue: Kuyruk kaydı okunamadı ($key): $e');
      }
    }
    return result;
  }

  /// Belirli bir notu kuyruktan kaldırır.
  Future<void> remove(String id) async {
    await _box?.delete(_noteKey(id));
  }

  /// Kuyruktaki notları tekrar denemeye çalışır. İnternet varsa tek tek gönderir.
  Future<void> retryPending() async {
    if (_isProcessing) return;
    if (!ConnectivityService.instance.isOnline.value) return;

    _isProcessing = true;
    try {
      final pending = getAllAsMaps();
      if (pending.isEmpty) return;

      debugPrint('OfflineQueue: ${pending.length} bekleyen not deneniyor');

      final remote = NoteRemoteDataSource();

      for (final p in pending) {
        try {
          await remote.sendNote(
            noteId: p['id'] as String?,
            senderId: p['senderId'],
            recipientId: p['recipientId'],
            type: NoteType.values.firstWhere(
              (t) => t.value == p['type'],
              orElse: () => NoteType.drawing,
            ),
            content: p['content'],
            imageUrl: p['imageUrl'],
            backgroundColor: p['backgroundColor'] as String? ?? '#FEFBF4',
            imageBytes: p['imageBytes'] == null
                ? null
                : base64Decode(p['imageBytes'] as String),
            expirationDate: p['expirationDate'] != null
                ? DateTime.parse(p['expirationDate'])
                : null,
          );

          // Başarılıysa kuyruktan kaldır
          await remove(p['id'] as String);
          debugPrint('OfflineQueue: Not gönderildi: ${p['id']}');
        } catch (e) {
          debugPrint('OfflineQueue: Not gönderilemedi: ${p['id']} - $e');
          final retryCount = (p['retryCount'] ?? 0) + 1;
          // Başarısız notu kuyrukta tut; kullanıcı verisini sessizce silme.
          if (retryCount >= 5) {
            debugPrint('OfflineQueue: Not kuyrukta tutuluyor: ${p['id']}');
          }
          final current = Map<String, dynamic>.from(p);
          current['retryCount'] = retryCount;
          current['lastError'] = e.toString();
          await _box?.put(_noteKey(p['id'] as String), jsonEncode(current));
        }
      }
    } finally {
      _isProcessing = false;
    }
  }

  /// Tüm kuyruğu temizler (test/debug için).
  Future<void> clear() async {
    await _box?.clear();
  }
}
