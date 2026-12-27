/// Mimo — Profile setup screen (koyu tema).
/// Nickname + avatar selection after registration.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mimo/features/authentication/profile_notifier.dart';
import 'package:go_router/go_router.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  String? _selectedAvatar;
  XFile? _avatarFile;
  bool _isSubmitting = false;

  static const _avatars = [
    ('🐰', 'Tavşan'),
    ('🐱', 'Kedi'),
    ('🐻', 'Ayıcık'),
    ('☁️', 'Bulut'),
    ('🍓', 'Çilek'),
    ('🌸', 'Çiçek'),
  ];

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  String? _validateNickname(String? value) {
    if (value == null || value.isEmpty) {
      return 'Takma ad gerekli';
    }
    if (value.length < 2 || value.length > 30) {
      return 'Takma ad 2–30 karakter arasında olmalı';
    }
    return null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() {
      _avatarFile = picked;
      _selectedAvatar = null;
    });
  }

  Future<void> _continue() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAvatar == null && _avatarFile == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Bir avatar seç.')));
      return;
    }

    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    if (userId == null) return;

    setState(() => _isSubmitting = true);

    try {
      final notifier = ref.read(profileNotifierProvider(userId).notifier);
      await notifier.createProfile(
        id: userId,
        nickname: _nicknameController.text.trim(),
        avatarEmoji: _selectedAvatar,
      );

      if (!mounted) return;
      final state = ref.read(profileNotifierProvider(userId));
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error.toString()),
            backgroundColor: AppColors.danger,
          ),
        );
        setState(() => _isSubmitting = false);
        return;
      }

      if (_avatarFile != null) {
        final avatarUrl = await notifier.uploadAvatar(
          userId: userId,
          bytes: await _avatarFile!.readAsBytes(),
          fileName: _avatarFile!.name,
        );
        if (avatarUrl == null) {
          throw StateError('Avatar fotoğrafı yüklenemedi.');
        }
      }

      await notifier.updateProfile(
        id: userId,
        clearAvatarEmoji: _avatarFile != null,
        onboardingCompleted: true,
      );
      final profileState = ref.read(profileNotifierProvider(userId));
      if (profileState.hasError) {
        throw StateError(profileState.error.toString());
      }
      await ref.read(authNotifierProvider.notifier).refreshProfile();

      final inviteCode = GoRouterState.of(context)
          .uri
          .queryParameters['invite'];
      context.go(
        inviteCode == null
            ? AppRoutes.connectFriend
            : '/invitation/$inviteCode',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Profil kaydedilemedi: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    final isLoading = userId != null
        ? ref.watch(profileNotifierProvider(userId).select((s) => s.isLoading))
        : false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.pagePadding),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const InitialAvatar(name: 'Mimo', size: 64),
                  const SizedBox(height: AppDimens.spacingL),
                  Text(
                    'Profilini oluşturalım',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingS),
                  Text(
                    'Bağlantı kurmadan önce profilini tamamla.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),

                  // Nickname
                  TextFormField(
                    controller: _nicknameController,
                    validator: _validateNickname,
                    decoration: InputDecoration(
                      labelText: 'Takma ad',
                      hintText: 'Örn. MinikAyı',
                      prefixIcon: const Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),

                  // Avatar selection
                  const Text(
                    'Avatarını seç',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingM),
                  SizedBox(
                    height: 72,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _avatars.length,
                      itemBuilder: (context, index) {
                        final (emoji, label) = _avatars[index];
                        final isSelected = _selectedAvatar == emoji;
                        return Padding(
                          padding: const EdgeInsets.only(
                            right: AppDimens.spacingS,
                          ),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedAvatar = emoji),
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceRaised,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.divider,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.shadowColor,
                                    blurRadius: AppDimens.shadowBlur,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: _avatarFile != null
                                  ? FutureBuilder<Uint8List>(
                                      future: _avatarFile!.readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const CircularProgressIndicator();
                                        }
                                        return CircleAvatar(
                                          radius: 22,
                                          backgroundImage: MemoryImage(
                                            snapshot.data!,
                                          ),
                                          child: const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 20,
                                          ),
                                        );
                                      },
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          emoji,
                                          style: const TextStyle(fontSize: 30),
                                        ),
                                        const SizedBox(
                                          height: AppDimens.spacingXs,
                                        ),
                                        Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textSecondary
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),

                  // Upload photo option
                  if (_avatarFile == null)
                    SizedBox(
                      width: double.infinity,
                      height: AppDimens.buttonHeight,
                      child: PillButton(
                        text: 'Fotoğraf yükle',
                        variant: PillButtonVariant.outline,
                        onPressed: isLoading
                            ? null
                            : () {
                                _pickImage();
                              },
                      ),
                    ),
                  if (_avatarFile != null)
                    SizedBox(
                      width: double.infinity,
                      height: AppDimens.buttonHeight,
                      child: PillButton(
                        text: 'Fotoğrafı kaldır',
                        variant: PillButtonVariant.danger,
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _avatarFile = null;
                                });
                              },
                      ),
                    ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Continue
                  SizedBox(
                    height: AppDimens.buttonHeight,
                    child: PillButton(
                      text: 'Devam et',
                      variant: PillButtonVariant.primary,
                      onPressed: (isLoading || _isSubmitting)
                          ? null
                          : () {
                              _continue();
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
