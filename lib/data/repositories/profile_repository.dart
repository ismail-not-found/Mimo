library profile_repository;

/// Mimo — Profile repository.
import 'dart:typed_data';

import 'package:mimo/data/datasources/profile_remote.dart';
import 'package:mimo/data/models/profile.dart';

class ProfileRepository {
  final ProfileRemoteDataSource _remote;

  ProfileRepository(this._remote);

  Future<Profile?> getProfile(String userId) async {
    return await _remote.getProfile(userId);
  }

  Future<Profile> createProfile({
    required String id,
    required String nickname,
    String? avatarUrl,
    String? avatarEmoji,
  }) async {
    return await _remote.createProfile(
      id: id,
      nickname: nickname,
      avatarUrl: avatarUrl,
      avatarEmoji: avatarEmoji,
    );
  }

  Future<Profile> updateProfile({
    required String id,
    String? nickname,
    String? avatarUrl,
    String? avatarEmoji,
    bool clearAvatarEmoji = false,
    bool? onboardingCompleted,
  }) async {
    return await _remote.updateProfile(
      id: id,
      nickname: nickname,
      avatarUrl: avatarUrl,
      avatarEmoji: avatarEmoji,
      clearAvatarEmoji: clearAvatarEmoji,
      onboardingCompleted: onboardingCompleted,
    );
  }

  /// Profil avatar resmini yükler ve public URL döndürür.
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    return await _remote.uploadAvatar(
      userId: userId,
      bytes: bytes,
      fileName: fileName,
    );
  }
}
