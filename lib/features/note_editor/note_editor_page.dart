/// Mimo — Çizim Tuval ekranı (/create).
/// Koyu tema: üst bar, paper zeminli tuval, renk/kalınlık not inputu, gönder butonu.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/components/circle_icon_button.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/core/services/offline_queue_service.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/features/drawing/drawing_controller.dart';
import 'package:mimo/features/drawing/drawing_canvas.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';

class NoteEditorPage extends ConsumerStatefulWidget {
  final String? recipientId;

  const NoteEditorPage({super.key, this.recipientId});

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  late DrawingController _controller;
  Color _selectedColor = AppColors.primary;
  double _selectedWidth = 6.0;
  String _shortNote = '';
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _controller = DrawingController()
      ..selectedColor = _selectedColor
      ..selectedWidth = _selectedWidth;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _controller.strokes.isNotEmpty && widget.recipientId != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Üst bar: geri, başlık, rewind, trash-2, gönder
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleIconButton(
                          icon: Icons.close,
                          onPressed: () => context.pop(),
                          size: AppDimens.iconButtonSize,
                        ),
                        const SizedBox(width: AppDimens.spacingM),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Çizim Tuvalı',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Kerem için',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleIconButton(
                              icon: Icons.undo,
                              onPressed: _controller.undo,
                              backgroundColor: AppColors.surfaceRaised,
                              size: AppDimens.iconButtonSize,
                            ),
                            const SizedBox(width: AppDimens.spacingS),
                            CircleIconButton(
                              icon: Icons.delete,
                              onPressed: _controller.clear,
                              backgroundColor: AppColors.surfaceRaised,
                              size: AppDimens.iconButtonSize,
                            ),
                            const SizedBox(width: AppDimens.spacingS),
                            PillButton(
                              text: 'Gönder ↑',
                              variant: PillButtonVariant.primary,
                              height: 40,
                              onPressed: _onSendPressed,
                              icon: Icons.upload,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.spacingM),
                    // Çevrimdışı uyarı
                    if (!ConnectivityService.instance.isOnline.value)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.spacingM,
                          vertical: AppDimens.spacingS,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wifi_off,
                              size: 16,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: AppDimens.spacingS),
                            Text(
                              'Çevrimdışı - Not kuyraya alınacak',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.danger,
                              ),
                            ),
                            if (OfflineQueueService.instance.pendingCount > 0) ...[
                              const SizedBox(width: AppDimens.spacingS),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.danger,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${OfflineQueueService.instance.pendingCount} bekliyor',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Tuval: 16 boşluk, radius 24, 1px divider kenar, ızgara
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(AppDimens.pagePadding),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(AppDimens.radiusHero),
                border: Border.all(color: AppColors.divider, width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusHero),
                child: DrawingCanvas(
                  controller: _controller,
                  canvasSize: Size.infinite,
                  backgroundColor: AppColors.paper,
                ),
              ),
            ),
          ),

          // Alt araç paneli
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.divider, width: 1),
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppDimens.radiusHero),
                topRight: Radius.circular(AppDimens.radiusHero),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.spacingL),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Renk seçici + kalınlık seçici + not inputu (yatay)
                  Row(
                    children: [
                      // Renk daireleri
                      _buildColorDots(),
                      const Spacer(),
                      // Kalınlık seçici
                      _buildWidthSelector(),
                      const Spacer(),
                      // Kısa not inputu
                      Expanded(
                        flex: 2,
                        child: TextField(
                          onChanged: (value) {
                            setState(() => _shortNote = value);
                          },
                          maxLength: 120,
                          decoration: InputDecoration(
                            hintText: 'Kısa bir not ekle...',
                            hintStyle: TextStyle(
                              color: AppColors.textSecondary.withValues(alpha: 0.6),
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(
                              Icons.edit,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: AppColors.background,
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
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorDots() {
    final colors = [
      AppColors.surfaceRaised, // seçili, beyaz halka
      AppColors.primary,
      AppColors.danger,
      const Color(0xFF1F7A53),
      const Color(0xFFD97706),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: colors.map((color) {
        final isSelected = color == _selectedColor;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = color;
              _controller.selectedColor = color;
              _controller.isEraserMode = color == AppColors.surfaceRaised;
            });
          },
          child: Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: AppDimens.spacingS),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: AppColors.textPrimary, width: 2)
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWidthSelector() {
    final widths = [3.0, 6.0, 12.0];

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingM),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: widths.map((w) {
          final isSelected = w == _selectedWidth;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedWidth = w;
                _controller.selectedWidth = w;
              });
            },
            child: Container(
              width: w * 4,
              height: w * 4,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                shape: BoxShape.circle,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  bool get _canSend => _controller.strokes.isNotEmpty && widget.recipientId != null;

  void _onSendPressed() {
    if (_canSend && !_isSending) {
      _sendNote();
    }
  }

  Future<void> _sendNote() async {
    if (_controller.strokes.isEmpty || widget.recipientId == null) return;

    setState(() => _isSending = true);

    try {
      final pngBytes = await _controller.exportPNG(width: 1024, height: 1024);

      await ref.read(sendNoteProvider.notifier).sendNote(
            senderId: 'current_user_id',
            recipientId: widget.recipientId!,
            type: NoteType.drawing,
            content: _shortNote.isEmpty ? null : _shortNote,
            imageUrl: null,
          );

      if (mounted) {
        if (!ConnectivityService.instance.isOnline.value) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Çevrimdışı - Not kuyraya alındı, bağlantı dönünce gönderilecek',
              ),
              backgroundColor: AppColors.dangerSoft,
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          context.go('/connection-success');
        }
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
