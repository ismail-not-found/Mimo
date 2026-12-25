/// Mimo — Not Detayı ekranı.
/// Notun büyük görünümü, yanıt verme ve tepki verme.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/features/reactions/reactions.dart';

class NoteDetailPage extends StatelessWidget {
  final String noteId;
  const NoteDetailPage({super.key, required this.noteId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Not Detayı'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: PaperCard(
        margin: const EdgeInsets.all(AppDimens.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Not içeriği alanı
            Container(
              width: double.infinity,
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.warmCream,
                borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                border: Border.all(color: AppColors.dividerColor),
              ),
              child: const Center(
                child: Text(
                  'El yazısı notunuz burada görünecek.',
                  style: TextStyle(fontSize: 18, color: AppColors.darkText),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Gönderici
            const ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.pastelLavender,
                child: Icon(Icons.person_rounded, color: AppColors.darkText),
              ),
              title: Text(
                'Arkadaşın',
                style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText),
              ),
              subtitle: Text(
                '2 gün önce',
                style: TextStyle(color: AppColors.darkText, fontSize: 12),
              ),
            ),
            const Divider(),
            const SizedBox(height: AppDimens.spacingL),

            // Tepkiler
            const Text(
              'Tepkiler',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkText),
            ),
            const SizedBox(height: AppDimens.spacingM),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ReactionButton(
                  type: ReactionType.heart,
                  isSelected: false,
                  onTap: () {},
                ),
                const SizedBox(width: AppDimens.spacingM),
                ReactionButton(
                  type: ReactionType.smile,
                  isSelected: false,
                  onTap: () {},
                ),
                const SizedBox(width: AppDimens.spacingM),
                ReactionButton(
                  type: ReactionType.hug,
                  isSelected: false,
                  onTap: () {},
                ),
                const SizedBox(width: AppDimens.spacingM),
                ReactionButton(
                  type: ReactionType.emoji,
                  isSelected: false,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingXl),

            // Hızlı yanıt
            const Text(
              'Hızlı Yanıt',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkText),
            ),
            const SizedBox(height: AppDimens.spacingM),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text(
                  'Yanıt Yaz',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Sil
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accentPink,
                  side: BorderSide(color: AppColors.accentPink, width: 1.5),
                ),
                child: const Text('Notu Sil'),
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
          ],
        ),
      ),
    );
  }
}
