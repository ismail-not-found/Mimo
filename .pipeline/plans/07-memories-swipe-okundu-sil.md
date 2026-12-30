# Plan — Sola/sağa kaydırma ile not okundu/silme (flutter_slidable)

**Plan ID:** 07-memories-swipe-okundu-sil  
**Milestone:** Memories ekranında notlara swipe ile okundu/silme eklenir  
**Rung:** full-spec  
**Status:** APPROVED  
**Created:** 2026-12-28  
**Isolation:** working in place (git-dir == git-common-dir)

---

## Decision log

| Fork | Seçilen | Neden |
|---|---|---|
| Swipe paketi | flutter_slidable | Hazır sağa/sola action'ları, animasyonlu, çok kullanılan |
| Ekran | memories_page.dart | "Son notlar" listesi burada |
| Sola kaydır | Notu "okundu" (yeşil / seen) işaretle | Kullanıcı istemi |
| Sağa kaydır | Notu veritabanından sil (deleteNote) | Kullanıcı istemi |
| Silme türü | Veritabanından tam silme (notes + image_url storage) | Kullanıcı "notu sil" dedi |

---

## Feature map

1. **Memories listesinde her not sağa-sola kaydırılabilir** — Slidable widget ile
2. **Sola kaydır → not yeşil olur / "okundu" işaretlenir** — `updateDeliveryStatus('seen')`
3. **Sağa kaydır → not silinir** — `deleteNote` (Supabase + storage)
4. **Liste anında güncellenir** — optimistic UI veya Realtime ile

---

## Decomposition (2–5 dklık atomik görevler)

| # | Yol | İçerik | Beklenen çıktı | Pass/fail check |
|---|---|---|---|---|
| 1 | `pubspec.yaml` | `flutter_slidable: ^3.0.0` dependency ekle | `flutter pub get` başarılı | `flutter pub get` hata yok |
| 2 | `lib/features/memories/memories_page.dart` | Not listelerini `Slidable` ile sarmala; başta `SlideAction` (yeşil, seen), sonda `SlideAction` (kırmızı, delete) | Kod derlenir | `flutter analyze memories_page.dart` → 0 error |
| 3 | `lib/data/repositories/note_repository.dart` | `deleteNote` zaten var; `updateDeliveryStatus` zaten var — değişiklik yok | Mevcut metodlar kullanılır | — |
| 4 | `flutter analyze lib/features/memories/` | Tüm değişiklikler için statik analiz | 0 error | `flutter analyze` → 0 error |
| 5 | `flutter test` | Tüm testler geçsin | 38 test geçer | `flutter test` → All tests passed |
| 6 | `flutter build apk --debug` | APK derle | `app-debug.apk` | "Built" çıkışı |
| 7 | `flutter install --debug` + başlatma | Emülatöre kur, aç | Uygulama çalışır | exit code 0 |

---

## Budget line

- Görev 6 (`flutter build apk --debug`): ~30–60 saniye, ücretsiz, `app-debug.apk` yazılır.
- Görev 7 (`flutter install --debug`): ~10 saniye.

---

## Metric targets

- `flutter analyze` → 0 error
- `flutter test` → 38/38 geçer
- `flutter build apk --debug` → exit code 0

---

## Rerun-safe / idempotency

- `flutter pub get` ikinci çalıştırmada dependency zaten yüklü, hata vermez.
- `git add` + `commit` ikinci çalıştırmada "nothing to commit".

---

## Rollback line + dry-run

- **Destructive:** `git add` + `git commit` (geçmişi değiştirmez).
- **Rollback:** `git reset --hard HEAD~1`.
- **Dry-run:** `git add --dry-run <dosyalar>`.

---

## Reuse list

- `note_repository.dart` `deleteNote` (zaten var, Supabase'den siler)
- `note_repository.dart` `updateDeliveryStatus` (zaten var, `seen` yapar)
- `memories_page.dart` mevcut liste yapısı (Slidable ile sarmalanacak)
- `flutter_slidable` kullanımı daha önce bu projedede yok, ama standart Flutter paket

---

## Blocker

- Yok.

---

## Status footer

- **Done:** İzolasyon kontrolü, plan APPROVED (kullanıcı onayı)
- **Next:** Execute: görev 1'den başla (pubspec.yaml → pub get → memories_page.dart Slidable)
- **Open:** Yok

---

*APPROVED — execute başlayabilir.*
