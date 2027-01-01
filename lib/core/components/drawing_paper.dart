/// Mimo — DrawingPaper: çizim kağıdı (paper zemin, radius, ızgara).
/// Boş durum metni veイクon gösterir.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

class DrawingPaper extends StatelessWidget {
  const DrawingPaper({
    super.key,
    required this.child,
    this.width = double.infinity,
    this.height = double.infinity,
    this.backgroundColor = AppColors.paper,
    this.borderColor = AppColors.divider,
    this.showGrid = true,
  });

  final Widget child;
  final double width;
  final double height;
  final Color backgroundColor;
  final Color borderColor;
  final bool showGrid;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusDrawing),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusDrawing),
        child: Stack(
          children: [
            if (showGrid) _buildGrid(),
            Align(
              alignment: Alignment.center,
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return CustomPaint(
      size: Size(width, height),
      painter: _GridPainter(),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.divider.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    const spacing = 20.0;

    // Vertical dashed lines
    for (double x = spacing; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint..strokeWidth = 1,
      );
    }

    // Horizontal dashed lines
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
