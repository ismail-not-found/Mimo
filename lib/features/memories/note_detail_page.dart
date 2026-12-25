/// Mimo — Not Detayı ekranı (/notes/:id).
/// Koyu tema: not görüntüleme, sonraki nota geçiş, görüldü işaretleme.
import 'package:flutter/material.dart';
import 'package:mimo/core/components/circle_icon_button.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/components/status_pill.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class NoteDetailPage extends StatelessWidget {
  final String noteId;

  const NoteDetailPage({super.key, required this.noteId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Üst bar: geri butonu + başlık
            Container(
              height: AppDimens.buttonHeight + MediaQuery.of(context).padding.top,
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: SafeArea(
                top: true,
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.pagePadding,
                    AppDimens.spacingM,
                    AppDimens.pagePadding,
                    AppDimens.spacingS,
                  ),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.chevron_left,
                        onPressed: () => context.pop(),
                        size: AppDimens.iconButtonSize,
                      ),
                      const SizedBox(width: AppDimens.spacingM),
                      const Text(
                        'Not Detayı',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gönderici + tarih + durum
                    Row(
                      children: [
                        InitialAvatar(
                          name: 'Kerem',
                          size: AppDimens.avatarMedium,
                        ),
                        const SizedBox(width: AppDimens.spacingM),
                        Column(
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
                        const Spacer(),
                        const StatusPill(
                          icon: Icons.access_time,
                          text: 'Yeni not',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.spacingL),

                    // Not kartı: 1:1 çizim + metin
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.heroCard,
                        borderRadius: BorderRadius.circular(AppDimens.radiusHero),
                        border: Border.all(
                          color: AppColors.heroBorder,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: double.infinity,
                                height: double.infinity,
                                constraints: BoxConstraints(
                                  maxHeight: 260,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.paper,
                                  borderRadius: BorderRadius.circular(
                                    AppDimens.radiusDrawing,
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'El yazısı notu',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              // Sağ kenara taşan chevron-right
                              Positioned(
                                right: -16,
                                top: MediaQuery.of(context).size.height * 0.3 -
                                    24,
                                child: CircleIconButton(
                                  icon: Icons.chevron_right,
                                  onPressed: () {},
                                  size: AppDimens.iconButtonSize,
                                  backgroundColor: AppColors.surfaceRaised,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimens.spacingL),
                          Padding(
                            padding: const EdgeInsets.all(
                              AppDimens.spacingL,
                            ),
                            child: const Text(
                              'Bugün seni çok özledim, kahve molasında çizdim',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),

                    // Bilgi şeridi
                    Container(
                      padding: const EdgeInsets.all(AppDimens.spacingL),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusInput,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.favorite,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppDimens.spacingS),
                          Expanded(
                            child: Text(
                              'Ana ekran widget\'ında görünüyor',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const Text(
                            'Özel Bağlantı',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),
                  ],
                ),
              ),
            ),

            // Altta sabit "Görüldü Olarak İşaretle" butonu
            Container(
              width: double.infinity,
              color: AppColors.background,
              padding: EdgeInsets.all(
                AppDimens.pagePadding +
                    MediaQuery.of(context).padding.bottom,
              ),
              child: SizedBox(
                height: AppDimens.buttonHeightDetail,
                child: PillButton(
                  text: 'Görüldü Olarak İşaretle',
                  variant: PillButtonVariant.primary,
                  onPressed: () {},
                  icon: Icons.check,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
