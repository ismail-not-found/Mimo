/// Mimo — SectionHeader: bölüm başlığı + sağ tarafta metin butonu.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mimo/core/constants/app_constants.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: AppDimens.spacingM,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (trailing != null || onTrailingTap != null)
            GestureDetector(
              onTap: onTrailingTap,
              child:
                  trailing ??
                  Text(
                    'Tümünü gör',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
            ),
        ],
      ),
    );
  }
}
