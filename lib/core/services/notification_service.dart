/// Mimo — Push notification servisi (placeholder).
/// Gerçek FCM (Android) / APNs (iOS) entegrasyonu sonraki adımda tamamlanacak.
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;

  bool _initialized = false;

  /// Push notification'i başlatır (FCM + APNs).
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    debugPrint('✅ NotificationService initialized (placeholder)');
  }

  /// Yeni not bildirimi gönderir (placeholder).
  Future<void> sendNewNoteNotification({
    required String recipientId,
    required String senderNickname,
  }) async {
    debugPrint('📢 Push notification: $senderNickname size yeni bir not gönderdi (recipient: $recipientId)');
  }

  /// Davet bildirimi gönderir (placeholder).
  Future<void> sendInvitationNotification({
    required String recipientId,
    required String inviterNickname,
  }) async {
    debugPrint('📢 Push notification: $inviterNickname size davet gönderdi (recipient: $recipientId)');
  }

  /// Bildirim izinlerini ister (placeholder).
  Future<bool> requestPermissions() async {
    debugPrint('🔔 Notification permissions requested (placeholder)');
    return true;
  }

  /// Token'ı kaydeder (placeholder).
  Future<void> registerDeviceToken(String token) async {
    debugPrint('📱 Device token registered: $token (placeholder)');
  }
}
