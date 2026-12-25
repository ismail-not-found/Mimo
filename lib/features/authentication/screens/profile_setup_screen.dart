import 'dart:typed_data';
/// Mimo — Profile setup screen.
/// Nickname + avatar selection after registration.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    ('🐰', 'Pink bunny'),
    ('🐱', 'White cat'),
    ('🐻', 'Little bear'),
    ('☁️', 'Cloud'),
    ('🍓', 'Strawberry'),
    ('🌸', 'Flower'),
  ];

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  String? _validateNickname(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nickname is required';
    }
    if (value.length < 2 || value.length > 30) {
      return 'Nickname must be 2-30 characters';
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
      _selectedAvatar = null; // clear emoji selection
    });
  }

  Future<void> _continue() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAvatar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an avatar')),
      );
      return;
    }

    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    if (userId == null) return;

    setState(() => _isSubmitting = true);

    String? avatarUrl;
    if (_avatarFile != null) {
      final bytes = await _avatarFile!.readAsBytes();
      avatarUrl = await ref
          .read(profileNotifierProvider(userId).notifier)
          .uploadAvatar(
            userId: userId,
            bytes: bytes,
            fileName: _avatarFile!.name,
          );
    }

    final notifier = ref.read(profileNotifierProvider(userId).notifier);
    await notifier.createProfile(
      id: userId,
      nickname: _nicknameController.text.trim(),
      avatarUrl: avatarUrl,
    );

    if (mounted) {
      final state = ref.read(profileNotifierProvider(userId));
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
        setState(() => _isSubmitting = false);
        return;
      }

      // Mark onboarding completed so splash can route to /home next time.
      await notifier.updateProfile(id: userId, onboardingCompleted: true);

      if (mounted) {
        context.go('/connect-friend');
      }
    }
    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.read(authNotifierProvider.notifier).currentUserId;
    final isLoading =
        userId != null
            ? ref.watch(profileNotifierProvider(userId).select((s) => s.isLoading))
            : false;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.spacingL),
            child: Form(
              key: _formKey,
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
                  const SizedBox(height: AppDimens.spacingL),
                  Text(
                    "Let's make it yours!",
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w800,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingS),
                  Text(
                    'Set up your profile before connecting with someone special.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.darkText.withValues(alpha: 0.7),
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),

                  // Nickname
                  TextFormField(
                    controller: _nicknameController,
                    validator: _validateNickname,
                    decoration: InputDecoration(
                      labelText: 'Nickname',
                      hintText: 'e.g. LittleBear',
                      prefixIcon: const Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),

                  // Avatar selection
                  const Text(
                    'Choose your avatar',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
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
                                color: AppColors.cardBackground,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryPink
                                      : AppColors.dividerColor,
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
                                          style: const TextStyle(
                                              fontSize: 30),
                                        ),
                                        const SizedBox(
                                            height:
                                                AppDimens.spacingXs),
                                        Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.darkText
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
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: isLoading ? null : _pickImage,
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: const Text('Upload a photo'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryPink,
                          side: BorderSide(color: AppColors.primaryPink),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusXLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_avatarFile != null)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _avatarFile = null;
                                });
                              },
                        icon: const Icon(Icons.remove_rounded),
                        label: const Text('Remove photo'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusXLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Continue
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: (isLoading || _isSubmitting) ? null : _continue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPink,
                        foregroundColor: AppColors.darkText,
                        disabledBackgroundColor: AppColors.dividerColor,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppDimens.radiusXLarge),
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
                              'Continue',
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
          ),
        ),
      ),
    );
  }
}