/// Mimo — Profil ekranı (/profile).
/// Koyu tema: avatar, widget/davet ayarları, bağlantılarım, koparma onayı.
import 'package:flutter/material.dart';
import 'package:mimo/core/components/circle_icon_button.dart';
import 'package:mimo/core/components/grouped_card.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/components/section_header.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: "Profil" + connect-friend butonu
              Padding(
                padding: const EdgeInsets.only(
                  bottom: AppDimens.spacingL,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Profil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    CircleIconButton(
                      icon: Icons.group,
                      onPressed: () => context.go(AppRoutes.connectFriend),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimens.spacingL),

              // Avatar + isim + kullanıcı adı + Düzenle butonu
              Row(
                children: [
                  InitialAvatar(
                    name: 'Defne Yılmaz',
                    size: AppDimens.avatarLarge,
                  ),
                  const SizedBox(width: AppDimens.spacingL),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Defne Yılmaz',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '@defne',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PillButton(
                    text: 'Düzenle',
                    variant: PillButtonVariant.surface,
                    height: 40,
                    onPressed: () {},
                  ),
                ],
              ),

              const SizedBox(height: AppDimens.spacingL),

              // --- Widget ve Davet ---
              SectionHeader(
                title: 'Widget ve Davet',
              ),

              const SizedBox(height: AppDimens.spacingM),

              GroupedCard(
                child: Column(
                  children: [
                    _ProfileRow(
                      icon: Icons.grid_view,
                      title: 'Ana Ekran Widget\'ı',
                      value: 'Etkin',
                    ),
                    const Divider(
                      color: AppColors.divider,
                      height: 1,
                      indent: 80,
                    ),
                    _ProfileRow(
                      icon: Icons.book,
                      title: 'Widget Kurulum Rehberi',
                      value: 'Nasıl eklenir?',
                    ),
                    const Divider(
                      color: AppColors.divider,
                      height: 1,
                      indent: 80,
                    ),
                    _ProfileRow(
                      icon: Icons.copy,
                      title: 'Davet Kodum',
                      value: 'MIMO-4829',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimens.spacingL),

              // --- Bağlantılarım ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bağlantılarım',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.connectFriend),
                    child: const Text(
                      'Bağlantılar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimens.spacingM),

              GroupedCard(
                child: Column(
                  children: [
                    _ConnectionRow(
                      name: 'Kerem',
                      since: '14 Şubat',
                      onRemove: () => _showRemoveDialog(context, 'Kerem'),
                    ),
                    const Divider(
                      color: AppColors.divider,
                      height: 1,
                      indent: 80,
                    ),
                    _ConnectionRow(
                      name: 'Zeynep',
                      since: '2 Mart',
                      onRemove: () => _showRemoveDialog(context, 'Zeynep'),
                    ),
                    const Divider(
                      color: AppColors.divider,
                      height: 1,
                      indent: 80,
                    ),
                    _ConnectionRow(
                      name: 'Mert',
                      since: '19 Mayıs',
                      onRemove: () => _showRemoveDialog(context, 'Mert'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimens.spacingL),
            ],
          ),
        ),
      ),
    );
  }

  void _showRemoveDialog(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        ),
        title: const Text(
          'Bağlantıyı Kopar',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '$name ile bağlantınızı koparmak istediğinize emin misiniz?',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Vazgeç',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          PillButton(
            text: 'Bağlantıyı Kopar',
            variant: PillButtonVariant.danger,
            height: 40,
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: AppDimens.spacingXs,
      ),
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.iconTile,
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        ),
        child: Icon(
          icon,
          color: AppColors.textPrimary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _ConnectionRow extends StatelessWidget {
  const _ConnectionRow({
    required this.name,
    required this.since,
    required this.onRemove,
  });

  final String name;
  final String since;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: AppDimens.spacingXs,
      ),
      leading: InitialAvatar(
        name: name,
        size: 40,
      ),
      title: Text(
        name,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        '$since\'ten beri bağlı',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.dangerSoft,
          borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.close,
              size: 16,
              color: AppColors.danger,
            ),
            const SizedBox(width: 4),
            Text(
              'Bağlantıyı Kopar',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
      ),
      onTap: onRemove,
    );
  }
}
