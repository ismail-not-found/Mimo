/// Mimo — Invitation confirmation screen.
/// Validates an invitation code via deep link and lets the user confirm
/// the connection before creating the relationship.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/data/models/invitation.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/authentication/invitation_notifier.dart';
import 'package:mimo/data/repositories/profile_repository.dart';
import 'package:mimo/data/datasources/profile_remote.dart';
import 'package:go_router/go_router.dart';

class InvitationConfirmScreen extends ConsumerStatefulWidget {
  const InvitationConfirmScreen({super.key});

  @override
  ConsumerState<InvitationConfirmScreen> createState() => _InvitationConfirmScreenState();
}

class _InvitationConfirmScreenState extends ConsumerState<InvitationConfirmScreen> {
  Invitation? _invitation;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInvitation();
  }

  Future<void> _loadInvitation() async {
    final code = GoRouterState.of(context).pathParameters['code'] ?? '';
    if (code.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Geçersiz davet bağlantısı.';
      });
      return;
    }

    try {
      final invitation = await ref
          .read(invitationNotifierProvider.notifier)
          .getInvitationByCode(code);
      if (!mounted) return;
      setState(() => _invitation = invitation);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _accept() async {
    if (_invitation == null) return;

    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    if (userId == null) return;

    setState(() => _loading = true);

    await ref.read(invitationNotifierProvider.notifier).acceptInvitation(
      invitationId: _invitation!.id,
      inviteeId: userId,
    );

    if (!mounted) return;
    final state = ref.read(invitationNotifierProvider);
    setState(() => _loading = false);
    if (state.hasError) {
      setState(() => _error = state.error.toString());
    } else {
      context.go('/connection-success');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.spacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryPink,
                    borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                  ),
                  child: const Center(
                    child: Text(
                      'M',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.darkText),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spacingL),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (_error != null)
                  _ErrorState(message: _error!)
                else if (_invitation == null)
                  const Center(child: Text('Davet bulunamadı.'))
                else
                  _InvitationCard(invitation: _invitation!, onAccept: _accept),
                const SizedBox(height: AppDimens.spacingL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
        const SizedBox(height: AppDimens.spacingM),
        Text(
          'Oops!',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.darkText),
        ),
        const SizedBox(height: AppDimens.spacingS),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.darkText.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: AppDimens.spacingL),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => context.go('/connect-friend'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPink,
              foregroundColor: AppColors.darkText,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
              ),
            ),
            child: const Text('Geri dön', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

class _InvitationCard extends StatelessWidget {
  final Invitation invitation;
  final VoidCallback onAccept;

  const _InvitationCard({required this.invitation, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
        boxShadow: [
          BoxShadow(color: AppColors.shadowColor, blurRadius: AppDimens.shadowBlur, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimens.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('💌', style: TextStyle(fontSize: 28)),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingS),
                const Text(
                  'Davet almak istiyor musunuz?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkText),
                ),
                const SizedBox(height: AppDimens.spacingS),
                Text(
                  'Bu daveti kabul ederek ilişkiliğin etkinleştirilecek.',
                  style: TextStyle(fontSize: 14, color: AppColors.darkText.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: AppDimens.spacingL),
                const Text(
                  'Davet sahibi',
                  style: TextStyle(fontSize: 12, color: AppColors.darkText, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppDimens.spacingS),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primaryPink,
                      child: const Text('👤', style: TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: AppDimens.spacingM),
                    const Expanded(
                      child: Text(
                        'Arkadaşınız',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.darkText),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingL),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPink,
                      foregroundColor: AppColors.darkText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                      ),
                    ),
                    child: const Text('Daveti kabul et', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
