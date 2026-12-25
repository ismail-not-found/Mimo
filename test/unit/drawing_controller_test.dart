/// Mimo — Unit test: DrawingController.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mimo/features/drawing/drawing_controller.dart';

void main() {
  group('DrawingController', () {
    test('startStroke and endStroke add a stroke', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.addPoint(const Offset(10, 10), 1.0);
      controller.endStroke();
      expect(controller.strokes, hasLength(1));
      expect(controller.isEmpty, isFalse);
    });

    test('undo removes last stroke', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.endStroke();
      controller.startStroke(const Offset(100, 100), 1.0);
      controller.endStroke();
      expect(controller.strokes, hasLength(2));
      controller.undo();
      expect(controller.strokes, hasLength(1));
    });

    test('redo restores undone stroke', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.endStroke();
      controller.undo();
      expect(controller.strokes, isEmpty);
      controller.redo();
      expect(controller.strokes, hasLength(1));
    });

    test('clear removes all strokes', () {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.endStroke();
      controller.clear();
      expect(controller.strokes, isEmpty);
      expect(controller.isEmpty, isTrue);
    });

    test('exportPNG returns a non-empty PNG with PNG signature', () async {
      final controller = DrawingController();
      controller.startStroke(const Offset(0, 0), 1.0);
      controller.addPoint(const Offset(50, 50), 1.0);
      controller.endStroke();
      final bytes = await controller.exportPNG(width: 100, height: 100);
      expect(bytes, isNotEmpty);
      expect(bytes.sublist(0, 4), equals([0x89, 0x50, 0x4E, 0x47])); // PNG signature
    });
  });
}
