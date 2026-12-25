/// Mimo — PersonChip: kişi çip (seçili / pasif durum, okunmamış nokta).
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

class PersonChip extends StatelessWidget {
  const PersonChip({
    super.key,
    required this.name,
    this.isSelected = false,
    this.hasUnread = false,
    this.onTap,
    this.size = AppDimens.avatarChip,
  });

  final String name;
  final bool isSelected;
  final bool hasUnread;
  final VoidCallback? onTap;
  final double size;

  String _initial(String name) {
    return name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppDimens.chipHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingM),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusFull),
          border: isSelected
              ? null
              : Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: size / 2,
              backgroundColor: isSelected
                  ? AppColors.primarySoft
                  : _colorForName(name),
              child: Text(
                _initial(name),
                style: TextStyle(
                  color: isSelected ? AppColors.textPrimary : AppColors.textPrimary,
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.spacingS),
            Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
            if (hasUnread) ...[
              const SizedBox(width: AppDimens.spacingS),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.unreadOnPrimary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _colorForName(String name) {
    final colors = [
      AppColors.primary,
      AppColors.danger,
      const Color(0xFF1F7A53),
      const Color(0xFFD97706),
      const Color(0xFF7C3AED),
      const Color(0xFF059669),
    ];
    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash = (hash * 31 + name.codeUnitAt(i)) & 0x7fffffff;
    }
    return colors[hash % colors.length];
  }
}
