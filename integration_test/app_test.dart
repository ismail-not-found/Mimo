/// Mimo — Integration test: App smoke test.
import 'package:flutter_test/flutter_test.dart';
import 'package:mimo/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MimoApp());

    expect(find.text('Mimo'), findsOneWidget);
  });
}
