import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/note_list_tile.dart';
import 'package:mimo/core/components/section_header.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/core/utilities/color_utils.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';
import 'package:mimo/features/pairing/pairing_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    ConnectivityService.instance.isOnline.addListener(_onConnectivityChanged);
  }

  void _onConnectivityChanged() {
    if (ConnectivityService.instance.isOnline.value) {
      final userId = ref.read(authNotifierProvider).value?.user?.id;
      if (userId != null) {
        ref.invalidate(noteFeedProvider(userId));
        ref.invalidate(userNotesStreamProvider(userId));
      }
    }
  }

  @override
  void dispose() {
    ConnectivityService.instance.isOnline.removeListener(_onConnectivityChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.read(authNotifierProvider).value;
    final userId = auth?.user?.id;
    final nickname = auth?.profile?.nickname ?? 'Mimo';
    final now = DateTime.now();
    final greeting = switch (now.hour) {
      < 12 => 'Günaydın',
      < 18 => 'İyi günler',
      < 22 => 'İyi akşamlar',
      _ => 'İyi geceler',
    };
    final notes = userId == null ? null : ref.watch(noteFeedProvider(userId));
    final connections = userId == null
        ? null
        : ref.watch(connectedPeopleProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (userId == null) return;
            ref.invalidate(noteFeedProvider(userId));
            ref.invalidate(userNotesProvider(userId));
            ref.invalidate(connectedPeopleProvider(userId));
            await Future.wait([
              ref.read(noteFeedProvider(userId).future),
              ref.read(connectedPeopleProvider(userId).future),
            ]);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppDimens.spacingXxl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.pagePadding,
                  AppDimens.spacingL,
                  AppDimens.pagePadding,
                  AppDimens.spacingS,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('d MMMM EEEE', 'tr_TR').format(now),
                            style: GoogleFonts.lora(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.spacingXs),
                          Text(
                            '$greeting,\n$nickname',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InitialAvatar(
                      name: nickname,
                      size: AppDimens.avatarMedium,
                      backgroundColor: AppColors.primary,
                      textColor: Colors.white,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.spacingL),
              _ConnectionsStrip(state: connections),
              const SizedBox(height: AppDimens.spacingL),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                child: notes == null
                    ? const _EmptyNotesCard(
                        message: 'Notlarını görmek için tekrar giriş yap.',
                      )
                    : notes.when(
                        loading: () => const SizedBox(
                          height: 220,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, _) => _ErrorCard(
                          message: 'Notlar yüklenemedi.',
                          onRetry: () =>
                              ref.invalidate(noteFeedProvider(userId!)),
                        ),
                        data: (items) => items.isEmpty
                            ? const _EmptyNotesCard(
                                message: 'Henüz bir not yok. İlk notunu bırak.',
                              )
                            : _LatestNoteCard(
                                entry: items.first,
                                onOpen: () => context.pushNamed(
                                  'note-detail',
                                  pathParameters: {'id': items.first.note.id},
                                ),
                                onSeen: () => _markSeen(
                                  context,
                                  ref,
                                  userId!,
                                  items.first.note,
                                ),
                              ),
                      ),
              ),
              const SizedBox(height: AppDimens.spacingL),
              SectionHeader(
                title: 'Son Notlar',
                trailing: Text(
                  'Tüm geçmiş',
                  style: GoogleFonts.lora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                onTrailingTap: () => context.go(AppRoutes.memories),
              ),
              const SizedBox(height: AppDimens.spacingM),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                child: notes == null
                    ? const SizedBox.shrink()
                    : notes.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (error, _) => _ErrorCard(
                          message: 'Not listesi yüklenemedi.',
                          onRetry: () =>
                              ref.invalidate(noteFeedProvider(userId!)),
                        ),
                        data: (items) => items.isEmpty
                            ? const Text(
                                'Paylaştığınız notlar burada görünecek.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : Column(
                                children: items.take(5).map((entry) {
                                  final note = entry.note;
                                  return NoteListTile(
                                    avatar: InitialAvatar(
                                      name: entry.displayName,
                                      size: AppDimens.avatarMedium,
                                    ),
                                    name: entry.isIncoming
                                        ? entry.displayName
                                        : 'Sen · ${entry.displayName}',
                                    time: _formatNoteTime(note.createdAt),
                                    preview: _notePreview(note),
                                    hasUnread:
                                        entry.isIncoming && !note.isSeen,
                                    isSeen: !entry.isIncoming && note.isSeen,
                                    onTap: () => context.pushNamed(
                                      'note-detail',
                                      pathParameters: {'id': note.id},
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _markSeen(
    BuildContext context,
    WidgetRef ref,
    String userId,
    Note note,
  ) async {
    if (note.isSeen || note.recipientId != userId) return;
    try {
      await ref
          .read(noteRepositoryProvider)
          .updateDeliveryStatus(noteId: note.id, status: DeliveryStatus.seen);
      ref.invalidate(userNotesProvider(userId));
      ref.invalidate(noteFeedProvider(userId));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not görüldü olarak işaretlenemedi.')),
      );
    }
  }
}

class _ConnectionsStrip extends StatelessWidget {
  const _ConnectionsStrip({required this.state});

  final AsyncValue<List<ConnectedPerson>>? state;

  @override
  Widget build(BuildContext context) {
    if (state == null) return const SizedBox.shrink();
    return SizedBox(
      height: AppDimens.chipHeight,
      child: state!.when(
        loading: () => const Center(child: LinearProgressIndicator()),
        error: (error, _) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
          child: Text(
            'Bağlantılar yüklenemedi.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        data: (people) => people.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
                child: Text(
                  'Henüz aktif bağlantın yok.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                itemCount: people.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppDimens.spacingS),
                itemBuilder: (context, index) {
                  final person = people[index];
                  return ActionChip(
                    avatar: InitialAvatar(
                      name: person.nickname,
                      size: AppDimens.avatarChip,
                    ),
                    label: Text(person.nickname),
                    onPressed: () =>
                        context.push('/create?recipientId=${person.userId}'),
                  );
                },
              ),
      ),
    );
  }
}

class _LatestNoteCard extends StatelessWidget {
  const _LatestNoteCard({
    required this.entry,
    required this.onOpen,
    required this.onSeen,
  });

  final NoteFeedEntry entry;
  final VoidCallback onOpen;
  final VoidCallback onSeen;

  @override
  Widget build(BuildContext context) {
    final note = entry.note;
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusHero),
      onTap: onOpen,
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              AppDimens.spacingL,
              AppDimens.spacingL,
              AppDimens.spacingL,
              AppDimens.spacingL + 20,
            ),
            decoration: BoxDecoration(
              color: AppColors.heroCard,
              borderRadius: BorderRadius.circular(AppDimens.radiusHero),
              border: Border.all(color: AppColors.heroBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InitialAvatar(
                      name: entry.displayName,
                      size: 36,
                      backgroundColor: const Color(0xFF2F6265),
                      textColor: Colors.white,
                    ),
                    const SizedBox(width: AppDimens.spacingS),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat(
                              'd MMM, HH:mm',
                              'tr_TR',
                            ).format(note.createdAt.toLocal()),
                            style: GoogleFonts.lora(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.open_in_full, color: AppColors.textSecondary),
                  ],
                ),
                if (note.imageUrl != null) ...[
                  const SizedBox(height: AppDimens.spacingS),
                  FractionallySizedBox(
                    widthFactor: 0.8,
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppDimens.radiusDrawing,
                      ),
                      child: Image.network(
                        '${note.imageUrl}?t=${note.imageUrl.hashCode}',
                        fit: BoxFit.fitWidth,
                        errorBuilder: (context, error, stackTrace) {
                          debugPrint(
                            'RESIM_YÜKLEME_HATASI: noteId=${note.id}, imageUrl=${note.imageUrl}, error=$error',
                          );
                          debugPrint('StackTrace: $stackTrace');
                          return Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: colorFromHex(note.backgroundColor),
                              borderRadius: BorderRadius.circular(
                                AppDimens.radiusDrawing,
                              ),
                            ),
                            child: const Center(
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                if (note.content?.isNotEmpty == true) ...[
                  const SizedBox(height: AppDimens.spacingL),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimens.spacingM),
                    decoration: BoxDecoration(
                      color: colorFromHex(note.backgroundColor),
                      borderRadius: BorderRadius.circular(
                        AppDimens.radiusInput,
                      ),
                    ),
                    child: Text(
                      note.content!,
                      style: TextStyle(
                        fontSize: 15,
                        color: textColorForBackground(
                          colorFromHex(note.backgroundColor),
                        ),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppDimens.spacingL),
                if (entry.isIncoming && !note.isSeen)
                  Center(
                    child: TextButton.icon(
                      onPressed: onSeen,
                      icon: const Icon(Icons.check, size: 16),
                      label: Text(
                        'Görüldü olarak işaretle',
                        style: GoogleFonts.lora(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.primary,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                      ),
                    ),
                  )
                else
                  Text(
                    'Notu açmak için dokun',
                    style: GoogleFonts.lora(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
          Positioned(
            right: AppDimens.spacingM,
            bottom: AppDimens.spacingM,
            child: SizedBox(
              width: AppDimens.spacingM * 4,
              child: Text(
                entry.isPersonal
                    ? 'Kendin'
                    : entry.isIncoming
                    ? entry.displayName
                    : 'Sen',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.65),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNotesCard extends StatelessWidget {
  const _EmptyNotesCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppDimens.spacingXl),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
    ),
    child: Column(
      children: [
        const Icon(Icons.mail_outline, color: AppColors.primary, size: 36),
        const SizedBox(height: AppDimens.spacingM),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppDimens.spacingL),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        IconButton(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, color: AppColors.primary),
        ),
      ],
    ),
  );
}

String _notePreview(Note note) {
  final content = note.content?.trim();
  if (content != null && content.isNotEmpty) return content;
  return switch (note.type) {
    NoteType.text => 'Metin notu',
    NoteType.drawing => 'Bir çizim gönderdi',
    NoteType.mixed => 'Çizim ve not gönderdi',
  };
}

String _formatNoteTime(DateTime createdAt) {
  final local = createdAt.toLocal();
  final now = DateTime.now();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return DateFormat('HH:mm').format(local);
  }
  return DateFormat('d MMM', 'tr_TR').format(local);
}
