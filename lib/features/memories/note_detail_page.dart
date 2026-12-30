import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mimo/core/components/circle_icon_button.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/utilities/color_utils.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';

class NoteDetailPage extends ConsumerStatefulWidget {
  const NoteDetailPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends ConsumerState<NoteDetailPage> {
  bool _markingSeen = false;
  final Set<String> _locallySeenNoteIds = {};

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);
    final feed = userId == null ? null : ref.watch(noteFeedProvider(userId));
    final loadedItems = feed?.valueOrNull;
    final entry = loadedItems == null
        ? null
        : _findEntry(loadedItems, widget.noteId);

    final needsSeenUpdate =
        entry != null &&
        entry.isIncoming &&
        !entry.note.isSeen &&
        !_locallySeenNoteIds.contains(entry.note.id);
    if (needsSeenUpdate && userId != null && !_markingSeen) {
      final noteToMark = entry.note;
      final activeUserId = userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_markingSeen) _markSeen(noteToMark, activeUserId);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.pagePadding,
                AppDimens.spacingS,
                AppDimens.pagePadding,
                AppDimens.spacingS,
              ),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: Icons.chevron_left,
                    onPressed: () => context.pop(),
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
            Expanded(
              child: feed == null
                  ? const _DetailMessage('Notu görmek için giriş yap.')
                  : feed.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => _DetailMessage(
                        'Not yüklenemedi.',
                        onRetry: () {
                          if (userId != null) {
                            ref.invalidate(noteFeedProvider(userId));
                          }
                        },
                      ),
                      data: (entries) {
                        final found = _findEntry(entries, widget.noteId);
                        if (found == null) {
                          return const _DetailMessage(
                            'Bu not bulunamadı veya artık erişilemiyor.',
                          );
                        }
                        return _NoteContent(entry: found);
                      },
                    ),
            ),
            if (needsSeenUpdate)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppDimens.pagePadding,
                  AppDimens.spacingS,
                  AppDimens.pagePadding,
                  AppDimens.pagePadding + MediaQuery.of(context).padding.bottom,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: AppDimens.buttonHeightDetail,
                  child: PillButton(
                    text: 'Görüldü olarak işaretle',
                    variant: PillButtonVariant.primary,
                    onPressed: userId == null || _markingSeen
                        ? null
                        : () => _markSeen(entry.note, userId),
                    icon: Icons.check,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _markSeen(Note note, String userId) async {
    if (_markingSeen || note.isSeen || note.recipientId != userId) return;
    setState(() => _markingSeen = true);
    try {
      await ref
          .read(noteRepositoryProvider)
          .updateDeliveryStatus(noteId: note.id, status: DeliveryStatus.seen);
      _locallySeenNoteIds.add(note.id);
      ref.invalidate(userNotesProvider(userId));
      ref.invalidate(noteFeedProvider(userId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not görüldü olarak işaretlenemedi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _markingSeen = false);
    }
  }
}

NoteFeedEntry? _findEntry(List<NoteFeedEntry> entries, String noteId) {
  for (final entry in entries) {
    if (entry.note.id == noteId) return entry;
  }
  return null;
}

class _NoteContent extends StatelessWidget {
  const _NoteContent({required this.entry});
  final NoteFeedEntry entry;

  @override
  Widget build(BuildContext context) {
    final note = entry.note;
    final senderName = entry.isIncoming ? entry.displayName : 'Sen';
    return ListView(
      padding: const EdgeInsets.all(AppDimens.pagePadding),
      children: [
        Row(
          children: [
            InitialAvatar(name: senderName, size: AppDimens.avatarMedium),
            const SizedBox(width: AppDimens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat(
                      'd MMMM yyyy, HH:mm',
                      'tr_TR',
                    ).format(note.createdAt.toLocal()),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(
              note.isSeen ? Icons.done_all : Icons.done,
              color: note.isSeen ? AppColors.primary : AppColors.textSecondary,
            ),
          ],
        ),
        const SizedBox(height: AppDimens.spacingL),
        Stack(
          children: [
            Positioned.fill(
              child: Container(
                padding: const EdgeInsets.all(AppDimens.spacingM),
                decoration: BoxDecoration(
                  color: colorFromHex(note.backgroundColor),
                  borderRadius: BorderRadius.circular(AppDimens.radiusHero),
                  border: Border.all(color: AppColors.heroBorder),
                ),
              ),
            ),
            if (note.imageUrl != null)
              Positioned(
                left: AppDimens.spacingM,
                right: AppDimens.spacingM,
                top: AppDimens.spacingM,
                bottom: AppDimens.spacingM + 28,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.radiusDrawing),
                  child: Image.network(
                    note.imageUrl!,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 180,
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 14,
              bottom: 12,
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  senderName,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.65),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (note.content?.trim().isNotEmpty == true && note.imageUrl == null)
              Positioned(
                left: AppDimens.spacingM,
                right: AppDimens.spacingM,
                top: AppDimens.spacingM,
                bottom: AppDimens.spacingM + 28,
                child: Text(
                  note.content!,
                  style: TextStyle(
                    fontSize: 16,
                    color: textColorForBackground(
                      colorFromHex(note.backgroundColor),
                    ),
                    height: 1.6,
                  ),
                ),
              ),
            if (note.imageUrl == null &&
                note.content?.trim().isNotEmpty != true)
              Positioned(
                left: AppDimens.spacingM,
                right: AppDimens.spacingM,
                top: AppDimens.spacingM,
                bottom: AppDimens.spacingM + 28,
                child: const Text(
                  'Bu notta içerik bulunmuyor.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppDimens.spacingL),
        if (note.expirationDate != null)
          Text(
            note.isExpired
                ? 'Bu notun süresi dolmuş.'
                : 'Not ${DateFormat('d MMM yyyy, HH:mm').format(note.expirationDate!.toLocal())} tarihine kadar görünür.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
      ],
    );
  }
}

class _DetailMessage extends StatelessWidget {
  const _DetailMessage(this.message, {this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        if (onRetry != null)
          IconButton(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, color: AppColors.primary),
          ),
      ],
    ),
  );
}
