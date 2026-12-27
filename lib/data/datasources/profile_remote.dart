library profile_remote;

/// Mimo — Profile remote datasource (Supabase).
import 'dart:typed_data';

import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();

  /// Kullanıcı profilini ID ile getirir.
  Future<Profile?> getProfile(String userId) async {
    final response = await _supabase.client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return Profile.fromJson(response);
  }

  /// Profil oluşturur veya zaten varsa günceller (upsert).
  /// Aynı kullanıcı için birden fazla profil oluşmasını engeller.
  Future<Profile> createProfile({
    required String id,
    required String nickname,
    String? avatarUrl,
    String? avatarEmoji,
  }) async {
    final response = await _supabase.client
        .from('profiles')
        .upsert({
          'id': id,
          'nickname': nickname,
          'avatar_url': avatarUrl,
          'avatar_emoji': avatarEmoji,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }, onConflict: 'id')
        .select()
        .single();

    return Profile.fromJson(response);
  }

  /// Profili günceller.
  Future<Profile> updateProfile({
    required String id,
    String? nickname,
    String? avatarUrl,
    String? avatarEmoji,
    bool clearAvatarEmoji = false,
    bool? onboardingCompleted,
  }) async {
    final updates = <String, dynamic>{};
    if (nickname != null) updates['nickname'] = nickname;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    if (avatarEmoji != null) updates['avatar_emoji'] = avatarEmoji;
    if (clearAvatarEmoji) updates['avatar_emoji'] = null;
    if (onboardingCompleted != null)
      updates['onboarding_completed'] = onboardingCompleted;
    updates['updated_at'] = DateTime.now().toUtc().toIso8601String();

    final response = await _supabase.client
        .from('profiles')
        .update(updates)
        .eq('id', id)
        .select()
        .single();

    return Profile.fromJson(response);
  }

  /// Profil avatar resmini Supabase Storage'a yükler ve public URL döndürür.
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = '$userId/$fileName';
    await _supabase.client.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _supabase.client.storage.from('avatars').getPublicUrl(path);
  }
}
