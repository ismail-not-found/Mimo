/// Mimo — Splash screen (koyu tema).
/// Auth oturumunu kontrol eder ve bir sonraki ekrana yönlendirir.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/components/mimo_logo.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authNotifierProvider);

    // Auth durumuna göre yönlendirme yap (sadece veri geldiğinde).
    ref.listen(authNotifierProvider, (previous, next) {
      next.whenData((state) {
        if (state.isLoading) return;
        if (!state.isSignedIn) {
          GoRouter.of(context).go('/welcome');
        } else if (state.profile == null ||
            !(state.profile?.onboardingCompleted ?? false)) {
          GoRouter.of(context).go('/profile-setup');
        } else {
          GoRouter.of(context).go('/home');
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.pagePadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const MimoLogo(variant: 'text', size: 200),
                      const SizedBox(height: AppDimens.spacingL),
                      Text(
                        AppStrings.appName,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: AppDimens.spacingS),
                      const Text(
                        'Özel bir kişiden küçük bir not.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimens.spacingXxl),
                      const _FloatingHearts(),
                      if (authAsync.isLoading) ...[
                        const SizedBox(height: AppDimens.spacingL),
                        const CircularProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating decorative hearts and stars.
class _FloatingHearts extends StatefulWidget {
  const _FloatingHearts();

  @override
  State<_FloatingHearts> createState() => _FloatingHeartsState();
}

class _FloatingHeartsState extends State<_FloatingHearts>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _floating(String emoji, double offsetX, double offsetY, double delay) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        final y = offsetY + (value - 0.5) * 12;
        return Transform.translate(offset: Offset(offsetX, y), child: child);
      },
      child: Text(emoji, style: const TextStyle(fontSize: 24)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _floating('❤️', -10, 0, 0),
        const SizedBox(width: 12),
        _floating('✨', 10, -6, 0.5),
        const SizedBox(width: 12),
        _floating('🌸', -6, 6, 1),
      ],
    );
  }
}
