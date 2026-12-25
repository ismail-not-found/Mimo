/// Mimo — Drawing modeli.
/// Çizim noktaları, strokes ve undo/redo için veri yapıları.

import 'package:flutter/material.dart';

/// Tek bir çizim noktası (çapraz acknowledged pressure desteği ile).
class DrawingPoint {
  final Offset offset;
  final double pressure; // 0.0 - 1.0
  final DateTime timestamp;

  DrawingPoint({
    required this.offset,
    this.pressure = 1.0,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Tek bir çizim çizgisi (stroke).
class DrawingStroke {
  final List<DrawingPoint> points;
  final Color color;
  final double strokeWidth;
  final bool isEraser;

  DrawingStroke({
    required this.points,
    this.color = AppDrawingColors.defaultPenColor,
    this.strokeWidth = 3.0,
    this.isEraser = false,
  });
}

/// Drawing editor için renk sabitleri.
class AppDrawingColors {
  static const Color defaultPenColor = Color(0xFF353039); // dark text
  static const Color eraserColor = Colors.transparent;

  static const List<Color> penColors = [
    Color(0xFF353039), // dark
    Color(0xFFF7DDE8), // primary pink
    Color(0xFFE9E1F7), // pastel lavender
    Color(0xFFFFF0B9), // pastel yellow
    Color(0xFFDCEFE3), // soft mint
    Color(0xFFF4C2D7), // accent pink
    Color(0xFFBDE0CD), // accent mint
    Color(0xFFD4C1F4), // accent lavender
    Color(0xFFFEDE9A), // accent yellow
  ];
}

/// Çizim kalınlık seçenekleri.
class AppDrawingWidths {
  static const List<double> widths = [2.0, 4.0, 6.0, 9.0, 12.0];
}
