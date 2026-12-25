/// Mimo — Supabase servisi.
/// Supabase client'ını başlatır ve uygulama genelinde erişilebilir hale getirir.
import 'package:flutter/foundation.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase ortam değişkenleri (SUPABASE_URL / SUPABASE_ANON_KEY) eksik
/// olduğunda fırlatılır.
class SupabaseConfigMissingException implements Exception {
  final String message;
  const SupabaseConfigMissingException(this.message);
  @override
  String toString() => message;
}

class SupabaseService {
  SupabaseService._();

  static final SupabaseService _instance = SupabaseService._();
  factory SupabaseService() => _instance;

  static bool _isInitialized = false;

  /// Supabase başarıyla başlatıldı mı?
  static bool get isInitialized => _isInitialized;

  SupabaseClient get client => Supabase.instance.client;
  /// Auth işlemleri için.
  get auth => client.auth;

  /// Uygulama başlatılırken tek seferlik çağrılmalı.
  /// SUPABASE_URL / SUPABASE_ANON_KEY tanımsızsa açık hata fırlatır.
  static Future<void> initialize() async {
    if (SupabaseConfig.url == null || SupabaseConfig.anonKey == null) {
      final missing = <String>[];
      if (SupabaseConfig.url == null) missing.add('SUPABASE_URL');
      if (SupabaseConfig.anonKey == null) missing.add('SUPABASE_ANON_KEY');
      throw SupabaseConfigMissingException(
        'Eksik ortam değişkeni(ler): ${missing.join(', ')}. '
        'Uygulamayı şöyle çalıştırın: '
        'flutter run --dart-define=SUPABASE_URL=https://... '
        '--dart-define=SUPABASE_ANON_KEY=sb_... '
        'veya .env dosyası ekleyin (.env.example\'e bakın).',
      );
    }
    await Supabase.initialize(
      url: SupabaseConfig.url!,
      publishableKey: SupabaseConfig.anonKey!,
      debug: kDebugMode,
    );
    debugPrint('✅ Supabase initialized');
    _isInitialized = true;
  }

  /// Mevcut giriş yapmış kullanıcının ID'si.
  String? get currentUserId => auth.currentUser?.id;

  /// Mevcut giriş yapmış kullanıcının e-postası.
  String? get currentUserEmail => auth.currentUser?.email;
}
