/// Mimo — Home ekranı (Bugün).
/// Koyu tema tasarım spec'ine uygun: tarih/selamla, kişi chip'leri, hero not kartı, son notlar.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:mimo/core/components/circle_icon_button.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/note_list_tile.dart';
import 'package:mimo/core/components/person_chip.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/components/section_header.dart';
import 'package:mimo/core/components/status_pill.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:go_router/go_router.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Saat bazlı selamlama
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Günaydın';
    } else if (hour < 18) {
      greeting = 'İyi günler';
    } else if (hour < 22) {
      greeting = 'İyi akşamlar';
    } else {
      greeting = 'İyi geceler';
    }

    // Tarih: 14 Haziran Cumartesi
    initializeDateFormatting('tr_TR', null);
    final now = DateTime.now();
    final dateFormat = DateFormat('d MMMM EEEE', 'tr_TR');
    final formattedDate = dateFormat.format(now);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: tarih + selamla + profil fotoğrafı
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimens.pagePadding,
                AppDimens.spacingL,
                AppDimens.pagePadding,
                AppDimens.spacingS,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppDimens.spacingXs),
                      Text(
                        '$greeting,\nDefne',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                  InitialAvatar(
                    name: 'Defne Yılmaz',
                    size: AppDimens.avatarMedium,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Kişi chip'leri (yatay kaydırılabilir)
            SizedBox(
              height: AppDimens.chipHeight,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                children: const [
                  PersonChip(
                    name: 'Kerem',
                    isSelected: true,
                    hasUnread: true,
                  ),
                  PersonChip(
                    name: 'Zeynep',
                    isSelected: false,
                    hasUnread: false,
                  ),
                  PersonChip(
                    name: 'Mert',
                    isSelected: false,
                    hasUnread: false,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Hero not kartı
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.pagePadding,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.heroCard,
                  borderRadius: BorderRadius.circular(AppDimens.radiusHero),
                  border: Border.all(
                    color: AppColors.heroBorder,
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.all(AppDimens.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Satır: avatar + isim + saat + StatusPill
                    Row(
                      children: [
                        InitialAvatar(
                          name: 'Kerem',
                          size: 36,
                        ),
                        const SizedBox(width: AppDimens.spacingS),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Kerem',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Bugün, 14:20',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusPill(
                          icon: Icons.grid_view,
                          text: 'Ana Ekran Widget\'ı',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.spacingL),

                    // Çizim alanı (paper zemin, radius 14, oran 9:7)
                    Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusDrawing,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Çizim önizleme',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),

                    // Not metni
                    const Text(
                      'Bugün seni çok özledim, kahve molasında çizdim',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),

                    // Butonlar: "Görüldü olarak işaretle" + scan butonu
                    Row(
                      children: [
                        Expanded(
                          child: PillButton(
                            text: 'Görüldü olarak işaretle',
                            variant: PillButtonVariant.primary,
                            onPressed: () {},
                            icon: Icons.check,
                          ),
                        ),
                        const SizedBox(width: AppDimens.spacingM),
                        CircleIconButton(
                          icon: Icons.search,
                          onPressed: () {},
                          backgroundColor: AppColors.surfaceRaised,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppDimens.spacingL),

            // "Son Notlar" bölümü
            SectionHeader(
              title: 'Son Notlar',
              trailing: const Text(
                'Tüm geçmiş',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              onTrailingTap: () => context.go(AppRoutes.memories),
            ),

            const SizedBox(height: AppDimens.spacingM),

            // Not listesi (mock veri)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.pagePadding,
              ),
              child: Column(
                children: [
                  NoteListTile(
                    avatar: InitialAvatar(name: 'Kerem', size: 56),
                    name: 'Kerem',
                    time: '14:20',
                    preview: 'Bugün seni çok özledim, kahve molasında çizdim',
                    hasUnread: true,
                    isSeen: false,
                    onTap: () {},
                  ),
                  NoteListTile(
                    avatar: InitialAvatar(name: 'Defne Yılmaz', size: 56),
                    name: 'Defne Yılmaz',
                    time: '21:05',
                    preview: 'Akşam görüşürüz!',
                    hasUnread: false,
                    isSeen: true,
                    onTap: () {},
                  ),
                  NoteListTile(
                    avatar: InitialAvatar(name: 'Kerem', size: 56),
                    name: 'Kerem',
                    time: '08:45',
                    preview: 'Yağmur başladı, şemsiyeni unutma',
                    hasUnread: false,
                    isSeen: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimens.spacingL),
          ],
        ),
      ),
    );
  }
}
