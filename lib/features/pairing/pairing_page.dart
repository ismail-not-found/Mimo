/// Mimo — Eşleştirme ekranı.
/// Davet kodu oluşturma, davet kabul etme ve bağlantı yönetimi.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/features/pairing/pairing_provider.dart';

class PairingPage extends ConsumerWidget {
  const PairingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pairingState = ref.watch(pairingNotifierProvider);
    final pendingInvitations = ref.watch(pendingInvitationsProvider);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Eşleştirme'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Başlık
            const _SectionTitle('Arkadaşınıza Davet Gönderin'),
            const SizedBox(height: AppDimens.spacingS),
            const Text(
              'Mimo’da bağlantı kurmak için bir davet kodu oluşturun ve arkadaşınızla paylaşın.',
              style: TextStyle(color: AppColors.darkText, height: 1.5),
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Davet kodu oluşturma kartı
            PaperCard(
              padding: const EdgeInsets.all(AppDimens.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        CardIcons.codeRounded,
                        size: 18,
                        color: AppColors.primaryPink,
                      ),
                      const SizedBox(width: AppDimens.spacingS),
                      Text(
                        'Davet Kodu Oluştur',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  const _InvitationCodeField(),
                  const SizedBox(height: AppDimens.spacingM),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: pairingState.isLoading
                          ? null
                          : () {
                              ref
                                  .read(pairingNotifierProvider.notifier)
                                  .createInvitation(
                                    inviterId: 'current-user-id',
                                    code: 'MIMO-${DateTime.now().millisecondsSinceEpoch % 1000000}',
                                    expiresAt: DateTime.now().add(const Duration(days: 7)),
                                  );
                            },
                      child: const Text('Davet Kodu Oluştur'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Davet kabul etme
            const _SectionTitle('Davet Kabul Edin'),
            const SizedBox(height: AppDimens.spacingS),
            const Text(
              'Arkadaşınızdan gelen davet kodunu buraya girerek bağlantıyı kabul edin.',
              style: TextStyle(color: AppColors.darkText, height: 1.5),
            ),
            const SizedBox(height: AppDimens.spacingM),
            PaperCard(
              padding: const EdgeInsets.all(AppDimens.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Davet Kodu',
                      hintText: 'MIMO-123456',
                      prefixIcon: Icon(Icons.vpn_key_rounded),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Daveti Kabul Et'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Gelen bekleyen davetler
            const _SectionTitle('Gelen Davetler'),
            const SizedBox(height: AppDimens.spacingS),
            pendingInvitations.when(
              data: (invitations) {
                if (invitations.isEmpty) {
                  return const _EmptyState(
                    icon: Icons.inbox_rounded,
                    text: 'Henüz gelen davetiniz yok.',
                  );
                }
                return Column(
                  children: invitations.map((inv) {
                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.pastelYellow.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                        ),
                        child: const Icon(
                          Icons.card_giftcard_rounded,
                          color: AppColors.darkText,
                          size: 24,
                        ),
                      ),
                      title: Text('Davet: ${inv.code}'),
                      subtitle: Text(
                        'Süresi: ${inv.expiresAt.day}/${inv.expiresAt.month}/${inv.expiresAt.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () =>
                                ref.read(pairingNotifierProvider.notifier).acceptInvitation(
                                      invitationId: inv.id,
                                      inviteeId: 'current-user-id',
                                    ),
                            child: const Text('Kabul Et'),
                          ),
                          TextButton(
                            onPressed: () =>
                                ref.read(pairingNotifierProvider.notifier).rejectInvitation(inv.id),
                            child: const Text('Reddet'),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => const _EmptyState(
                icon: Icons.error_rounded,
                text: 'Davetler yüklenemedi.',
              ),
            ),
            const SizedBox(height: AppDimens.spacingXl),

            // Bağlantıyı kes
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accentPink,
                  side: BorderSide(color: AppColors.accentPink, width: 1.5),
                ),
                child: const Text(AppStrings.disconnect),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
    );
  }
}

class _InvitationCodeField extends StatelessWidget {
  const _InvitationCodeField();

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Kodunuz',
        hintText: 'Kod oluşturulacak',
        prefixIcon: Icon(Icons.vpn_key_rounded),
        suffixIcon: Icon(Icons.copy_rounded),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.darkText.withValues(alpha: 0.3)),
          const SizedBox(height: AppDimens.spacingM),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.darkText.withValues(alpha: 0.5),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Geçici icon sınıfı (material_ui'da code_rounded olmayabilir)
class CardIcons {
  static const IconData codeRounded = IconData(
    0xe85a,
    fontFamily: 'MaterialIcons',
  );
}
