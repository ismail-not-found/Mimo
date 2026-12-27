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
import 'package:mimo/data/models/note.dart';
import 'package:mimo/features/drawing/drawing_controller.dart';
import 'package:mimo/features/drawing/drawing_canvas.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/pairing/pairing_provider.dart';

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
  String? _selectedRecipientId;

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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildRecipientPicker(),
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
                    backgroundColor: AppColors.paper,
                  ),
                ),
              ),
            ),
            _buildToolPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppDimens.pagePadding,
        AppDimens.spacingS,
        AppDimens.pagePadding,
        AppDimens.spacingS,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleIconButton(
                icon: Icons.close,
                onPressed: () => context.pop(),
                size: AppDimens.iconButtonSize,
              ),
              const SizedBox(width: AppDimens.spacingS),
              const Expanded(
                child: Text(
                  'Çizim Tuvali',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              CircleIconButton(
                icon: Icons.undo,
                onPressed: _controller.undo,
                backgroundColor: AppColors.surfaceRaised,
                size: AppDimens.iconButtonSize,
              ),
              const SizedBox(width: AppDimens.spacingXs),
              CircleIconButton(
                icon: Icons.delete_outline,
                onPressed: _controller.clear,
                backgroundColor: AppColors.surfaceRaised,
                size: AppDimens.iconButtonSize,
              ),
              const SizedBox(width: AppDimens.spacingXs),
              SizedBox(
                width: 96,
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => PillButton(
                    text: _isSending ? 'Gönderiliyor' : 'Gönder',
                    variant: PillButtonVariant.primary,
                    height: 40,
                    onPressed: _canSend && !_isSending ? _onSendPressed : null,
                    icon: _isSending ? Icons.hourglass_top : Icons.upload,
                  ),
                ),
              ),
            ],
          ),
          if (!ConnectivityService.instance.isOnline.value)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.spacingS),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, size: 16, color: AppColors.danger),
                  const SizedBox(width: AppDimens.spacingS),
                  const Expanded(
                    child: Text(
                      'Çevrimdışı; not kuyruğa alınacak',
                      style: TextStyle(fontSize: 12, color: AppColors.danger),
                    ),
                  ),
                  if (OfflineQueueService.instance.pendingCount > 0)
                    Text(
                      '${OfflineQueueService.instance.pendingCount} bekliyor',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.danger,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecipientPicker() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const SizedBox.shrink();
    final people = ref.watch(connectedPeopleProvider(userId));
    return people.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(AppDimens.spacingM),
        child: Text(
          'Bağlantılar yüklenemedi: $error',
          style: const TextStyle(color: AppColors.danger),
        ),
      ),
      data: (connections) {
        if (connections.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppDimens.spacingM),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Not göndermek için önce aktif bir bağlantı kur.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.connectFriend),
                  child: const Text('Bağlan'),
                ),
              ],
            ),
          );
        }
        final requestedId = widget.recipientId;
        final validRequested = connections.any(
          (person) => person.userId == requestedId,
        );
        final selectedId =
            _selectedRecipientId != null &&
                connections.any(
                  (person) => person.userId == _selectedRecipientId,
                )
            ? _selectedRecipientId
            : validRequested
            ? requestedId
            : connections.length == 1
            ? connections.single.userId
            : null;
        if (requestedId != null && !validRequested) {
          return const Padding(
            padding: EdgeInsets.all(AppDimens.spacingM),
            child: Text(
              'Bu alıcıyla aktif bağlantı bulunamadı.',
              style: TextStyle(color: AppColors.danger),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.pagePadding,
            AppDimens.spacingS,
            AppDimens.pagePadding,
            0,
          ),
          child: DropdownButtonFormField<String>(
            value: selectedId,
            decoration: const InputDecoration(
              labelText: 'Kime gönderiyorsun?',
              prefixIcon: Icon(Icons.person_outline),
            ),
            items: connections
                .map(
                  (person) => DropdownMenuItem(
                    value: person.userId,
                    child: Text(person.nickname),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _selectedRecipientId = value),
          ),
        );
      },
    );
  }

  Widget _buildToolPanel() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppDimens.radiusHero),
          topRight: Radius.circular(AppDimens.radiusHero),
        ),
      ),
      padding: const EdgeInsets.all(AppDimens.spacingM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: AppDimens.spacingS,
            children: [_buildColorDots(), _buildWidthSelector()],
          ),
          const SizedBox(height: AppDimens.spacingM),
          TextField(
            onChanged: (value) => setState(() => _shortNote = value),
            maxLength: 120,
            maxLines: 1,
            decoration: InputDecoration(
              hintText: 'Kısa bir not ekle...',
              counterText: '',
              prefixIcon: const Icon(Icons.edit, size: 20),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimens.spacingM,
                vertical: AppDimens.spacingS,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                borderSide: BorderSide(color: AppColors.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                borderSide: BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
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

  bool get _canSend =>
      (_controller.strokes.isNotEmpty || _shortNote.trim().isNotEmpty) &&
      (widget.recipientId != null ||
          _selectedRecipientId != null ||
          _hasSingleConnection);

  bool get _hasSingleConnection {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return false;
    return ref.read(connectedPeopleProvider(userId)).valueOrNull?.length == 1;
  }

  void _onSendPressed() {
    if (_canSend && !_isSending) {
      _sendNote();
    }
  }

  Future<void> _sendNote() async {
    if (_controller.strokes.isEmpty && _shortNote.trim().isEmpty) return;

    setState(() => _isSending = true);

    try {
      final auth = ref.read(authNotifierProvider.notifier);
      final senderId = auth.currentUserId;
      if (senderId == null) {
        throw StateError('Not göndermek için oturum açmanız gerekiyor.');
      }
      final connections = await ref.read(
        connectedPeopleProvider(senderId).future,
      );
      final recipientId =
          widget.recipientId ??
          _selectedRecipientId ??
          (connections.length == 1 ? connections.single.userId : null);
      if (recipientId == null ||
          !connections.any((person) => person.userId == recipientId)) {
        throw StateError('Not göndermek için geçerli bir bağlantı seç.');
      }
      final hasDrawing = _controller.strokes.isNotEmpty;
      final pngBytes = hasDrawing
          ? await _controller.exportPNG(width: 1024, height: 1024)
          : null;

      await ref
          .read(sendNoteProvider.notifier)
          .sendNote(
            senderId: senderId,
            recipientId: recipientId,
            type: hasDrawing
                ? (_shortNote.trim().isEmpty
                      ? NoteType.drawing
                      : NoteType.mixed)
                : NoteType.text,
            content: _shortNote.trim().isEmpty ? null : _shortNote.trim(),
            imageBytes: pngBytes,
            senderNickname: auth.currentProfile?.nickname,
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
          ref.invalidate(userNotesProvider(senderId));
          ref.invalidate(noteFeedProvider(senderId));
          context.go(AppRoutes.home);
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Not gönderildi.')));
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
