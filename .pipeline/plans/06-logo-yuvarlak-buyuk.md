# Plan — Uygulama logosu: image.svg, en büyük boyut, yuvarlak kenarlar

**Plan ID:** 06-logo-yuvarlak-buyuk  
**Milestone:** image.svg logosu, en büyük boyut, yuvarlak kenarlar  
**Rung:** full-spec  
**Status:** APPROVED  
**Created:** 2026-12-28  
**Isolation:** working in place (git-dir == git-common-dir)

---

## Decision log

| Fork | Seçilen | Neden |
|---|---|---|
| Kaynak imaj | `İndirilenler/image.svg` | Kullanıcı doğrudan gönderdi, SVG olarak mevcut |
| Boyut | En büyük mümkün (1024×1024 kare canvas) | "olabildiğince büyük" istemi |
| Kenar şekli | Yuvarlak maske + transparent kenar | "doku bozulmaması için kenarları yumuşatarak yuvarlak gibi yap" |
| Tek versiyon | Aynı logo splash + widget + launcher | Kullanıcı "uygulamanın logosu" dedi, tek dosya |

---

## Feature map

1. **Splash ekranında büyük logo** — image.svg, en büyük boyutta, yuvarlak kenarlarla
2. **Widget'larda büyük logo** — Android 1x1, 2x1, 3x1, default widget'larda büyük ve yuvarlak
3. **Launcher ikonu büyük ve yuvarlak** — ana ekran ikonu image.svg, en büyük mipmap boyutunda

---

## Decomposition (2–5 dklık atomik görevler)

| # | Yol | İçerik | Beklenen çıktı | Pass/fail check |
|---|---|---|---|---|
| 1 | `assets/images/mimo-logo.svg` | `İndirilenler/image.svg` kopyala | SVG mevcut | `file .../mimo-logo.svg` → SVG |
| 2 | `assets/images/mimo-logo.png` | SVG'yi 1024×1024'e render et, yuvarlak maske uygula (transparent kenar) | PNG 1024×1024, yuvarlak | `identify .../mimo-logo.png` → 1024×1024 |
| 3 | `mipmap-*/ic_launcher.png` | PNG'den launcher ikonları, her densidadde yuvarlak maske + transparent kenar | 5 dosya | `identify mipmap-mdpi/ic_launcher.png` → 48×48 |
| 4 | `drawable-*/mimo_logo.png` | PNG'den widget drawable'ları, yuvarlak maske | 5 dosya | `identify drawable-mdpi/mimo_logo.png` → 96×41 |
| 5 | `lib/core/components/mimo_logo.dart` | `size` parametresi korunsun, tek asset | Kod derlenir | `flutter analyze mimo_logo.dart` → 0 error |
| 6 | `lib/features/authentication/screens/splash_screen.dart` | `MimoLogo(size: 240)` (daha büyük) | Kod derlenir | `flutter analyze splash_screen.dart` → 0 error |
| 7 | `widget_layout{,_1x1,_2x1,_3x1}.xml` | `widget_image` layout_width artır (80dp → 100dp) | XML geçerli | `flutter build apk --debug` başarılı |
| 8 | `pubspec.yaml` | `mimo-logo.png` asset olarak tanımlı (zaten mevcut) | `flutter pub get` başarılı | `flutter pub get` hata yok |
| 9 | `flutter build apk --debug` | APK derle | `app-debug.apk` | "Built" çıkışı |
| 10 | `flutter install --debug` + başlatma | Emülatöre kur, aç | Uygulama çalışır | exit code 0 |

---

## Budget line

- Görev 9 (`flutter build apk --debug`): ~30–60 saniye, ücretsiz, `app-debug.apk` yazılır.
- Görev 10 (`flutter install --debug`): ~10 saniye.

---

## Metric targets

- `flutter analyze` → 0 error
- `flutter build apk --debug` → exit code 0
- `flutter install --debug` → exit code 0

---

## Rerun-safe / idempotency

- `rsvg-convert` + `convert` çıktı dosyalarının üzerine yazar (idempotent).
- `git add` + `commit` ikinci çalıştırmada "nothing to commit".

---

## Rollback line + dry-run

- **Destructive:** `git add` + `git commit` (geçmişi değiştirmez).
- **Rollback:** `git reset --hard HEAD~1`.
- **Dry-run:** `git add --dry-run <dosyalar>`.

---

## Reuse list

- Mevcut `MimoLogo` widget'ı (sadece size değişiyor) — kod tekrarı yok.
- Mevcut `widget_layout{,_1x1,_2x1,_3x1}.xml` (sadece width artıyor) — dosya yapısı aynı.
- Mevcut `pubspec.yaml` assets bloğu (zaten `mimo-logo.png` var).

---

## Yuvarlak kenar implementasyon notu

SVG'yi 1024×1024'e render ettikten sonra, `convert` ile bir circular mask uygulanır: merkezi 512×512 daire alınır, dışarı transparent bırakılır. Bu sayede logo kenarları yumuşak olur ve doku (SVG içindeki path detayları) bozulmaz.

---

## Blocker

- Yok.

---

## Status footer

- **Done:** İzolasyon kontrolü, plan APPROVED
- **Next:** Execute: görev 1'den başla (SVG kopyala → yuvarlak PNG üret → mipmap/drawable → build → kur)
- **Open:** Yok

---

*APPROVED — execute başlayabilir.*
