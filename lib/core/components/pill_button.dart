/// Mimo — PillButton: yuvarlak buton, 4 varyant (primary / surface / outline / danger).
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

enum PillButtonVariant { primary, surface, outline, danger }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = PillButtonVariant.primary,
    this.height = AppDimens.buttonHeight,
    this.enabled = true,
    this.icon,
  });

  final String text;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;
  final double height;
  final bool enabled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = _colors(variant);
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: height,
        width: constraints.maxWidth.isFinite ? double.infinity : null,
        child: Material(
          color: colorScheme.background,
          shape: StadiumBorder(side: BorderSide(color: colorScheme.border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled && onPressed != null ? onPressed : null,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: colorScheme.text, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _PillColors _colors(PillButtonVariant variant) {
    switch (variant) {
      case PillButtonVariant.primary:
        return _PillColors(
          background: enabled
              ? AppColors.primary
              : AppColors.textSecondary.withValues(alpha: 0.3),
          text: Colors.white,
          border: AppColors.primary,
        );
      case PillButtonVariant.surface:
        return _PillColors(
          background: AppColors.surfaceRaised,
          text: AppColors.textPrimary,
          border: AppColors.divider,
        );
      case PillButtonVariant.outline:
        return _PillColors(
          background: Colors.transparent,
          text: AppColors.textPrimary,
          border: AppColors.textSecondary,
        );
      case PillButtonVariant.danger:
        return _PillColors(
          background: AppColors.dangerSoft,
          text: AppColors.danger,
          border: AppColors.danger,
        );
    }
  }
}

class _PillColors {
  final Color background;
  final Color text;
  final Color border;
  _PillColors({
    required this.background,
    required this.text,
    required this.border,
  });
}
