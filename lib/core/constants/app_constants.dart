/// Mimo — Uygulama sabitleri.
/// Pastel / cute scrapbook estetiği renk paleti.

import 'package:flutter/material.dart';

// MARK: - Supabase
///
/// Ortam değişkenleri `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// ile değiştirilebilir. Projenin varsayılan Supabase URL'si ve publishable key'i
/// aşağıda tanımlıdır.
class SupabaseConfig {
  /// Supabase project URL. Ortam değişkeni: `SUPABASE_URL`.
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://tshkejbbmugjkwoipcti.supabase.co',
  );

  /// Supabase anon (publishable) key. Ortam değişkeni: `SUPABASE_ANON_KEY`.
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_HnIMZGihbj3iZKwxL0ZsHA_N-LvX24z',
  );
}

// MARK: - Renk paleti (ılık kâğıt, mürekkep ve kiremit)
class AppColors {
  static const Color background = Color(0xFFF3EEE5);
  static const Color surface = Color(0xFFFBF8F1);
  static const Color surfaceRaised = Color(0xFFE8E0D2);
  static const Color heroCard = Color(0xFFFBF8F1);
  static const Color heroBorder = Color(0xFFD8CDBB);
  static const Color divider = Color(0xFFE3D8C6);
  static const Color navBorder = Color(0xFFD8CDBB);
  static const Color primary = Color(0xFFC7442F);
  static const Color primarySoft = Color(0xFFF3D9D1);
  static const Color iconTile = Color(0xFFEFE6D8);
  static const Color unreadOnPrimary = Color(0xFF2F6265);
  static const Color danger = Color(0xFFB83925);
  static const Color dangerSoft = Color(0xFFF6DCD5);
  static const Color paper = Color(0xFFEAE3D7);
  static const Color textPrimary = Color(0xFF28221D);
  static const Color textSecondary = Color(0xFF7A6F63);

  // Geriye uyumluluk alias'ları (eski kod kalmadıktan sonra kaldırılabilir)
  static const Color scaffoldBackground = background;
  static const Color cardBackground = surface;
  static const Color accentPink = primary;
  static const Color accentMint = surfaceRaised;
  static const Color accentLavender = heroBorder;
  static const Color accentYellow = danger;
  static const Color dividerColor = divider;
  static const Color shadowColor = Color(0x4D000000);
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
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String create = '/create';
  static const String memories = '/memories';
  static const String profile = '/profile';
  static const String pairing = '/pairing';
  static const String noteDetail = '/note/:id';
  static const String connectFriend = '/connect-friend';
  static const String invitation = '/invitation/:code';
  static const String connectionSuccess = '/connection-success';
  static const String welcome = '/welcome';
  static const String register = '/register';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String profileSetup = '/profile-setup';
}

// MARK: - Widget boyutları (koyu tema)
class AppDimens {
  /// Radius: hero kart / tuval / araç paneli — 24
  static const double radiusHero = 24.0;

  /// Radius: kart ve liste grubu — 20
  static const double radiusCard = 20.0;

  /// Radius: input ve "Bağlan" butonu — 16
  static const double radiusInput = 16.0;

  /// Radius: çizim görseli — 16 (14–16 aralığı)
  static const double radiusDrawing = 16.0;

  /// Radius: küçük görsel — 12
  static const double radiusSmallImage = 12.0;

  /// Radius: buton ve chip tam yuvarlak — 999
  static const double radiusFull = 999.0;

  /// Boşluk adımları: 4, 8, 12, 16, 20, 24
  static const double spacingXs = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXl = 20.0;
  static const double spacingXxl = 24.0;

  /// Sayfa yatay boşluğu — 16
  static const double pagePadding = 16.0;

  /// Ana buton yüksekliği — 44
  static const double buttonHeight = 44.0;

  /// Detay ekranı buton yüksekliği — 52
  static const double buttonHeightDetail = 52.0;

  /// Yuvarlak ikon butonu boyutu — 40
  static const double iconButtonSize = 40.0;

  /// Avatar boyutları
  static const double avatarLarge = 76.0; // Profil
  static const double avatarMedium = 56.0; // Not detayı
  static const double avatarSmall = 44.0; // Widget önizleme
  static const double avatarChip = 36.0; // Kişi çipi
  static const double avatarTiny = 32.0; // Widget ayarları

  /// Chip yüksekliği — 40
  static const double chipHeight = 40.0;

  /// Gölge
  static const double shadowBlur = 12.0;
  static const Color shadowColor = Color(0x4D000000);
}
