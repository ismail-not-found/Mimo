/// Mimo — NoteListTile: not satırı (56px kare görsel, ad, saat, önizleme, durum noktası).
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mimo/core/constants/app_constants.dart';

class NoteListTile extends StatelessWidget {
  const NoteListTile({
    super.key,
    required this.avatar,
    required this.name,
    required this.time,
    required this.preview,
    this.hasUnread = false,
    this.isSeen = false,
    this.onTap,
  });

  final Widget avatar;
  final String name;
  final String time;
  final String preview;
  final bool hasUnread;
  final bool isSeen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            bottom: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: Row(
          children: [
            avatar,
            const SizedBox(width: AppDimens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread)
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
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        time,
                        style: GoogleFonts.lora(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.spacingS),
            Expanded(
              child: Text(
                preview,
                style: GoogleFonts.lora(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppDimens.spacingS),
            if (isSeen)
              const Icon(Icons.check, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
