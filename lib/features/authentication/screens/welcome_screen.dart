/// Mimo — Welcome screen.
/// First impression screen with sign-up / login entry points.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.spacingL),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Illustrative characters
              const _CharactersIllustration(),

              const SizedBox(height: AppDimens.spacingXxl),

              // Heading
              Text(
                'Little notes, big feelings.',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingS),

              // Subtitle
              Text(
                'Stay close to your favorite person, one little note at a time.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.darkText.withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              // Buttons
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => context.go('/register'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPink,
                    foregroundColor: AppColors.darkText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                    ),
                  ),
                  child: const Text(
                    'Create an account',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.spacingM),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () => context.go('/login'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.darkText,
                    side: const BorderSide(color: AppColors.dividerColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                    ),
                  ),
                  child: const Text(
                    'I already have an account',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const SizedBox(height: AppDimens.spacingL),

              // Privacy message
              Text(
                'Your little corner, just for two.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.darkText.withValues(alpha: 0.5),
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _CharactersIllustration extends StatelessWidget {
  const _CharactersIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left character leaving a note
          Positioned(
            left: 0,
            bottom: 0,
            child: _CharacterBubble('🐰', '📝'),
          ),
          // Right character receiving it
          Positioned(
            right: 0,
            bottom: 0,
            child: _CharacterBubble('🐱', '❤️'),
          ),
          // Floating hearts
          Positioned(
            top: 20,
            left: 40,
            child: _Heart(),
          ),
          Positioned(
            top: 60,
            right: 60,
            child: _Heart(delay: 0.5),
          ),
          Positioned(
            bottom: 60,
            left: 60,
            child: _Heart(delay: 1),
          ),
        ],
      ),
    );
  }
}

class _CharacterBubble extends StatelessWidget {
  final String emoji;
  final String note;

  const _CharacterBubble(this.emoji, this.note);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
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
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 40))),
        ),
        const SizedBox(height: AppDimens.spacingS),
        Container(
          padding: const EdgeInsets.all(AppDimens.spacingS),
          decoration: BoxDecoration(
            color: AppColors.primaryPink,
            borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
          ),
          child: Text(
            note,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ],
    );
  }
}

class _Heart extends StatelessWidget {
  final double delay;

  const _Heart({this.delay = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (value - 0.5) * 8),
          child: child,
        );
      },
      child: const Text('❤️', style: TextStyle(fontSize: 20)),
    );
  }
}