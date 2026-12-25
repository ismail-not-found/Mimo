/// Mimo — Çevrimdışı kuyruk servisi (Hive JSON).
/// İnternet yokken notları yerel olarak saklar, bağlantı döndüğünde tekrar gönderir.
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/datasources/note_remote.dart';
import 'package:mimo/data/models/note.dart';

/// Çevrimdışı not kuyruğu.
class OfflineQueueService {
  OfflineQueueService._();
  static final OfflineQueueService instance = OfflineQueueService._();

  static const String _boxName = 'offline_queue';
  static const String _boxKey = 'pending_notes';

  Box? _box;
  bool _isProcessing = false;

  /// Hive kutusunu açar. Uygulama başlatılında çağrılmalı.
  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  /// Kuyruktaki not sayısı.
  int get pendingCount {
    final data = _box?.get(_boxKey);
    if (data == null) return 0;
    final list = jsonDecode(data) as List<dynamic>;
    return list.length;
  }

  /// Kuyruğa not ekler.
  Future<void> add(Map<String, dynamic> pendingNote) async {
    final current = await getAllAsMaps();
    current.add(pendingNote);
    await _box?.put(_boxKey, jsonEncode(current));
    debugPrint('OfflineQueue: Not kuyraya eklendi: ${pendingNote['id']}');
  }

  /// Tüm bekleyen notları getirir.
  List<Map<String, dynamic>> getAllAsMaps() {
    final data = _box?.get(_boxKey);
    if (data == null) return [];
    try {
      final list = jsonDecode(data) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('OfflineQueue: Kuyruk okunamadı: $e');
      return [];
    }
  }

  /// Belirli bir notu kuyruktan kaldırır.
  Future<void> remove(String id) async {
    final current = getAllAsMaps();
    current.removeWhere((n) => n['id'] == id);
    await _box?.put(_boxKey, jsonEncode(current));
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
            senderId: p['senderId'],
            recipientId: p['recipientId'],
            type: NoteType.values.firstWhere(
              (t) => t.value == p['type'],
              orElse: () => NoteType.drawing,
            ),
            content: p['content'],
            imageUrl: p['imageUrl'],
            expirationDate: p['expirationDate'] != null
                ? DateTime.parse(p['expirationDate'])
                : null,
          );

          // Başarılıysa kuyruktan kaldır
          await remove(p['id']);
          debugPrint('OfflineQueue: Not gönderildi: ${p['id']}');
        } catch (e) {
          debugPrint('OfflineQueue: Not gönderilemedi: ${p['id']} - $e');
          final retryCount = (p['retryCount'] ?? 0) + 1;
          // Çok fazla deneme yapılmışsa kaldır (sonsuz döngü önlemi)
          if (retryCount >= 5) {
            await remove(p['id']);
          } else {
            // Retry sayısını artır
            final current = getAllAsMaps();
            final index = current.indexWhere((n) => n['id'] == p['id']);
            if (index != -1) {
              current[index]['retryCount'] = retryCount;
              current[index]['lastError'] = e.toString();
              await _box?.put(_boxKey, jsonEncode(current));
            }
          }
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
