/// Mimo — Widget test: Drawing canvas.
import 'package:flutter_test/flutter_test.dart';
import 'package:mimo/features/drawing/drawing_controller.dart';
import 'package:mimo/features/drawing/drawing_models.dart';

void main() {
  group('DrawingController', () {
    test('startStroke and endStroke add a stroke', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(10, 20), 1.0);
      controller.addPoint(const Offset(15, 25), 1.0);
      controller.endStroke();

      expect(controller.strokes.length, 1);
      expect(controller.strokes.first.points.length, 2);
      controller.dispose();
    });

    test('undo removes last stroke', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.endStroke();
      controller.startStroke(const Offset(10, 10), 1.0);
      controller.endStroke();

      expect(controller.strokes.length, 2);
      controller.undo();
      expect(controller.strokes.length, 1);
      controller.dispose();
    });

    test('clear removes all strokes', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.endStroke();
      controller.clear();
      expect(controller.isEmpty, isTrue);
      controller.dispose();
    });
  });
}
