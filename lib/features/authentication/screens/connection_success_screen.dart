/// Mimo — Connection success screen.
/// Delightful screen shown after a successful friend connection.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class ConnectionSuccessScreen extends StatelessWidget {
  const ConnectionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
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
                'You\'re connected!',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingS),
              // Subtitle
              Text(
                'Your little world together starts here.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.darkText.withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingXxl),
              // Sticky note illustration
              Container(
                width: 200,
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.primaryPink,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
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
                height: 56,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPink,
                    foregroundColor: AppColors.darkText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                    ),
                  ),
                  child: const Text(
                    'Let\'s leave a note!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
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
        color: AppColors.cardBackground,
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
