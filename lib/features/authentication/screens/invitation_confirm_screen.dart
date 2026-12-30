/// Mimo — Invitation confirmation screen (koyu tema).
/// Davet kodu doğrulama ve bağlantı onayı.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/data/models/invitation.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/authentication/invitation_notifier.dart';
import 'package:go_router/go_router.dart';

/// Davet kod doğrulama RPC'si için maksimum bekleme süresi.
const Duration _invitationLookupTimeout = Duration(seconds: 15);

class InvitationConfirmScreen extends ConsumerStatefulWidget {
  const InvitationConfirmScreen({super.key});

  @override
  ConsumerState<InvitationConfirmScreen> createState() =>
      _InvitationConfirmScreenState();
}

class _InvitationConfirmScreenState
    extends ConsumerState<InvitationConfirmScreen> {
  Invitation? _invitation;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // initState'de context henüz mount edilmemiş; GoRouterState.of(context)
    // burada çağrılınca inherited widget hatası fırlatılır. Frame bittikten
    // sonra çalıştır ki context geçerli olsun.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInvitation());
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
      debugPrint('Davet kodu doğrulanıyor (onay ekranı): $code');
      final invitation = await ref
          .read(invitationNotifierProvider.notifier)
          .getInvitationByCode(code)
          .timeout(_invitationLookupTimeout, onTimeout: () {
        throw TimeoutException(
          'Sunucu yanıt vermedi ($code). İnternet bağlantınızı kontrol edin.',
        );
      });
      debugPrint('Davet kodu yanıtı (onay ekranı): $invitation');
      if (!mounted) return;
      setState(() => _invitation = invitation);
    } on TimeoutException catch (e) {
      debugPrint('Davet kodu zaman aşımına uğradı (onay ekranı): $e');
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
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

    await ref
        .read(invitationNotifierProvider.notifier)
        .acceptInvitation(invitationId: _invitation!.id, inviteeId: userId);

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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const InitialAvatar(name: 'Mimo', size: 64),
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
        const Icon(Icons.error_outline, color: AppColors.danger, size: 48),
        const SizedBox(height: AppDimens.spacingM),
        Text(
          'Oops!',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.spacingS),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: AppDimens.spacingL),
        SizedBox(
          width: double.infinity,
          height: AppDimens.buttonHeight,
          child: PillButton(
            text: 'Geri dön',
            variant: PillButtonVariant.surface,
            onPressed: () => context.go('/connect-friend'),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: AppDimens.shadowBlur,
            offset: const Offset(0, 4),
          ),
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
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingS),
                Text(
                  'Bu daveti kabul ederek bağlantınız etkinleştirilecek.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: AppDimens.spacingL),
                const Text(
                  'Davet sahibi',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingS),
                Row(
                  children: [
                    InitialAvatar(
                      name: invitation.inviterNickname ?? 'Arkadaşınız',
                      size: 40,
                    ),
                    const SizedBox(width: AppDimens.spacingM),
                    Expanded(
                      child: Text(
                        invitation.inviterNickname ?? 'Arkadaşınız',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingL),
                SizedBox(
                  width: double.infinity,
                  height: AppDimens.buttonHeight,
                  child: PillButton(
                    text: 'Daveti kabul et',
                    variant: PillButtonVariant.primary,
                    onPressed: onAccept,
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
