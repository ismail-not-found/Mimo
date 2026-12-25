/// Mimo — Profil ekranı.
/// Profil fotoğrafı, nickname, bağlı kişi ve ayarlar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/features/authentication/auth_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.spacingL),
        child: Column(
          children: [
            // Profil fotoğrafı alanı
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.pastelLavender,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowColor,
                    blurRadius: AppDimens.shadowBlur,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: AppColors.primaryPink, width: 3),
              ),
              child: const Center(
                child: Icon(Icons.person_rounded, size: 50, color: AppColors.darkText),
              ),
            ),
            const SizedBox(height: AppDimens.spacingM),
            Text(
              'Mimo Kullanıcısı',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppDimens.spacingS),
            Text(
              userId != null ? userId.substring(0, 8) : '—',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.darkText.withValues(alpha: 0.6),
                  ),
            ),
            const SizedBox(height: AppDimens.spacingXl),

            // Nickname düzenleme
            PaperCard(
              padding: const EdgeInsets.all(AppDimens.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.edit_rounded, size: 18, color: AppColors.primaryPink),
                      const SizedBox(width: AppDimens.spacingS),
                      Text(
                        'Adınız',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  TextFormField(
                    initialValue: 'Mimo Kullanıcısı',
                    decoration: const InputDecoration(
                      hintText: 'Takma adınızı girin',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Bağlı kişi
            PaperCard(
              padding: const EdgeInsets.all(AppDimens.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.link_rounded, size: 18, color: AppColors.softMint),
                      const SizedBox(width: AppDimens.spacingS),
                      Text(
                        'Bağlı Kişi',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  Container(
                    padding: const EdgeInsets.all(AppDimens.spacingM),
                    decoration: BoxDecoration(
                      color: AppColors.softMint.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                    ),
                    child: const Center(
                      child: Text(
                        'Henüz bağlı kişi yok',
                        style: TextStyle(color: AppColors.darkText),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go(AppRoutes.pairing),
                      child: const Text('Kişi Ekle / Davet Oluştur'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingXl),

            // Çıkış yap
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  ref.read(authNotifierProvider.notifier).signOut();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accentPink,
                  side: BorderSide(color: AppColors.accentPink, width: 1.5),
                ),
                child: const Text(AppStrings.signOut),
              ),
            ),
            if (authState.isLoading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
