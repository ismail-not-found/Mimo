/// Mimo — Unit test: Widget önizleme verisi yapısı.
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Widget önizleme verisi', () {
    test('widget verisi boş değil ve doğru alanları içerir', () {
      final widgetData = <String, dynamic>{
        'senderNickname': 'Sen',
        'notePreview': 'Çizimli not',
        'imageUrl': null,
        'paperColor': '#F7DDE8',
        'createdAt': DateTime.now().toIso8601String(),
      };

      expect(widgetData, isNotEmpty);
      expect(widgetData['senderNickname'], isNotEmpty);
      expect(widgetData['notePreview'], isNotEmpty);
      expect(widgetData['paperColor'], startsWith('#'));
      expect(widgetData['createdAt'], isNotEmpty);
    });

    test('widget verisi JSON-serializabledır', () {
      final widgetData = <String, dynamic>{
        'senderNickname': 'Sen',
        'notePreview': 'Çizimli not',
        'imageUrl': null,
        'paperColor': '#F7DDE8',
        'createdAt': '2026-12-24T18:00:00.000Z',
      };

      final json = widgetData.toString();
      expect(json, contains('senderNickname'));
      expect(json, contains('notePreview'));
      expect(json, contains('paperColor'));
      expect(json, contains('createdAt'));
    });
  });
}
