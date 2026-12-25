/// Mimo — Reactions (tepkiler) — koyu tema.
/// Kalp, gülüş, kucak ve sımla tepkileri.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

enum ReactionType { heart, smile, hug, emoji }

class ReactionButton extends StatelessWidget {
  final ReactionType type;
  final bool isSelected;
  final VoidCallback onTap;

  const ReactionButton({
    super.key,
    required this.type,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final data = _getReactionData(type);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spacingM),
        decoration: BoxDecoration(
          color: isSelected ? data.color : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          border: Border.all(
            color: isSelected ? data.color : AppColors.divider,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(data.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: AppDimens.spacingS),
            Text(
              data.label,
              style: const TextStyle(fontSize: 10, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  _ReactionData _getReactionData(ReactionType type) {
    switch (type) {
      case ReactionType.heart:
        return _ReactionData('❤️', 'Kalp', AppColors.primary);
      case ReactionType.smile:
        return _ReactionData('😊', 'Gülüş', AppColors.danger);
      case ReactionType.hug:
        return _ReactionData('🫂', 'Kucak', const Color(0xFF1F7A53));
      case ReactionType.emoji:
        return _ReactionData('✨', 'Sımla', const Color(0xFFD97706));
    }
  }
}

class _ReactionData {
  final String emoji;
  final String label;
  final Color color;
  _ReactionData(this.emoji, this.label, this.color);
}
