import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';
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
    this.backgroundColor = AppColors.paper,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : canvasSize.width;
            final height = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : canvasSize.height;
            final size = Size(width, height);

            Offset normalize(Offset position) =>
                Offset(position.dx / width, position.dy / height);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (details) {
                controller.startStroke(normalize(details.localPosition), 1.0);
              },
              onPanUpdate: (details) {
                controller.addPoint(normalize(details.localPosition), 1.0);
              },
              onPanEnd: (_) => controller.endStroke(),
              child: CustomPaint(
                size: size,
                painter: _DrawingPainter(controller.strokes, backgroundColor),
              ),
            );
          },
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
    canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);

    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..blendMode = stroke.isEraser ? BlendMode.clear : BlendMode.srcOver;

      for (int i = 0; i < stroke.points.length - 1; i++) {
        // Normalize koordinatları geri piksele çevir
        final p1 = Offset(
          stroke.points[i].offset.dx * size.width,
          stroke.points[i].offset.dy * size.height,
        );
        final p2 = Offset(
          stroke.points[i + 1].offset.dx * size.width,
          stroke.points[i + 1].offset.dy * size.height,
        );
        canvas.drawLine(p1, p2, paint);
      }
      if (stroke.points.length == 1) {
        final point = stroke.points.single.offset;
        canvas.drawCircle(
          Offset(point.dx * size.width, point.dy * size.height),
          stroke.strokeWidth / 2,
          paint..style = PaintingStyle.fill,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
