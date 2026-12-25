library profile_remote;

/// Mimo — Profile remote datasource (Supabase).
import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/data/models/profile.dart';

class ProfileRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();

  /// Kullanıcı profilini ID ile getirir.
  Future<Profile?> getProfile(String userId) async {
    final response = await _supabase.client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return Profile.fromJson(response);
  }

  /// Profil oluşturur veya zaten varsa günceller (upsert).
  /// Aynı kullanıcı için birden fazla profil oluşmasını engeller.
  Future<Profile> createProfile({
    required String id,
    required String nickname,
    String? avatarUrl,
  }) async {
    final response = await _supabase.client
        .from('profiles')
        .upsert({
          'id': id,
          'nickname': nickname,
          'avatar_url': avatarUrl,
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
    bool? onboardingCompleted,
  }) async {
    final updates = <String, dynamic>{};
    if (nickname != null) updates['nickname'] = nickname;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    if (onboardingCompleted != null) updates['onboarding_completed'] = onboardingCompleted;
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
    final path = 'avatars/$userId/$fileName';
    final tempFile = File('${Directory.systemTemp.path}/$fileName');
    await tempFile.writeAsBytes(bytes);
    await _supabase.client.storage.from('avatars').upload(path, tempFile);
    await tempFile.delete();
    return _supabase.client.storage.from('avatars').getPublicUrl(path);
  }
}
