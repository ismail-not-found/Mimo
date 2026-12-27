import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mimo/core/components/grouped_card.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/note_list_tile.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/data/models/note.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';

enum _NoteFilter { all, sent, received }

class MemoriesPage extends ConsumerStatefulWidget {
  const MemoriesPage({super.key});

  @override
  ConsumerState<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends ConsumerState<MemoriesPage> {
  _NoteFilter _filter = _NoteFilter.all;

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);
    final feed = userId == null ? null : ref.watch(noteFeedProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimens.pagePadding,
                AppDimens.spacingL,
                AppDimens.pagePadding,
                AppDimens.spacingS,
              ),
              child: Text(
                'Not Geçmişi',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            SizedBox(
              height: AppDimens.chipHeight,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                ),
                children: [
                  _filterChip('Tümü', _NoteFilter.all),
                  const SizedBox(width: AppDimens.spacingS),
                  _filterChip('Gönderdiklerim', _NoteFilter.sent),
                  const SizedBox(width: AppDimens.spacingS),
                  _filterChip('Aldıklarım', _NoteFilter.received),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            Expanded(
              child: feed == null
                  ? const _MessageState(
                      icon: Icons.lock_outline,
                      message: 'Not geçmişini görmek için giriş yap.',
                    )
                  : feed.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => _MessageState(
                        icon: Icons.cloud_off_outlined,
                        message: 'Not geçmişi yüklenemedi.',
                        action: TextButton.icon(
                          onPressed: () {
                            if (userId != null) {
                              ref.invalidate(noteFeedProvider(userId));
                            }
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Yeniden dene'),
                        ),
                      ),
                      data: (items) {
                        final filtered = items.where((entry) {
                          return switch (_filter) {
                            _NoteFilter.all => true,
                            _NoteFilter.sent => !entry.isIncoming,
                            _NoteFilter.received => entry.isIncoming,
                          };
                        }).toList();
                        if (filtered.isEmpty) {
                          return _MessageState(
                            icon: Icons.mail_outline,
                            message: items.isEmpty
                                ? 'Henüz paylaşılan bir not yok.'
                                : 'Bu filtrede gösterilecek not yok.',
                          );
                        }
                        return RefreshIndicator(
                          onRefresh: () async {
                            if (userId == null) return;
                            ref.invalidate(userNotesProvider(userId));
                            ref.invalidate(noteFeedProvider(userId));
                            await ref.read(noteFeedProvider(userId).future);
                          },
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.pagePadding,
                            ),
                            children: _buildGroups(filtered),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, _NoteFilter filter) {
    final selected = _filter == filter;
    return PillButton(
      text: label,
      variant: selected ? PillButtonVariant.primary : PillButtonVariant.surface,
      onPressed: () => setState(() => _filter = filter),
    );
  }

  List<Widget> _buildGroups(List<NoteFeedEntry> entries) {
    final today = DateTime.now();
    final startToday = DateTime(today.year, today.month, today.day);
    final startYesterday = startToday.subtract(const Duration(days: 1));
    final startWeek = startToday.subtract(Duration(days: today.weekday - 1));
    final groups = <String, List<NoteFeedEntry>>{
      'Bugün': [],
      'Dün': [],
      'Bu hafta': [],
      'Daha eski': [],
    };

    for (final entry in entries) {
      final date = entry.note.createdAt.toLocal();
      final day = DateTime(date.year, date.month, date.day);
      final title = day == startToday
          ? 'Bugün'
          : day == startYesterday
          ? 'Dün'
          : !day.isBefore(startWeek)
          ? 'Bu hafta'
          : 'Daha eski';
      groups[title]!.add(entry);
    }

    return groups.entries.where((group) => group.value.isNotEmpty).expand((
      group,
    ) {
      return [
        GroupedCard(
          title: group.key,
          trailing: Text(
            '${group.value.length} not',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          child: Column(
            children: group.value.map((entry) {
              final note = entry.note;
              return NoteListTile(
                avatar: InitialAvatar(
                  name: entry.displayName,
                  size: AppDimens.avatarMedium,
                ),
                name: entry.isIncoming
                    ? entry.displayName
                    : 'Sen · ${entry.displayName}',
                time: DateFormat(
                  'd MMM, HH:mm',
                  'tr_TR',
                ).format(note.createdAt.toLocal()),
                preview: _preview(note),
                hasUnread: entry.isIncoming && !note.isSeen,
                isSeen: !entry.isIncoming && note.isSeen,
                onTap: () => context.pushNamed(
                  'note-detail',
                  pathParameters: {'id': note.id},
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppDimens.spacingL),
      ];
    }).toList();
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppDimens.spacingXxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 40),
          const SizedBox(height: AppDimens.spacingM),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (action != null) action!,
        ],
      ),
    ),
  );
}

String _preview(Note note) {
  final content = note.content?.trim();
  if (content != null && content.isNotEmpty) return content;
  return switch (note.type) {
    NoteType.text => 'Metin notu',
    NoteType.drawing => 'Bir çizim gönderdi',
    NoteType.mixed => 'Çizim ve not gönderdi',
  };
}
