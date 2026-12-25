# Plan — Mimo: derlenebilir, testlenebilir temel akış

**Milestone:** 01 — temel-akisi-canlandirma  
**Durum:** DRAFT (kullanıcı onayı bekliyor)  
**Rung:** full-spec  
**Yer:** in place (klasör git deposu değil, headless çalışım → kararı dışa reflected; geliştirme bu klasörde direkt yapılır)

---

## Amaç (tek cümle)

Mimo'nun şu anki "demo modu" halini sonlandırmak: Supabase bağlantısı, e-posta/şifre kimlik doğrulama, profil kurulumu, çizim notu oluşturma/gönderme ve notun alıcının ana ekran widget'ında görünmesi. Push notification (FCM/APNs) ve Android widget native tarafı sonraki milestone'a erteleilir.

## Feature map (kullanıcının kelimeleri, her biri en az bir check'e bağlanmalı)

1. "Kullanıcı e-posta/şifre ile kayıt olur ve giriş yapar." → T07, T08, check C07/C08
2. "Kullanıcı profilini kurar (nickname, avatar, onboarding tamamlandı)." → T08, check C08
3. "Kullanıcı el yazısı çizimi yapar ve bir not olarak gönderir." → T03–T06, T09, check C03–C06, C09
4. "Not alıcının ana ekran widget'ında görünür." → T09, check C09 (derleme kontrolü)
5. "Uygulama Supabase'e bağlanır; RLS ile veri erişimi güvenlidir." → T01, T10, check C01/C10

## Kullanılacak mevcut kod (reuse list)

- Mevcut Riverpod provider'ları (`authNotifierProvider`, `pairingRepositoryProvider`, `note_provider`) — üstüne yazılmayacak, genişletilecek.
- `lib/data/models/*.g.dart` json modelleri — `build_runner` ile yeniden üretilebilir durumda kalacak.
- `drawing_controller` undo/redo zaten gerçek — sadece `exportPNG` tamamlanacak.
- 3 Supabase migration (`001_initial_schema`, `002_notes_schema`, `003_auth_onboarding_hardening`) — taban olarak kalır; kullanıcının kendi projesine uygulanacak.
- `WidgetChannelService` MethodChannel — iOS widget zaten var; Flutter tarafından `saveWidgetData` çağrısı eklenecek.

## Karar günlüğü

- **D1:** İzolasyon yok (git reposu değil) ve headless → "in place" çalışılır, plan dosyası buraya yazılır.
- **D2:** Bu milestone'da Supabase credential'ları kod içinde bırakılmaz; `String.fromEnvironment` zorunlu kılınır, `.env.example` eklenir.
- **D3:** Testlerde Supabase'e gerçek ağ çağrısı yok (kullanıcıdan credential isteme); model/controller testleri pure Dart.
- **D4:** `to-tickets` (ticket grupları bu dosyaya) plan onaylandıktan sonra yazılır, kullanıcı onayıyla yayınlanır — şu anda DRAFT olduğu için yok.

## Adımlar (atomik, her biri 2–5 dakika)

| No | Path | İçerik / iş | Beklenen çıktı | Geçiş kontrolü (kaynağa bakmadan gözlebilir) |
|----|------|-------------|----------------|---------------------------------------------|
| T01 | `lib/core/constants/app_constants.dart` + `.env.example` | `SupabaseConfig.url`/`anonKey`'deki hardcoded default'ları kaldır; `String.fromEnvironment` ile env'den okunsun; eksikse çalışma anında net hata. `.env.example` örn. değerlerle. | Düzenlenen dosya + `.env.example` | `flutter analyze` lib/ için 0 hata; env tanımlı değilse uygulama açık bir hata mesajıyla durur |
| T02 | `lib/core/routing/app_router.dart` | İkinci `AppRoutes` bloğu kaldırılacak (duplikasyon); `HomePage`/`MainBottomNav` router dosyasından çıkarılarak ilgili feature dosyalarına taşınacak. | Tek `AppRoutes`, sayfalar kendi dosyalarında | `flutter analyze`: 0 hata; router derlenir |
| T03 | `lib/features/drawing/drawing_controller.dart` | `exportPNG` gerçekleştir: `dart:ui` PictureRecorder → `toByteData` → `package:image` ile PNG encode. | Gerçek, boş olmayan PNG bytes | `exportPNG` çıktısı boş değil ve PNG imzası ile başlıyor (89 50 4E 47) |
| T04 | `test/unit/drawing_controller_test.dart` (yeni) | `startStroke`/`addPoint`/`endStroke`/`undo`/`redo`/`clear` + `exportPNG` PNG-imza ve boy > 0 testi. | Test dosyası | `flutter test test/unit/drawing_controller_test.dart` → tüm testler geçer |
| T05 | `test/unit/profile_model_test.dart` (yeni) | `Profile.fromJson`/`toJson`/`copyWith` round-trip. | Test dosyası | `flutter test test/unit/profile_model_test.dart` → geçer |
| T06 | `test/unit/invitation_model_test.dart` (yeni) | `Invitation` model round-trip. | Test dosyası | `flutter test test/unit/invitation_model_test.dart` → geçer |
| T07 | `lib/features/authentication/auth_provider.dart` | `signUp` başarısı sonrası `createProfile` çağrısı; e-posta-onay durumu yönetimi. | Kod değişimi | `flutter analyze`: 0 hata; akış kodunda gözlemlenebilir |
| T08 | `lib/features/authentication/screens/profile_setup_screen.dart` | Nickname/avatar formu, `ProfileRepository` ile kayıt, `onboardingCompleted = true`, başarıda `/home` yönlendirmesi. | Ekran implementasyonu | `flutter analyze`: 0 hata; form simulate edilerek submit akışı onaylanır |
| T09 | `lib/features/note_delivery/note_provider.dart` (+repository) | Not gönderildiğinde `WidgetChannelService.saveWidgetData` çağrısı (widget önbelleği). | Kod değişimi | `flutter analyze`: 0 hata; channel çağrısı kodunda |
| T10 | `supabase/migrations/001–003.sql` | SQL'ları incele; kullanıcının kendi Supabase projesine sırayla uygulanabilir şekilde belgele. | MIGRATION_READY notu | SQL gözle kontrol edilebilir; `supabase` CLI varsa `--dry-run` |
| T11 | (komut) `flutter pub get` | Bağımlılıkların çözümlenmesi. | `.dart_tool` güncel | Komut çıkış kodu 0 |
| T12 | (komut) `flutter analyze` | Analiz temizliği. | 0 hata | Çıkış: "0 issues found" veya sadece info; hata == 0 |
| T13 | (komut) `flutter test` | Tüm testleri çalıştır; placeholder test sayısı sıfıra inmelidir. | Test raporu | Tüm testler geçer; placeholder test yok (şu anda 5 adet var) |
| T14 | (komut) `flutter build apk --debug` | İsteğe bağlı son doğrulama (derleme kapalı kalmasın diye). | APK dosyası | `build/app/outputs/apk/debug/app-debug.apk` var |

## Bütze satırları (>2 dakika wall time)

- `flutter pub get`: tahmini 1–3 dakika, bedava, bitiş işareti: komut çıkış kodu 0.
- `flutter analyze`: tahmini ~1 dakika, bitiş işareti: hata sayısı 0.
- `flutter test`: tahmini ~2 dakika, bitiş işareti: tüm testler geçer, hata 0.
- `flutter build apk --debug`: tahmini 5–10 dakika, bitiş işareti: APK dosyası yazılır.

## Metrik hedefleri (toleransla)

- `flutter analyze` hata sayısı: **0** (tolerans 0).
- `flutter test` başarısızlık: **0** (tolerans 0); placeholder test adedi: **0** (şu an 5).
- `exportPNG` çıkışı: PNG imzası (`89 50 4E 47`) ile başlar **ve** boy > 0 byte.
- Supabase: kullanıcı kendi projesine migration uyguladıktan sonra uygulama env ile başlar (manuel kontrol, CI'de değil).

## Yeniden çalıştırılabilirlik (rerun-safe)

- `flutter test` / `flutter analyze` durum bağımsız; ikinci çalıştırmada aynı sonuç verir (idempotent).
- Migration uygulama: kullanıcı tarafında tek seferlik; bir kez uygulanır, sonuç not edilir (tekrar uygulanmak istenirse hata verir → "apply once" kuralı).

## Geri alma + kuru deneme (rollback / dry-run)

- Bu milestone'da veri-silici işlem yok.
- Her dosya düzenlemesinden önce `.pipeline/backups/<dosya>` kopyası alınır; geri alma: `cp` ile geri yükleme.
- Migration (T10): kullanıcının kendi Supabase projesinde; kuru deneme = SQL incelemesi / `supabase` CLI `--dry-run` varsa. Geri alma: migration geri alma kullanıcı sorumluluğundadır (aşamada henüz production verisi yok).

## Geçerli durum (kanıt)

- `flutter analyze`: 0 hata, 97 uyarı/bilgi (çoğunlukla `package:flutter/material.dart` deprecation ve `library` yorumları — Flutter 3.50.3).
- `flutter test`: 38 test geçer (gerçek: auth_validation, drawing widget; placeholder: auth_test, note_test, invitation_test, pairing_test, profile_test).
- `notification_service.dart` tamamı placeholder; `drawing_controller.exportPNG` boş bytes döner.
- `app_constants.dart` içinde hardcoded Supabase URL/anon key var; `.env` yok.
- `app_router.dart` içinde `AppRoutes` iki kez tanımlanmış (temizlenecek).

## Durum özeti

- **Done:** yok (plan DRAFT)
- **Next:** plan onaylandığında T01'den başla
- **Open:** tüm tasklar (T01–T14); to-tickets plan onayı sonrası

---

İşinize bu plan uygun mu? Onaylarsan T01'den kodlama aşamasına geçebilirim.