/// Mimo — Uygulama sabitleri.
/// Pastel / cute scrapbook estetiği renk paleti.

import 'package:flutter/material.dart';

// MARK: - Supabase (kullanıcı kendi credentials'ını .env dosyasına ekleyecek)
///
/// Ortam değişkenleri `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// ya da bir `.env` dosyası üzerinden sağlanmalıdır. Varsayılan (hardcoded) değer bırakılmamıştır;
/// eksikse [SupabaseService.initialize] çalışma anında açık bir hata fırlatır.
class SupabaseConfig {
  /// Supabase project URL. Ortam değişkeni: `SUPABASE_URL`.
  static const String? url = String.fromEnvironment('SUPABASE_URL');

  /// Supabase anon (publishable) key. Ortam değişkeni: `SUPABASE_ANON_KEY`.
  static const String? anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}

// MARK: - Renk paleti (cute / pastel)
class AppColors {
  /// Primary pink — #F7DDE8
  static const Color primaryPink = Color(0xFFF7DDE8);
  /// Warm cream — #FFF8F0
  static const Color warmCream = Color(0xFFFFF8F0);
  /// Pastel lavender — #E9E1F7
  static const Color pastelLavender = Color(0xFFE9E1F7);
  /// Pastel yellow — #FFF0B9
  static const Color pastelYellow = Color(0xFFFFF0B9);
  /// Soft mint — #DCEFE3
  static const Color softMint = Color(0xFFDCEFE3);
  /// Dark text — #353039
  static const Color darkText = Color(0xFF353039);

  // Tema genişletmeleri
  static const Color scaffoldBackground = warmCream;
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color accentPink = Color(0xFFF4C2D7);
  static const Color accentMint = Color(0xFFBDE0CD);
  static const Color accentLavender = Color(0xFFD4C1F4);
  static const Color accentYellow = Color(0xFFFEDE9A);
  static const Color dividerColor = Color(0xFFEADCDD);
  static const Color shadowColor = Color(0x1A000000);
}

// MARK: - Uygulama metinleri
class AppStrings {
  static const String appName = 'Mimo';
  static const String welcome = 'Hoş geldin, Mimo\'ya';
  static const String subtitle = 'Özel notların, ekranında.';
  static const String connect = 'Bağlan';
  static const String createNote = 'Not oluştur';
  static const String memories = 'Anılar';
  static const String profile = 'Profil';
  static const String home = 'Ana sayfa';
  static const String signIn = 'Giriş yap';
  static const String signUp = 'Kayıt ol';
  static const String signOut = 'Çıkış yap';
  static const String disconnect = 'Bağlantıyı kes';
  static const String send = 'Gönder';
  static const String cancel = 'İptal';
  static const String ok = 'Tamam';
}

// MARK: - Rota yolları
class AppRoutes {
  static const String splash = '/';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String create = '/create';
  static const String memories = '/memories';
  static const String profile = '/profile';
  static const String pairing = '/pairing';
  static const String noteDetail = '/note/:id';
}

// MARK: - Widget boyutları
class AppDimens {
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
  static const double radiusFull = 999.0;

  static const double spacingXs = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXl = 24.0;
  static const double spacingXxl = 32.0;

  static const double cardElevation = 2.0;
  static const double shadowBlur = 12.0;
}
