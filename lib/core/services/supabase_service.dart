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
    final url = SupabaseConfig.url.trim();
    final anonKey = SupabaseConfig.anonKey.trim();
    final parsedUrl = Uri.tryParse(url);

    final hasValidUrl =
        parsedUrl != null &&
        parsedUrl.host.isNotEmpty &&
        (parsedUrl.scheme == 'https' || parsedUrl.scheme == 'http');
    if (!hasValidUrl || anonKey.isEmpty) {
      final missing = <String>[];
      if (!hasValidUrl) {
        missing.add(
          'SUPABASE_URL (https://<project-ref>.supabase.co biçiminde)',
        );
      }
      if (anonKey.isEmpty) missing.add('SUPABASE_ANON_KEY');
      throw SupabaseConfigMissingException(
        'Eksik veya geçersiz yapılandırma: ${missing.join(', ')}. '
        'Bu değerleri uygulama başlatılırken Dart define olarak verin: '
        'flutter run --dart-define=SUPABASE_URL=https://... '
        '--dart-define=SUPABASE_ANON_KEY=sb_...',
      );
    }
    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
      debug: kDebugMode,
    );
    debugPrint('✅ Supabase initialized');
    _isInitialized = true;
  }

  /// Mevcut giriş yapmış kullanıcının ID'si.
  String? get currentUserId => auth.currentUser?.id;

  /// Mevcut giriş yapmış kullanıcının e-postası.
  String? get currentUserEmail => auth.currentUser?.email;

  /// Oturumun süresi dolmuş muydu? (5 dakika öncesinden itibaren geçerli sayılır.)
  bool get isSessionValid {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) return false;
    final expiresAt = session.expiresAt;
    if (expiresAt == null) return false;
    return DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000)
        .isAfter(DateTime.now().add(const Duration(minutes: 5)));
  }

  /// Token'ı proaktif yeniler. Başarılı olunca true döner.
  Future<bool> refreshAuthSession() async {
    try {
      await Supabase.instance.client.auth.refreshSession();
      return true;
    } catch (_) {
      return false;
    }
  }
}
