library profile_notifier;

/// Mimo — Profile state management (Riverpod).
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/data/models/profile.dart';
import 'package:mimo/data/repositories/profile_repository.dart';
import 'package:mimo/features/authentication/auth_provider.dart';

class ProfileNotifier extends StateNotifier<AsyncValue<Profile?>> {
  final ProfileRepository _repository;

  ProfileNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> loadProfile(String userId) async {
    state = const AsyncValue.loading();
    try {
      final profile = await _repository.getProfile(userId);
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createProfile({
    required String id,
    required String nickname,
    String? avatarUrl,
    String? avatarEmoji,
  }) async {
    state = const AsyncValue.loading();
    try {
      final profile = await _repository.createProfile(
        id: id,
        nickname: nickname,
        avatarUrl: avatarUrl,
        avatarEmoji: avatarEmoji,
      );
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfile({
    required String id,
    String? nickname,
    String? avatarUrl,
    String? avatarEmoji,
    bool clearAvatarEmoji = false,
    bool? onboardingCompleted,
  }) async {
    final current = state.value;
    if (current == null) return;

    final previous = current;
    state = AsyncValue.data(
      current.copyWith(
        nickname: nickname,
        avatarUrl: avatarUrl,
        avatarEmoji: avatarEmoji,
        clearAvatarEmoji: clearAvatarEmoji,
        onboardingCompleted: onboardingCompleted,
      ),
    );

    try {
      final profile = await _repository.updateProfile(
        id: id,
        nickname: nickname,
        avatarUrl: avatarUrl,
        avatarEmoji: avatarEmoji,
        clearAvatarEmoji: clearAvatarEmoji,
        onboardingCompleted: onboardingCompleted,
      );
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.data(previous);
      state = AsyncValue.error(e, st);
    }
  }

  /// Profil avatar resmini yükler ve profil günceller.
  Future<String?> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final current = state.value;
    if (current == null) return null;

    final previous = current;
    state = AsyncValue.loading();

    try {
      final url = await _repository.uploadAvatar(
        userId: userId,
        bytes: bytes,
        fileName: fileName,
      );
      final profile = await _repository.updateProfile(
        id: userId,
        avatarUrl: url,
      );
      state = AsyncValue.data(profile);
      return url;
    } catch (e, st) {
      state = AsyncValue.data(previous);
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final profileNotifierProvider =
    StateNotifierProvider.family<ProfileNotifier, AsyncValue<Profile?>, String>(
      (ref, userId) {
        return ProfileNotifier(ref.watch(profileRepositoryProvider));
      },
    );
