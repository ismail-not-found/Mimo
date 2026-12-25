/// Mimo — Authentication ekranı (koyu tema).
/// Demo modu giriş/kayıt ekranı (Supabase credentials yokken).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/components/circle_icon_button.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:go_router/go_router.dart';

class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const InitialAvatar(
                name: 'Mimo',
                size: 64,
              ),
              const SizedBox(height: AppDimens.spacingL),
              Text(
                AppStrings.welcome,
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingS),
              Text(
                'Supabase yapılandırılmadı. Demo modu için devam edin.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary.withValues(alpha: 0.6),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingXl),
              if (authState.isLoading)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: AppDimens.buttonHeight,
                      child: PillButton(
                        text: AppStrings.signIn,
                        variant: PillButtonVariant.primary,
                        onPressed: () {
                          context.go(AppRoutes.home);
                        },
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingM),
                    SizedBox(
                      width: double.infinity,
                      height: AppDimens.buttonHeight,
                      child: PillButton(
                        text: AppStrings.signUp,
                        variant: PillButtonVariant.outline,
                        onPressed: () {
                          context.go(AppRoutes.home);
                        },
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppDimens.spacingL),
              TextButton(
                onPressed: () {},
                child: const Text('Şifrenizi mı unuttunuz?'),
              ),
              const SizedBox(height: AppDimens.spacingL),
              // Supabase credential yokken otomatik yönlendirme
              if (authState.hasValue && !authState.isLoading)
                const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}
