/// Mimo — CircleIconButton: 40px yuvarlak ikon butonu.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = AppDimens.iconButtonSize,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        onTap: onPressed,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.surfaceRaised,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              color: color ?? AppColors.textPrimary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
