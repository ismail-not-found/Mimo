/// Mimo — InitialAvatar: 2 harflilik daire avatar.
/// İsim yoksa "??" gösterir.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

class InitialAvatar extends StatelessWidget {
  const InitialAvatar({
    super.key,
    required this.name,
    this.size = AppDimens.avatarMedium,
    this.backgroundColor,
    this.textColor,
  });

  final String name;
  final double size;
  final Color? backgroundColor;
  final Color? textColor;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '??';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0].substring(0, 1)}${parts[1].substring(0, 1)}'.toUpperCase();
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

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor ?? _colorForName(name),
      child: Text(
        initials,
        style: TextStyle(
          color: textColor ?? AppColors.textPrimary,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
