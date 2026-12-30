/// Mimo — Widget iletişim kanalı (Flutter ↔ Native MethodChannel).
import 'package:flutter/services.dart';

class WidgetChannelService {
  static const MethodChannel _channel = MethodChannel('com.ismail.mimo/widget');

  /// Native widget'a not verisi kaydeder.
  static Future<void> saveWidgetData({
    required String senderNickname,
    required String notePreview,
    required String? imageUrl,
    required String paperColor,
    required String createdAt,
  }) async {
    await _channel.invokeMethod('saveWidgetData', {
      'senderNickname': senderNickname,
      'notePreview': notePreview,
      'imageUrl': imageUrl,
      'paperColor': paperColor,
      'createdAt': createdAt,
    });
  }

  /// Widget'ı yenileme isteği gönderir.
  static Future<void> refreshWidget() async {
    await _channel.invokeMethod('refreshWidget', {});
  }

  /// Ana ekrana varsayılan 3x1 widgetı sabitleme isteği gönderir.
  static Future<bool> pinDefaultWidget() async {
    return await _channel.invokeMethod<bool>('pinDefaultWidget') ?? false;
  }
}
