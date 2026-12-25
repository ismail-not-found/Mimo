/// Mimo — Not Editörü ekranı.
/// Çizim, metin, sticker ve kağıt arkaplan ile not oluşturma.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/features/drawing/drawing_controller.dart';
import 'package:mimo/features/drawing/drawing_canvas.dart';
import 'package:mimo/features/drawing/drawing_models.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';

class NoteEditorPage extends ConsumerStatefulWidget {
  final String? recipientId;

  const NoteEditorPage({super.key, this.recipientId});

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  late DrawingController _controller;
  Color _paperColor = AppColors.warmCream;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _controller = DrawingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Yeni Not'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.darkText),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.send_rounded, color: AppColors.primaryPink),
            onPressed: _controller.isEmpty || _isSending ? null : _sendNote,
          ),
        ],
      ),
      body: Column(
        children: [
          // Araç çubuğu
          _buildToolBar(context),
          const SizedBox(height: AppDimens.spacingM),

          // Renk seçici
          _buildColorPicker(context),
          const SizedBox(height: AppDimens.spacingM),

          // Kalınlık seçici
          _buildWidthPicker(context),
          const SizedBox(height: AppDimens.spacingM),

          // Çizim alanı (esnek)
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: AppDimens.spacingM),
              decoration: BoxDecoration(
                color: _paperColor,
                borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowColor,
                    blurRadius: AppDimens.shadowBlur,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                child: DrawingCanvas(
                  controller: _controller,
                  canvasSize: Size.infinite,
                  backgroundColor: _paperColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.spacingM),

          // Sticker seçici
          _buildStickerPicker(context),
          const SizedBox(height: AppDimens.spacingM),

          // Kağıt arkaplan seçici
          _buildPaperPicker(context),
          const SizedBox(height: AppDimens.spacingL),

          // Gönder butonu
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed:
                  _controller.isEmpty || widget.recipientId == null || _isSending
                      ? null
                      : _sendNote,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink,
                foregroundColor: AppColors.darkText,
                disabledBackgroundColor: AppColors.dividerColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                ),
              ),
              child: _isSending
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Notu Gönder',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          const SizedBox(height: AppDimens.spacingL),
        ],
      ),
    );
  }

  Widget _buildToolBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingM,
        vertical: AppDimens.spacingS,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ToolButton(
            icon: Icons.undo_rounded,
            label: 'Geri Al',
            onPressed: _controller.undo,
            enabled: true,
          ),
          _ToolButton(
            icon: Icons.redo_rounded,
            label: 'İleri Al',
            onPressed: _controller.redo,
            enabled: true,
          ),
          _ToolButton(
            icon: Icons.bug_report_rounded,
            label: 'Silgi',
            onPressed: () {
              setState(() {
                _controller.isEraserMode = !_controller.isEraserMode;
              });
            },
            active: _controller.isEraserMode,
          ),
          _ToolButton(
            icon: Icons.delete_rounded,
            label: 'Temizle',
            onPressed: _controller.clear,
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: AppDrawingColors.penColors.length,
        itemBuilder: (context, index) {
          final color = AppDrawingColors.penColors[index];
          final isSelected = color == _controller.selectedColor;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingS),
            child: GestureDetector(
              onTap: () {
                setState(() { _controller.selectedColor = color; _controller.isEraserMode = false; });
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.darkText : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWidthPicker(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: AppDrawingWidths.widths.map((w) {
        final isSelected = w == _controller.selectedWidth;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingS),
          child: GestureDetector(
            onTap: () => setState(() { _controller.selectedWidth = w; _controller.isEraserMode = false; }),
            child: Container(
              width: w * 2,
              height: w * 2,
              decoration: BoxDecoration(
                color: AppColors.darkText,
                shape: BoxShape.circle,
                border: isSelected ? Border.all(color: AppColors.primaryPink, width: 2) : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStickerPicker(BuildContext context) {
    final stickers = [
      ('❤️', 'Kalp'),
      ('✨', 'Yıldız'),
      ('🌸', 'Çiçek'),
      ('😊', 'Gülümseme'),
      ('🎀', 'Kuşak'),
      ('☁️', 'Bulut'),
      ('🐱', 'Kedi'),
      ('✍️', 'Yazı'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Stickerler',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: AppDimens.spacingS),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: stickers.length,
            itemBuilder: (context, index) {
              final (emoji, label) = stickers[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingS),
                child: GestureDetector(
                  onTap: () {
                    // Sticker ekleme — sonraki adımda canvas'a sticker layer eklenecek
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$label sticker added (soon)'),
                        backgroundColor: AppColors.primaryPink,
                      ),
                    );
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowColor,
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPaperPicker(BuildContext context) {
    final papers = [
      ('Krem Kağıt', AppColors.warmCream),
      ('Pembe Sticky', AppColors.primaryPink),
      ('Lavender', AppColors.pastelLavender),
      ('Sarı Memo', AppColors.pastelYellow),
      ('Soft Mint', AppColors.softMint),
      ('Minimal Beyaz', Colors.white),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kağıt Stili',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: AppDimens.spacingS),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: papers.length,
            itemBuilder: (context, index) {
              final (name, color) = papers[index];
              final isSelected = color == _paperColor;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingS),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _paperColor = color;
                    });
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                      border: isSelected
                          ? Border.all(color: AppColors.darkText, width: 2)
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Not gönderme akışı: PNG export → Supabase Storage → notes tablosu → widget kanalı.
  Future<void> _sendNote() async {
    if (_controller.isEmpty || widget.recipientId == null) return;

    setState(() => _isSending = true);

    try {
      // 1. Çizimi PNG'e dönüştür
      final pngBytes = await _controller.exportPNG(width: 800, height: 1000);

      // 2. Supabase Storage'a yükle (note_assets bucket)
      final fileName =
          'notes/${DateTime.now().millisecondsSinceEpoch}.png';
      final tempFile = File('${Directory.systemTemp.path}/$fileName');
      await tempFile.writeAsBytes(pngBytes);
      await SupabaseService()
          .client
          .storage
          .from('note_assets')
          .upload(fileName, tempFile);
      await tempFile.delete();
      final imageUrl = SupabaseService()
          .client
          .storage
          .from('note_assets')
          .getPublicUrl(fileName);

      // 3. Note gönder (note_provider üzerinden, widget kanalı da içinde çağrılır)
      await ref.read(sendNoteProvider.notifier).sendNote(
            senderId: SupabaseService().currentUserId!,
            recipientId: widget.recipientId!,
            type: NoteType.drawing,
            content: null,
            imageUrl: imageUrl,
          );

      if (mounted) {
        context.go('/connection-success');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gönderim başarısız: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool active;
  final bool enabled;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon, color: active ? AppColors.primaryPink : AppColors.darkText),
          onPressed: enabled ? onPressed : null,
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: active ? AppColors.primaryPink : AppColors.darkText.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
