/// Mimo — Connection success screen (koyu tema).
/// Başarılı arkadaş bağlantısı sonrası gösterilen ekran.
import 'package:flutter/material.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class ConnectionSuccessScreen extends StatelessWidget {
  const ConnectionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Two avatars with heart between them
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _AvatarBubble(emoji: '🐰'),
                  const SizedBox(width: AppDimens.spacingM),
                  const Text('❤️', style: TextStyle(fontSize: 40)),
                  const SizedBox(width: AppDimens.spacingM),
                  _AvatarBubble(emoji: '🐱'),
                ],
              ),
              const SizedBox(height: AppDimens.spacingL),
              // Heading
              Text(
                'Bağlantı kuruldu!',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingS),
              // Subtitle
              Text(
                'İkinize özel küçük notlar için hazırsınız.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingXxl),
              // Sticky note illustration
              Container(
                width: 200,
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowColor,
                      blurRadius: AppDimens.shadowBlur,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '📝',
                    style: TextStyle(fontSize: 64),
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.spacingXxl),
              // Button
              SizedBox(
                width: double.infinity,
                height: AppDimens.buttonHeight,
                child: PillButton(
                  text: 'İlk notu bırak',
                  variant: PillButtonVariant.primary,
                  onPressed: () => context.go('/home'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarBubble extends StatelessWidget {
  final String emoji;
  const _AvatarBubble({required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: AppDimens.shadowBlur,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 32))),
    );
  }
}
