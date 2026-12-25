/// Mimo — Supabase servisi.
/// Supabase client'ını başlatır ve uygulama genelinde erişilebilir hale getirir.

import 'package:flutter/foundation.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService _instance = SupabaseService._();
  factory SupabaseService() => _instance;

  SupabaseClient get client => Supabase.instance.client;
  /// Auth işlemleri için.
  get auth => client.auth;

  /// Uygulama başlatılırken tek seferlik çağrılmalı.
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
      debug: kDebugMode,
    );
    debugPrint('✅ Supabase initialized');
  }

  /// Mevcut giriş yapmış kullanıcının ID'si.
  String? get currentUserId => auth.currentUser?.id;

  /// Mevcut giriş yapmış kullanıcının e-postası.
  String? get currentUserEmail => auth.currentUser?.email;
}
