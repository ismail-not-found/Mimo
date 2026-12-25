/// Mimo — Unit test: Note send flow.
import 'package:flutter_test/flutter_test.dart';
import 'package:mimo/features/note_editor/note_editor_page.dart';

void main() {
  group('Note send flow', () {
    test('NoteEditorPage accepts recipientId parameter', () {
      final page = NoteEditorPage(recipientId: 'user123');
      expect(page.recipientId, 'user123');
    });

    test('NoteEditorPage can be created without recipientId', () {
      final page = NoteEditorPage();
      expect(page.recipientId, isNull);
    });
  });
}
