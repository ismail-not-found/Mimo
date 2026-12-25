/// Mimo — Friend connection screen.
/// Invite someone or enter an invitation code to connect.
/// Responsive, overflow-safe, cute/pastel design.
import 'package:flutter/services.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/widget_channel.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/data/models/invitation.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:mimo/features/authentication/invitation_notifier.dart';
import 'package:go_router/go_router.dart';

class ConnectFriendScreen extends ConsumerStatefulWidget {
  const ConnectFriendScreen({super.key});

  @override
  ConsumerState<ConnectFriendScreen> createState() => _ConnectFriendScreenState();
}

class _ConnectFriendScreenState extends ConsumerState<ConnectFriendScreen> {
  final _codeController = TextEditingController();
  String? _createdCode;
  bool _isCreating = false;

  /// Widget önizleme metni controller'ı.
  final _widgetMessageController = TextEditingController();
  String _widgetMessage = '';

  @override
  void dispose() {
    _widgetMessageController.dispose();
    super.dispose();
  }

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(6, (_) => chars[Random().nextInt(chars.length)]).join();
  }

  Future<void> _createInvitation() async {
    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    if (userId == null) return;

    setState(() {
      _isCreating = true;
      _createdCode = null;
    });

    final code = _generateCode();
    final expiresAt = DateTime.now().add(const Duration(days: 7));

    await ref
        .read(invitationNotifierProvider.notifier)
        .createInvitation(code: code, expiresAt: expiresAt);

    if (mounted) {
      final state = ref.read(invitationNotifierProvider);
      setState(() => _isCreating = false);
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else {
        setState(() => _createdCode = code);
      }
    }
  }

  Future<void> _connect() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    final invitation = await ref
        .read(invitationNotifierProvider.notifier)
        .getInvitationByCode(code);

    if (!mounted) return;

    if (invitation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Oops! This invitation doesn't seem to work."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (invitation.status != InvitationStatus.pending ||
        invitation.isExpired ||
        invitation.inviteeId != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This invitation is no longer valid.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    if (userId == null) return;

    await ref.read(invitationNotifierProvider.notifier).acceptInvitation(
      invitationId: invitation.id,
      inviteeId: userId,
    );

    if (mounted) {
      final state = ref.read(invitationNotifierProvider);
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else {
        context.go('/connection-success');
      }
    }
  }

  /// Ana ekrana ekle butonuna basıldığında widget verisini native kanala gönderir.
  Future<void> _addToHomeScreen() async {
    final message = _widgetMessage.trim();
    if (message.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lütfen widget için bir mesaj yazın.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    await WidgetChannelService.saveWidgetData(
      senderNickname: 'Sen',
      notePreview: message,
      imageUrl: null,
      paperColor: '#F7DDE8',
      createdAt: DateTime.now().toIso8601String(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Widget mesajı ana ekran için hazırlandı.'),
          backgroundColor: AppColors.primaryPink,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isCreating;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            isSmallScreen ? AppDimens.spacingM : AppDimens.spacingL,
          ),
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
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ),
              SizedBox(height: isSmallScreen ? AppDimens.spacingL : AppDimens.spacingL),
              Text(
                'Who should receive your little notes?',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppDimens.spacingS),
              Text(
                'Connect with someone special and start leaving notes on each other\'s home screens.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.darkText.withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isSmallScreen ? AppDimens.spacingL : AppDimens.spacingXxl),

              // --- Option A: Invite someone ---
              _OptionCard(
                title: 'Invite your person',
                description:
                    'Send them a little invitation to join your Mimo world.',
                icon: '💌',
                onPressed: isLoading ? null : _createInvitation,
                isLoading: isLoading && _createdCode == null,
                trailing: _createdCode != null
                    ? _InvitationCodeBox(code: _createdCode!)
                    : null,
              ),
              if (_createdCode != null) ...[
                // Widget mesajı girişi
                TextField(
                  controller: _widgetMessageController,
                  onChanged: (value) => setState(() => _widgetMessage = value),
                  decoration: InputDecoration(
                    labelText: 'Widget mesajı',
                    hintText: 'Ne yazmak istiyorsunuz?',
                    prefixIcon: const Icon(Icons.message_rounded, size: 20),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingL,
                      vertical: AppDimens.spacingM,
                    ),
                    isDense: true,
                  ),
                  maxLines: 1,
                ),
                SizedBox(height: isSmallScreen ? AppDimens.spacingS : AppDimens.spacingM),
                _WidgetPreviewBox(
                  senderNickname: 'Sen',
                  notePreview: _widgetMessage,
                  imageUrl: null,
                  paperColor: '#F7DDE8',
                  createdAt: DateTime.now().toIso8601String(),
                ),
                SizedBox(height: isSmallScreen ? AppDimens.spacingM : AppDimens.spacingL),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: isLoading ? null : _addToHomeScreen,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryPink,
                      side: BorderSide(color: AppColors.primaryPink, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                      ),
                    ),
                    child: const Text(
                      'Ana ekrana ekle',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? AppDimens.spacingM : AppDimens.spacingL),
              ],
              SizedBox(height: isSmallScreen ? AppDimens.spacingM : AppDimens.spacingL),

              // --- Option B: Enter invitation code ---
              _OptionCard(
                title: 'Have an invitation?',
                description:
                    'Enter the code your friend shared with you.',
                icon: '🔑',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _codeController,
                      decoration: InputDecoration(
                        labelText: 'Invitation code',
                        hintText: 'ABC123',
                        prefixIcon: const Icon(Icons.vpn_key_rounded, size: 20),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.spacingL,
                          vertical: AppDimens.spacingM,
                        ),
                        isDense: true,
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
                    SizedBox(height: isSmallScreen ? AppDimens.spacingS : AppDimens.spacingM),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _connect,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPink,
                          foregroundColor: AppColors.darkText,
                          disabledBackgroundColor: AppColors.dividerColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusXLarge,
                            ),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Connect',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppDimens.spacingL),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String title;
  final String description;
  final String icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? trailing;
  final Widget? child;

  const _OptionCard({
    required this.title,
    required this.description,
    required this.icon,
    this.onPressed,
    this.isLoading = false,
    this.trailing,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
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
                    Text(
                      icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const Spacer(),
                    if (trailing != null) trailing!,
                  ],
                ),
                SizedBox(height: AppDimens.spacingS),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                SizedBox(height: AppDimens.spacingS),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.darkText.withValues(alpha: 0.7),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (child != null)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.cardBackground.withValues(alpha: 0.3),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppDimens.radiusXLarge),
                  bottomRight: Radius.circular(AppDimens.radiusXLarge),
                ),
              ),
              child: child,
            ),
          if (child == null)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPink,
                  foregroundColor: AppColors.darkText,
                  disabledBackgroundColor: AppColors.dividerColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Create invitation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(AppDimens.spacingL),
            child: Text(
              'Invitation codes are single-use and expire after 7 days.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.darkText.withValues(alpha: 0.5),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InvitationCodeBox extends StatelessWidget {
  final String code;

  const _InvitationCodeBox({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingM,
        vertical: AppDimens.spacingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryPink.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        border: Border.all(color: AppColors.primaryPink),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            code,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: AppDimens.spacingS),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Code copied to clipboard')),
              );
            },
            child: const Icon(
              Icons.copy,
              size: 18,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget önizleme kartı — native ana ekran widget'ına neyin gönderileceğini gösterir.
class _WidgetPreviewBox extends StatelessWidget {
  final String senderNickname;
  final String notePreview;
  final String? imageUrl;
  final String paperColor;
  final String createdAt;

  const _WidgetPreviewBox({
    required this.senderNickname,
    required this.notePreview,
    this.imageUrl,
    required this.paperColor,
    required this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingL),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
        border: Border.all(color: AppColors.dividerColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.widgets_rounded,
                size: 20,
                color: AppColors.primaryPink,
              ),
              const SizedBox(width: AppDimens.spacingS),
              Expanded(
                child: const Text(
                  'Widget önizleme',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingM),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color(
                    int.parse(paperColor.replaceFirst('#', '0xFF')),
                  ),
                  borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
                ),
              ),
              const SizedBox(width: AppDimens.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      senderNickname,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingXs),
                    Text(
                      notePreview,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.darkText.withValues(alpha: 0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
