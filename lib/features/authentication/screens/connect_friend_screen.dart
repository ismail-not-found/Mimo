import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/note_delivery/note_provider.dart';
import 'package:mimo/features/pairing/pairing_provider.dart';
import 'package:uuid/uuid.dart';

/// Davet kod doğrulama RPC'si için maksimum bekleme süresi.
const Duration _invitationLookupTimeout = Duration(seconds: 15);

class ConnectFriendScreen extends ConsumerStatefulWidget {
  const ConnectFriendScreen({super.key});

  @override
  ConsumerState<ConnectFriendScreen> createState() =>
      _ConnectFriendScreenState();
}

class _ConnectFriendScreenState extends ConsumerState<ConnectFriendScreen> {
  final _codeController = TextEditingController();
  String? _createdCode;
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);
    final connections = userId == null
        ? null
        : ref.watch(connectedPeopleProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.pagePadding),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: AppDimens.spacingL),
              child: Text(
                'Bağlantılar',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            _sectionCard(
              title: 'Davet kodun',
              description: 'Kodunu paylaş. Davet edilen kişi kodu uygulamada girerek sana bağlanabilir.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_createdCode != null) ...[
                    SelectableText(
                      _createdCode!,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingM),
                    SizedBox(
                      width: double.infinity,
                      child: PillButton(
                        text: 'Kodu kopyala',
                        variant: PillButtonVariant.surface,
                        icon: Icons.copy,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: _createdCode!),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Kod kopyalandı.')),
                            );
                          }
                        },
                      ),
                    ),
                  ] else
                    SizedBox(
                      width: double.infinity,
                      child: PillButton(
                        text: _isLoading
                            ? 'Oluşturuluyor…'
                            : 'Davet kodu oluştur',
                        icon: Icons.add_link,
                        onPressed: _isLoading ? null : _createInvitation,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            _sectionCard(
              title: 'Davet kodu gir',
              description: 'Sana gönderilen Mimo kodunu buraya yaz.',
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        hintText: 'MIMO-XXXXXXXX',
                        prefixIcon: Icon(Icons.vpn_key_outlined),
                      ),
                      onSubmitted: (_) => _acceptCode(),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingS),
                  SizedBox(
                    width: 92,
                    child: PillButton(
                      text: 'Devam',
                      variant: PillButtonVariant.primary,
                      onPressed: _isLoading ? null : _acceptCode,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Aktif bağlantılar',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  connections?.valueOrNull?.length.toString() ?? '',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingM),
            if (connections == null)
              const _EmptyState('Bağlantıları görmek için giriş yap.')
            else
              connections.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _RetryState(
                  message: 'Bağlantılar yüklenemedi.',
                  onRetry: () {
                    if (userId != null) {
                      ref.invalidate(connectedPeopleProvider(userId));
                    }
                  },
                ),
                data: (people) => people.isEmpty
                    ? const _EmptyState('Henüz aktif bir bağlantın yok.')
                    : Column(
                        children: people
                            .map(
                              (person) => Card(
                                color: AppColors.surface,
                                child: ListTile(
                                  leading: InitialAvatar(
                                    name: person.nickname,
                                    size: AppDimens.avatarMedium,
                                  ),
                                  title: Text(person.nickname),
                                  subtitle: Text(
                                    'Bağlandı: ${person.relationship.createdAt.toLocal().day}/${person.relationship.createdAt.toLocal().month}/${person.relationship.createdAt.toLocal().year}',
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Bağlantıyı kes',
                                    icon: const Icon(
                                      Icons.link_off,
                                      color: AppColors.danger,
                                    ),
                                    onPressed: () =>
                                        _disconnect(person.relationship.id),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String description,
    required Widget child,
  }) => Container(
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
        const SizedBox(height: AppDimens.spacingS),
        Text(
          description,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
        const SizedBox(height: AppDimens.spacingL),
        child,
      ],
    ),
  );

  Future<void> _createInvitation() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    setState(() => _isLoading = true);
    try {
      final code =
          'MIMO-${const Uuid().v4().replaceAll('-', '').substring(0, 8).toUpperCase()}';
      final invitation = await ref
          .read(pairingRepositoryProvider)
          .createInvitation(
            inviterId: userId,
            code: code,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          );
      if (!mounted) return;
      setState(() => _createdCode = invitation.code);
    } catch (_) {
      _showMessage('Davet kodu oluşturulamadı. Tekrar dene.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _acceptCode() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      _showMessage('Davet kodunu yaz.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      debugPrint('Davet kodu doğrulanıyor: $code');
      final invitation = await ref
          .read(pairingRepositoryProvider)
          .getInvitationByCode(code)
          .timeout(_invitationLookupTimeout, onTimeout: () {
        throw TimeoutException(
          'Sunucu yanıt vermedi ($code). İnternet bağlantınızı kontrol edin.',
        );
      });
      debugPrint('Davet kodu yanıtı: $invitation');
      if (invitation == null || invitation.isExpired) {
        _showMessage('Davet kodu bulunamadı veya süresi dolmuş. '
            'Kodu yeniden kontrol edin veya yeni bir kod oluşturun.');
        return;
      }
      if (!mounted) return;
      context.go('/invitation/${Uri.encodeComponent(code)}');
    } on TimeoutException catch (e) {
      debugPrint('Davet kodu zaman aşımına uğradı: $e');
      _showMessage(e.message ?? 'Sunucu yanıt vermedi.');
    } catch (e) {
      debugPrint('Davet kodu doğrulama hatası: $e');
      _showMessage(
        'Davet kodu doğrulanamadı. Bağlantını kontrol edip tekrar dene.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _disconnect(String relationshipId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bağlantıyı kes?'),
        content: const Text('Bu kişiyle not paylaşımı durdurulacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Bağlantıyı kes'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final success = await ref
        .read(pairingNotifierProvider.notifier)
        .disconnect(relationshipId);
    final userId = ref.read(currentUserIdProvider);
    if (success && userId != null) {
      ref.invalidate(connectedPeopleProvider(userId));
      ref.invalidate(userNotesProvider(userId));
      ref.invalidate(noteFeedProvider(userId));
    }
    _showMessage(success ? 'Bağlantı kesildi.' : 'Bağlantı kesilemedi.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppDimens.spacingL),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textSecondary),
    ),
  );
}

class _RetryState extends StatelessWidget {
  const _RetryState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(message, style: const TextStyle(color: AppColors.textSecondary)),
      TextButton(onPressed: onRetry, child: const Text('Yeniden dene')),
    ],
  );
}
