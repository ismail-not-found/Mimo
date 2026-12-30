/// Mimo — GroupedCard: bölüm başlığı + satırlar arası ayırıcı.
/// İçerik caller tarafından verilen [child] widget'ıdır.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mimo/core/constants/app_constants.dart';

class GroupedCard extends StatelessWidget {
  const GroupedCard({
    super.key,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(AppDimens.spacingL),
    required this.child,
  });

  final String? title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.heroBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null || trailing != null)
            Padding(
              padding: padding,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          if (title != null || trailing != null)
            Divider(
              color: AppColors.divider,
              height: 1,
              indent: AppDimens.spacingL,
              endIndent: AppDimens.spacingL,
            ),
          child,
        ],
      ),
    );
  }
}
