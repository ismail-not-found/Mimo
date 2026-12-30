/// Mimo — Connection success screen (koyu tema).
/// Başarılı arkadaş bağlantısı sonrası gösterilen ekran.
import 'package:flutter/material.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:go_router/go_router.dart';

class ConnectionSuccessScreen extends StatelessWidget {
  const ConnectionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 650;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.pagePadding,
                    vertical: AppDimens.spacingM,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                      const Text(
                        'Bağlantı kuruldu!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimens.spacingS),
                      const Text(
                        'İkinize özel küçük notlar için hazırsınız.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: compact
                            ? AppDimens.spacingL
                            : AppDimens.spacingXxl,
                      ),
                      Container(
                        width: compact ? 160 : 200,
                        height: compact ? 128 : 160,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusCard,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowColor,
                              blurRadius: AppDimens.shadowBlur,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '📝',
                            style: TextStyle(fontSize: compact ? 52 : 64),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: compact
                            ? AppDimens.spacingL
                            : AppDimens.spacingXxl,
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: AppDimens.buttonHeight,
                        child: PillButton(
                          text: 'İlk notu bırak',
                          variant: PillButtonVariant.primary,
                          onPressed: () => context.go(AppRoutes.create),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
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
