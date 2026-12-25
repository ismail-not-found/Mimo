/// Mimo — Not Geçmişi ekranı (/memories).
/// Koyu tema: filtre chip'leri, tarih grupları (Bugün/Dün/Bu Hafta/Daha Eski), not satırları.
import 'package:flutter/material.dart';
import 'package:mimo/core/components/grouped_card.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/note_list_tile.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/components/section_header.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class MemoriesPage extends StatelessWidget {
  const MemoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: "Not Geçmişi" + seçili kişi hapı
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.pagePadding,
                AppDimens.spacingL,
                AppDimens.pagePadding,
                AppDimens.spacingS,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Not Geçmişi',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InitialAvatar(
                        name: 'Kerem',
                        size: 24,
                      ),
                      const SizedBox(width: AppDimens.spacingS),
                      const Text(
                        'Kerem',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppDimens.spacingS),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.unreadOnPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Filtre chip'leri
            SizedBox(
              height: AppDimens.chipHeight,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                children: [
                  PillButton(
                    text: 'Tümü',
                    variant: PillButtonVariant.primary,
                    onPressed: () {},
                  ),
                  const SizedBox(width: AppDimens.spacingS),
                  PillButton(
                    text: 'Benimkiler',
                    variant: PillButtonVariant.surface,
                    onPressed: () {},
                  ),
                  const SizedBox(width: AppDimens.spacingS),
                  PillButton(
                    text: 'Ondan Gelenler',
                    variant: PillButtonVariant.surface,
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Tarih grupları
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                children: [
                  // Grup: Bugün
                  GroupedCard(
                    title: 'Bugün',
                    trailing: const Text(
                      '3 not',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    child: Column(
                      children: [
                        NoteListTile(
                          avatar: InitialAvatar(name: 'Kerem', size: 56),
                          name: 'Kerem',
                          time: '14:20',
                          preview:
                              'Bugün seni çok özledim, kahve molasında çizdim',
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
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Grup: Dün
                  GroupedCard(
                    title: 'Dün',
                    trailing: const Text(
                      '2 not',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    child: Column(
                      children: [
                        NoteListTile(
                          avatar: InitialAvatar(name: 'Kerem', size: 56),
                          name: 'Kerem',
                          time: '08:45',
                          preview: 'Yağmur başladı, şemsiyeni unutma',
                          hasUnread: false,
                          isSeen: true,
                          onTap: () {},
                        ),
                        NoteListTile(
                          avatar: InitialAvatar(name: 'Defne Yılmaz', size: 56),
                          name: 'Defne Yılmaz',
                          time: '12:00',
                          preview: 'Günaydın',
                          hasUnread: false,
                          isSeen: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Grup: Bu Hafta
                  GroupedCard(
                    title: 'Bu Hafta',
                    trailing: const Text(
                      '1 not',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    child: Column(
                      children: [
                        NoteListTile(
                          avatar: InitialAvatar(name: 'Defne Yılmaz', size: 56),
                          name: 'Defne Yılmaz',
                          time: '12 Haz',
                          preview: 'Günaydın',
                          hasUnread: false,
                          isSeen: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Grup: Daha Eski
                  GroupedCard(
                    title: 'Daha Eski',
                    trailing: const Text(
                      '5 not',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'Daha eski not yok',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
