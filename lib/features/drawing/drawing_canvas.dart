/// Mimo — Drawing canvas widget'ı.
/// ListenableBuilder ile controller değişikliklerinde yenidenビル�ilir.
import 'package:flutter/material.dart';
import 'package:mimo/features/drawing/drawing_controller.dart';
import 'package:mimo/features/drawing/drawing_models.dart';

class DrawingCanvas extends StatelessWidget {
  final DrawingController controller;
  final Size canvasSize;
  final Color backgroundColor;

  const DrawingCanvas({
    super.key,
    required this.controller,
    this.canvasSize = const Size(600, 800),
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return GestureDetector(
          onPanStart: (details) {
            controller.startStroke(details.localPosition, 1.0);
          },
          onPanUpdate: (details) {
            controller.addPoint(details.localPosition, 1.0);
          },
          onPanEnd: (_) {
            controller.endStroke();
          },
          child: CustomPaint(
            size: canvasSize,
            painter: _DrawingPainter(controller.strokes, backgroundColor),
          ),
        );
      },
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final Color backgroundColor;

  _DrawingPainter(this.strokes, this.backgroundColor);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = backgroundColor,
    );

    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..blendMode = stroke.isEraser ? BlendMode.clear : BlendMode.srcOver;

      for (int i = 0; i < stroke.points.length - 1; i++) {
        final p1 = stroke.points[i].offset;
        final p2 = stroke.points[i + 1].offset;
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
