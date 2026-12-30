# Plan — Not widget'ında gönderen ismini alt sağ köşeye taşıma

**Plan ID:** 08-not-widget-isim-alt-sag  
**Milestone:** Not widget'ında gönderen ismini alt sağ köşeye taşıma, çizimi büyük ve oranlı gösterme  
**Rung:** full-spec  
**Status:** APPROVED  
**Created:** 2026-12-28  
**Isolation:** working in place (git-dir == git-common-dir)

---

## Decision log

| Fork | Seçilen | Neden |
|---|---|---|
| Hangi dosya | `note_detail_page.dart` (`_NoteContent`) + `home_page.dart` (`_LatestNoteCard`) | İkisi de not widget'ı, ikisinde de isim + çizim var |
| Yerleşim | `Stack` + `Positioned` (alt sağ köşe) | İsteğe uygun, mevcut yapıyı bozmaz |
| İsim stili | 10-11sp, beyaz %65-70 opaklık, tek satır, ellipsis, 12-14dp kenar | Kullanıcı istemi |
| Çizim boyutu | En büyük mümkün, oran korunmalı (`BoxFit.contain`) | Kullanıcı istemi |

---

## Feature map

1. **Not widget'ında gönderen ismi alt sağ köşede** — küçük, zarif etiket
2. **İsim 10-11sp, beyaz, %65-70 opaklık, tek satır, ellipsis** — istenen görünüm
3. **Sağ ve alt 12-14dp iç boşluk** — kenarlardan mesafe
4. **Çizim en büyük boyutta, oran korunmalı** — çizim alanının üzerine binme
5. **Kart boyutları ve border radius korunsun** — mevcut yapı değişmez

---

## Decomposition (2–5 dklık atomik görevler)

| # | Yol | İçerik | Beklenen çıktı | Pass/fail check |
|---|---|---|---|---|
| 1 | `lib/features/memories/note_detail_page.dart` | `_NoteContent`'taki kartı `Stack` ile sarmala; ismi `Positioned` ile alt sağ köşeye al; çizim alanına `Padding`/`Constraints` ekle | Kod derlenir, isim alt sağ köşede | `flutter analyze note_detail_page.dart` → 0 error |
| 2 | `lib/features/home/home_page.dart` | `_LatestNoteCard`'ta aynı değişiklikleri yap (isim alt sağ köşe, çizim büyük) | Kod derlenir | `flutter analyze home_page.dart` → 0 error |
| 3 | `flutter test` | Tüm testler geçsin | 38 test geçer | `flutter test` → All tests passed |
| 4 | `flutter build apk --debug` | APK derle | `app-debug.apk` | "Built" çıkışı |
| 5 | `flutter install --debug` + başlatma | Emülatöre kur, aç | Uygulama çalışır | exit code 0 |

---

## Budget line

- Görev 4 (`flutter build apk --debug`): ~30–60 saniye, ücretsiz.

---

## Metric targets

- `flutter analyze` → 0 error
- `flutter test` → 38/38
- `flutter build apk --debug` → exit code 0

---

## Rerun-safe / idempotency

- `flutter analyze` ve `flutter test` ikinci çalıştırmada aynı sonucu verir.
- `git add` + `commit` ikinci çalıştırmada "nothing to commit".

---

## Rollback line + dry-run

- **Destructive:** `git add` + `git commit` (geçmişi değiştirmez).
- **Rollback:** `git reset --hard HEAD~1`.
- **Dry-run:** `git add --dry-run <dosyalar>`.

---

## Reuse list

- `AppColors.primary`, `AppColors.textPrimary`, `AppDimens.radiusHero`, `AppDimens.spacingL` — mevcut sabitler kullanılır.
- `Stack`, `Positioned` — Flutter standart widget'ları, yeni dependency yok.

---

## Blocker

- Yok.

---

## Status footer

- **Done:** İzolasyon kontrolü, plan APPROVED
- **Next:** Execute: görev 1'den başla (note_detail_page.dart _NoteContent güncellemesi)
- **Open:** Yok

---

*APPROVED — execute başlayabilir.*
