# Plan — Uygulama logosunu SVG'ye dönüştür ve büyüt

**Plan ID:** 05-logo-svg-buyut  
**Milestone:** Uygulama logosu SVG formatına geçiş ve boyutlandırma  
**Rung:** full-spec  
**Status:** APPROVED  
**Created:** 2026-12-28  
**Isolation:** working in place (git-dir == git-common-dir)

---

## Decision log

| Fork | Seçilen | Neden |
|---|---|---|
| Kaynak imaj | `İndirilenler/image.svg` (263×293) | Kullanıcı doğrudan gönderdi, SVG olarak mevcut |
| SVG üretim yöntemi | Aynı SVG'yi asset'e kopyalama | Dosya zaten SVG, trace gerek yok |
| Tek versiyon vs iki versiyon | Tek logo (hem splash hem widget/launcher) | Kullanıcı tek dosya gönderdi, "bunu uygulamanın logosu yap" dedi |

---

## Feature map

1. **Splash ekranında büyük logo** — uygulama açılışında image.svg büyük görünür
2. **Widget'larda büyük logo** — Android 1x1, 2x1, 3x1 ve default widget'larda aynı logo büyük görünür
3. **Launcher ikonu büyük logo** — ana ekran ikonu aynı logo olsun

---

## Decomposition (2–5 dklık atomik görevler)

| # | Yol | İçerik | Beklenen çıktı | Pass/fail check (kaynağa bakmadan görebilir) |
|---|---|---|---|---|
| 1 | `assets/images/mimo-logo.svg` | `İndirilenler/image.svg`'yi buraya kopyala | SVG dosyası mevcut | `file assets/images/mimo-logo.svg` → SVG |
| 2 | `assets/images/mimo-logo.png` | SVG'den büyük PNG export (örn. 1024×1024 kare) | PNG mevcut | `identify assets/images/mimo-logo.png` → kare boyut |
| 3 | `android/app/src/main/res/mipmap-*/ic_launcher.png` | PNG'den tüm densidadlerde launcher ikonu | 5 dosya | `identify android/app/src/main/res/mipmap-mdpi/ic_launcher.png` → 48×48 |
| 4 | `android/app/src/main/res/drawable-*/mimo_logo.png` | PNG'den tüm densidadlerde widget drawable | 5 dosya | `identify android/app/src/main/res/drawable-mdpi/mimo_logo.png` → 96×41 |
| 5 | `lib/core/components/mimo_logo.dart` | `size` parametresi, tek asset (`mimo-logo.png`) | Kod derlenir | `flutter analyze lib/core/components/mimo_logo.dart` → 0 error |
| 6 | `lib/features/authentication/screens/splash_screen.dart` | `MimoLogo(size: 200)` (büyük) | Kod derlenir | `flutter analyze .../splash_screen.dart` → 0 error |
| 7 | `pubspec.yaml` | `assets/images/mimo-logo.png` asset olarak tanımlı (zaten mevcut) | `flutter pub get` başarılı | `flutter pub get` çıkışında hata yok |
| 8 | `flutter build apk --debug` | Tüm değişiklikler ile APK derle | `app-debug.apk` üretilir | `flutter build apk --debug` çıkışında "Built" |
| 9 | `flutter install --debug` + başlatma | Emülatöre kur ve aç | Uygulama çalışır | `flutter install --debug` exit code 0 |

---

## Budget line

- Görev 8 (`flutter build apk --debug`): ~30–60 saniye, ücretsiz, tamamlandığında `app-debug.apk` yazılır.
- Görev 9 (`flutter install --debug`): ~10 saniye, emülatöre kurar.

---

## Metric targets

- `flutter analyze` → 0 error (info seviyesi lint kabul edilir)
- `flutter build apk --debug` → exit code 0
- `flutter install --debug` → exit code 0

---

## Rerun-safe / idempotency

- `rsvg-convert` ve `convert` komutları çıktı dosyalarının üzerine yazar (idempotent).
- `git add` + `commit` ikinci kez çalıştırıldığında "nothing to commit" döner.

---

## Rollback line + dry-run

- **Destructive step:** `git add` + `git commit` (geçmişi değiştirmez).
- **Rollback:** `git reset --hard HEAD~1`.
- **Dry-run:** `git add --dry-run <dosyalar>`.

---

## Reuse list

- Mevcut `MimoLogo` widget'ı (basitleştirilir, variant parametresi çıkarılır) — kod tekrarı önlenir.
- Mevcut `widget_layout{,_1x1,_2x1,_3x1}.xml` — sadece `layout_width` artırılır.
- Mevcut `pubspec.yaml` assets bloğu — zaten `mimo-logo.png` var.

---

## Blocker

- Yok. `image.svg` okundu, vision_analyze 503 artık engel değil.

---

## Status footer

- **Done:** İzolasyon kontrolü, plan dosyası oluşturuldu ve APPROVED
- **Next:** Execute aşaması (görev 1'den başla: SVG kopyalama → PNG üret → build → kur)
- **Open:** Yok

---

*APPROVED — execute başlayabilir.*
