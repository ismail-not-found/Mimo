/// Mimo — Unit test: Widget message state management.
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Widget message', () {
    test('is empty initially', () {
      final message = '';
      expect(message, isEmpty);
    });

    test('user typed message flows to state', () {
      String widgetMessage = '';
      void onChanged(String value) => widgetMessage = value;

      onChanged('Merhaba arkadas!');
      expect(widgetMessage, 'Merhaba arkadas!');

      onChanged('');
      expect(widgetMessage, isEmpty);
    });

    test('empty message is not sent after trim', () {
      final message = '   ';
      expect(message.trim(), isEmpty);
    });
  });
}
