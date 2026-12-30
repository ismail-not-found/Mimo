import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/pairing/pairing_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider).value;
    final profile = auth?.profile;
    final userId = auth?.user?.id;
    final connections = userId == null
        ? null
        : ref.watch(connectedPeopleProvider(userId));
    final nickname = profile?.nickname ?? 'Profil';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.pagePadding),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profil',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: 'Bağlantılar',
                  onPressed: () => context.go(AppRoutes.connectFriend),
                  icon: const Icon(Icons.group_add_outlined),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingL),
            Row(
              children: [
                _ProfileAvatar(
                  nickname: nickname,
                  avatarUrl: profile?.avatarUrl,
                  avatarEmoji: profile?.avatarEmoji,
                ),
                const SizedBox(width: AppDimens.spacingL),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nickname,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        auth?.user?.email ?? '',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: profile == null
                      ? null
                      : () => _editNickname(context, ref, nickname),
                  child: const Text('Düzenle'),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingXl),
            _SectionCard(
              title: 'Ana ekran widget’ı',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Son gelen notu telefonunun ana ekranında görmek için Mimo widget’ını ekle.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  TextButton.icon(
                    onPressed: () => _showWidgetHelp(context),
                    icon: const Icon(Icons.help_outline),
                    label: const Text('Widget nasıl eklenir?'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bağlantılarım',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.connectFriend),
                  child: const Text('Yönet'),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingS),
            if (connections == null)
              const _InfoCard('Bağlantıları görmek için oturum aç.')
            else
              connections.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _InfoCard(
                  'Bağlantılar yüklenemedi.',
                  action: TextButton(
                    onPressed: () {
                      if (userId != null) {
                        ref.invalidate(connectedPeopleProvider(userId));
                      }
                    },
                    child: const Text('Yeniden dene'),
                  ),
                ),
                data: (people) => people.isEmpty
                    ? const _InfoCard('Henüz aktif bağlantın yok.')
                    : Column(
                        children: people
                            .map(
                              (person) => Card(
                                color: AppColors.surface,
                                child: ListTile(
                                  leading: InitialAvatar(
                                    name: person.nickname,
                                    size: AppDimens.avatarChip,
                                  ),
                                  title: Text(person.nickname),
                                  subtitle: Text(
                                    'Bağlanma tarihi: ${person.relationship.createdAt.toLocal().day}/${person.relationship.createdAt.toLocal().month}/${person.relationship.createdAt.toLocal().year}',
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.textSecondary,
                                  ),
                                  onTap: () => context.push(
                                    '/create?recipientId=${person.userId}',
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            const SizedBox(height: AppDimens.spacingXl),
            PillButton(
              text: 'Oturumu kapat',
              variant: PillButtonVariant.danger,
              icon: Icons.logout,
              onPressed: () async {
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) context.go(AppRoutes.welcome);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editNickname(
    BuildContext context,
    WidgetRef ref,
    String currentNickname,
  ) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _EditNicknameDialog(initialNickname: currentNickname),
    );
    if (value == null || !context.mounted) return;
    final success = await ref
        .read(authNotifierProvider.notifier)
        .updateNickname(value);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Profil güncellendi.' : 'Takma ad güncellenemedi.',
        ),
      ),
    );
  }

  void _showWidgetHelp(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mimo widget’ı'),
        content: const Text(
          'Ana ekranda boş bir alana uzun bas. Widget’lar bölümünden Mimo’yu seçip ekle. Widget listesinde Mimo görünmüyorsa uygulamayı bir kez açıp tekrar dene.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}

class _EditNicknameDialog extends StatefulWidget {
  const _EditNicknameDialog({required this.initialNickname});

  final String initialNickname;

  @override
  State<_EditNicknameDialog> createState() => _EditNicknameDialogState();
}

class _EditNicknameDialogState extends State<_EditNicknameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNickname);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Takma adı düzenle'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 30,
      decoration: const InputDecoration(labelText: 'Takma ad'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Vazgeç'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: const Text('Kaydet'),
      ),
    ],
  );
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.nickname,
    this.avatarUrl,
    this.avatarEmoji,
  });
  final String nickname;
  final String? avatarUrl;
  final String? avatarEmoji;

  @override
  Widget build(BuildContext context) {
    if (avatarUrl == null || avatarUrl!.isEmpty) {
      if (avatarEmoji != null && avatarEmoji!.isNotEmpty) {
        return CircleAvatar(
          radius: AppDimens.avatarLarge / 2,
          backgroundColor: AppColors.surfaceRaised,
          child: Text(avatarEmoji!, style: const TextStyle(fontSize: 38)),
        );
      }
      return InitialAvatar(name: nickname, size: AppDimens.avatarLarge);
    }
    return CircleAvatar(
      radius: AppDimens.avatarLarge / 2,
      backgroundColor: AppColors.surfaceRaised,
      backgroundImage: NetworkImage(avatarUrl!),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppDimens.spacingL),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.spacingM),
        child,
      ],
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.message, {this.action});
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppDimens.spacingL),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
    ),
    child: Column(
      children: [
        Text(message, style: const TextStyle(color: AppColors.textSecondary)),
        if (action != null) action!,
      ],
    ),
  );
}
