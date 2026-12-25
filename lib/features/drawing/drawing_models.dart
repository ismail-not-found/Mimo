/// Mimo — Drawing modeli (koyu tema).
/// Çizim noktaları, strokes ve undo/redo için veri yapıları.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

/// Tek bir çizim noktası (çapraz acknowledged pressure desteği ile).
/// offset 0–1 aralığında normalize edilmiştir.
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
    this.color = AppColors.primary,
    this.strokeWidth = 6.0,
    this.isEraser = false,
  });
}

/// Drawing editor için renk sabitleri (koyu tema).
class AppDrawingColors {
  static const Color defaultPenColor = AppColors.primary;
  static const Color eraserColor = AppColors.surfaceRaised;

  static const List<Color> penColors = [
    AppColors.primary,      // #3563E9
    AppColors.danger,       // #D94F4F
    const Color(0xFF1F7A53), // yeşil
    const Color(0xFFD97706), // turuncu
    const Color(0xFF7C3AED), // mor
    const Color(0xFF059669), // koyu yeşil
  ];
}

/// Çizim kalınlık seçenekleri.
class AppDrawingWidths {
  static const List<double> widths = [2.0, 4.0, 6.0, 9.0, 12.0];
}
