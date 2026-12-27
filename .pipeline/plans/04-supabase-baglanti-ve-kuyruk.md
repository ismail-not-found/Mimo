# Plan — Mimo Supabase Bağlantı, Çevrimdışı Kuyruk ve Repository Wrapper

**Plan ID:** 04-supabase-baglanti-ve-kuyruk  
**Milestone:** Supabase bağlantı güvenilirliği, çevrimdışı kuyruk iyileştirme ve repository wrapper  
**Rung:** full-spec  
**Status:** DRAFT  
**Created:** 2026-12-25  
**Isolated:** No (work in place)  
**Decision Log:** Fork choices A1, B2, C1, D1 from brainstorm; documented in to-spec.md

---

## 1. Scope & Feature Map (full-spec rung)

| # | Kullanıcı-Görülen Özellik | Kanıt (Check) |
|---|---|---|
| F1 | Proaktif token yenileme — kullanıcı "JWT expired" görmez | `flutter analyze` 0 error + manuel token süresi dolduğu testinde refresh gerçekleşir |
| F2 | Hive not-başına kuyruk — tek not bozulunca diğerleri etkilenmez | `flutter analyze` 0 error + Hive box'da not-başına ayrı anahtar var |
| F3 | Repository wrapper — Supabase çağrıları repolar üzerinden | `flutter analyze` 0 error + repository sınıfları kullanılıyor |
| F4 | pairing_page.dart temizliği — boş stub yok | `flutter analyze` 0 error + dosya 248 byte'dan büyük veya silinmiş |
| F5 | Widget/FCM belgelendirme — README/ROADMAP'de var | Dosya içerisinde "WidgetKit/FCM yok" cümlesi geçiyor |

---

## 2. Decompose into Atomic Tasks (2–5 minutes each)

### T01 — A1: Supabase proaktif token yenileme (supabase_service.dart)
- **Path:** `lib/core/services/supabase_service.dart`
- **Content:** `isSessionValid` getter (session expiry 5 dakika öncesine kadar true), `refreshAuthSession()` metodu (`_supabase.client.auth.refreshSession` çağrısı)
- **Expected Output:** `supabase_service.dart` içinde yeni getter ve metod; `flutter analyze` temiz
- **Pass/Fail Check:** `flutter analyze lib/core/services/supabase_service.dart` → 0 error; `isSessionValid` döndürür boolean

### T02 — A1: AuthNotifier'da periyodik token kontrolü (auth_provider.dart)
- **Path:** `lib/features/authentication/auth_provider.dart`
- **Content:** `Timer.periodic(Duration(minutes: 4), ...)` ile `refreshAuthSession` çağrısı; hata olduğunda `_handleAuthException` ile temizleme
- **Expected Output:** `AuthNotifier` içinde timer başlatılır/durdurulur; `dispose()` timer'ı iptal eder
- **Pass/Fail Check:** `flutter analyze lib/features/authentication/auth_provider.dart` → 0 error

### T03 — B2: Hive not-başına kayıt (offline_queue_service.dart)
- **Path:** `lib/core/services/offline_queue_service.dart`
- **Content:** Tek JSON anahtarından (`pending_notes`) not-başına Hive kaydına (`pending_note_<id>`) geçiş; `add`, `getAllAsMaps`, `remove`, `retryPending` güncellenir
- **Expected Output:** Her bekleyen not kendi Hive kaydında; tek JSON dizisi yok
- **Pass/Fail Check:** `flutter analyze lib/core/services/offline_queue_service.dart` → 0 error; `pendingCount` doğru döner

### T04 — C1: AuthRepository wrapper (auth_repository.dart)
- **Path:** `lib/data/repositories/auth_repository.dart`
- **Content:** Supabase çağrıları repository üzerinden sıkılaştırılır; hata yakalama merkezi hale getirilir (try/catch + AuthException mapping)
- **Expected Output:** `AuthRepository` metodları Supabase çağrılarını sarar; hata mesajı Türkçe ve net
- **Pass/Fail Check:** `flutter analyze lib/data/repositories/auth_repository.dart` → 0 error

### T05 — C1: NoteRepository wrapper (note_repository.dart)
- **Path:** `lib/data/repositories/note_repository.dart`
- **Content:** `sendNote`, `getNotesForUser`, `updateDeliveryStatus` repository üzerinden Supabase çağrılarını sarar
- **Expected Output:** `NoteRepository` metodları remote çağrılarını wrapper haline getirir
- **Pass/Fail Check:** `flutter analyze lib/data/repositories/note_repository.dart` → 0 error

### T06 — C3: pairing_page.dart boş stub temizliği
- **Path:** `lib/features/pairing/pairing_page.dart`
- **Content:** 248-byte stub dosyası silin veya gerçek içerikle doldurulur (connect_friend_screen.dart'a delegate veya kendi içeriği)
- **Expected Output:** Dosya 248 byte'dan büyük veya silinmiş; `flutter analyze` temiz
- **Pass/Fail Check:** `flutter analyze lib/features/pairing/pairing_page.dart` → 0 error

### T07 — D1: Widget/FCM sınırı belgelendirme (README.md, ROADMAP.md)
- **Path:** `README.md`, `ROADMAP.md`
- **Content:** iOS WidgetKit Xcode target'ına bağlı değil, FCM/APNs yapılandırılmadı, uygulama kapalıyken uzaktaki widget güncellenmez — açıkça yazılır
- **Expected Output:** Her iki dosyada da sınır belirtilmiş
- **Pass/Fail Check:** Dosyalar okunur; "WidgetKit" ve "FCM/APNs" kelimeleri geçer

---

## 3. Budget Line

- **Toplam estimated time:** ~1.5 saat (tüm görevler)
- **Paid compute:** Yok — tüm iş yerel
- **Completion signal:** `flutter analyze lib/` 0 error + `flutter build apk --debug` başarılı + plan dosyası onaylandı

---

## 4. Metric Targets

- `flutter analyze`: 0 error (sadece önceden var olan info/warning kabul edilir)
- `flutter build apk --debug`: 0 failure
- Her task'ın kendi pass/fail check'ı bağımsız olarak geçmeli

---

## 5. Rerun-Safe

- Tüm görevler dosya yazma/degistirme işlemidir; ikinci kez çalıştırıldığında aynı sonuç çıkar
- `git checkout` ile geri alınabilir
- Plan dosyası yeniden okunabilir

---

## 6. Rollback + Dry-Run

- **Destructive step:** Yok (kod değişikliği yapılacak ama geri alınabilir)
- **Rollback:** `git checkout <dosya>` veya `git revert <commit>`
- **Dry-run:** `flutter analyze` her değişiklikten önce çalıştırılır; hata varsa commit yapılmaz

---

## 7. Reuse List (ilk olarak)

| Yeniden Kullanılan Öge | Neden |
|---|---|
| `SupabaseService.initialize()` env kontrolü | Zaten mevcut, aynı pattern |
| `Riverpod` provider yapısı | Zaten proje standardı |
| `Hive.openBox` pattern | Zaten `offline_queue_service.dart` içinde var |
| `AsyncValue<AuthState>` pattern | Zaten `auth_provider.dart` içinde var |

---

## 8. Decision Log

| Entry | Fork/Choice | Why |
|---|---|---|
| D1 | A1 — Proaktif token yenileme | Kullanıcı deneyimi en iyi; reactive'dan daha iyidir |
| D2 | B2 — Hive not-başına kayıt | Tek JSON dosyası bozulma riski yüksek; not-başına kayıt daha güvenli |
| D3 | C1 — Repository wrapper | Repolar zaten kısmen mevcut; tamamlanması düşük maliyet, yüksek değer |
| D4 | C3 — pairing_page.dart temizliği | 248-byte stub gereksiz karmaşıklık |
| D5 | D1 — Widget/FCM sadece belgele | Xcode target yok, FCM yok; bu milestone'da kod değişikliği gerektirmez |

---

## 9. Status Footer

**DRAFT** — Kullanıcı onayı bekleniyor.  
**Next:** Kullanıcı onayı → Teardown (goldfish review) → Build  
**Open:** Tüm T01–T07 görevleri

---

## 10. Closing

What we'll build and how: Supabase token'ı proaktif yenilenir (A1), çevrimdışı not kuyruğu not-başına Hive kaydına geçer (B2), Supabase çağrıları repository wrapper üzerinden yapılır (C1), boş `pairing_page.dart` temizlenir (C3), widget/FCM sınırı sadece belgelenir (D1). Her değişiklikten önce `flutter analyze` çalıştırılır, onay alınır, commit yapılır.

---
*Plan DRAFT — Kullanıcı onayı bekleniyor.*