/// Mimo — Connect Friend ekranı (/connect-friend).
/// Koyu tema: davet kodu, kod girişi, aktif bağlantılar.
import 'package:flutter/material.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/components/section_header.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class ConnectFriendScreen extends StatefulWidget {
  const ConnectFriendScreen({super.key});

  @override
  State<ConnectFriendScreen> createState() => _ConnectFriendScreenState();
}

class _ConnectFriendScreenState extends State<ConnectFriendScreen> {
  final _codeController = TextEditingController();
  String _selectedConnection = 'Kerem';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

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
              // Header: "Bağlantılar"
              const Padding(
                padding: EdgeInsets.only(bottom: AppDimens.spacingL),
                child: Text(
                  'Bağlantılar',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // --- Davet kartı ---
              Container(
                padding: const EdgeInsets.all(AppDimens.spacingL),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Senin Davet Kodun',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.group,
                            color: AppColors.textPrimary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.spacingS),
                    const Text(
                      'MIMO-4829',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingM),
                    const Text(
                      'Sevdiğin biriyle yalnızca ikinize özel bir el yazısı not alanı açmak için kodunu paylaş.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),
                    // İki buton: Kodu Kopyala + Paylaş
                    Row(
                      children: [
                        Expanded(
                          child: PillButton(
                            text: 'Kodu Kopyala',
                            variant: PillButtonVariant.primary,
                            onPressed: () {},
                            icon: Icons.copy,
                          ),
                        ),
                        const SizedBox(width: AppDimens.spacingM),
                        SizedBox(
                          width: double.infinity,
                          child: PillButton(
                            text: 'Paylaş',
                            variant: PillButtonVariant.outline,
                            onPressed: () {},
                            icon: Icons.share,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimens.spacingL),

              // --- Davet Kodu Gir ---
              const Text(
                'Davet Kodu Gir',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.spacingM),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'Örn. MIMO-1234',
                        prefixIcon: const Icon(Icons.vpn_key_rounded, size: 20),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.spacingL,
                          vertical: AppDimens.spacingM,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusInput,
                          ),
                          borderSide: BorderSide(
                            color: AppColors.divider,
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusInput,
                          ),
                          borderSide: BorderSide(
                            color: AppColors.divider,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusInput,
                          ),
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingM),
                  SizedBox(
                    height: AppDimens.buttonHeight,
                    child: PillButton(
                      text: 'Bağlan',
                      variant: PillButtonVariant.surface,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimens.spacingL),

              // --- Aktif Bağlantılar ---
              SectionHeader(
                title: 'Aktif Bağlantılar',
                trailing: const Text(
                  '3 kişi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              const SizedBox(height: AppDimens.spacingM),

              // Bağlantı satırları
              Column(
                children: [
                  _ConnectionRow(
                    name: 'Kerem',
                    subtitle: 'Ana ekran widget\'ı açık · Bugün, 14:20',
                    isSelected: true,
                    hasUnread: true,
                    onTap: () {
                      setState(() => _selectedConnection = 'Kerem');
                    },
                  ),
                  _ConnectionRow(
                    name: 'Zeynep',
                    subtitle: 'Ana ekran widget\'ı açık · 10 Haziran',
                    isSelected: false,
                    hasUnread: false,
                    onTap: () {
                      setState(() => _selectedConnection = 'Zeynep');
                    },
                  ),
                  _ConnectionRow(
                    name: 'Mert',
                    subtitle: 'Widget henüz eklenmedi · 8 Haziran',
                    isSelected: false,
                    hasUnread: false,
                    onTap: () {
                      setState(() => _selectedConnection = 'Mert');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionRow extends StatelessWidget {
  const _ConnectionRow({
    required this.name,
    required this.subtitle,
    required this.isSelected,
    required this.hasUnread,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final bool isSelected;
  final bool hasUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingL,
          vertical: AppDimens.spacingXs,
        ),
        onTap: onTap,
        leading: Stack(
          children: [
            InitialAvatar(
              name: name,
              size: AppDimens.avatarMedium,
            ),
            if (hasUnread)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.unreadOnPrimary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.background,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: AppDimens.spacingS),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.spacingS,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: const Text(
                  'Seçili',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.textSecondary,
          size: 20,
        ),
      ),
    );
  }
}
