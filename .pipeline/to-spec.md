# To-Spec — Supabase Bağlantı, Çevrimdışı Kuyruk ve Repository Wrapper

**Plan ID:** 04-supabase-baglanti-ve-kuyruk  
**Milestone:** Supabase bağlantı güvenilirliği, çevrimdışı kuyruk iyileştirme ve repository wrapper  
**Rung:** full-spec  
**Status:** DRAFT  
**Created:** 2026-12-25  
**Fork choices:** A1 (proaktif token yenileme), B2 (Hive ayrı kayıtlar), C1 (repository wrapper), D1 (sadece belgele)

---

## 1. Problem Tanımı

Mimo Flutter uygulamasında kullanıcı aşağıdaki bağlantı ve mimari sorunları yaşıyor:

1. **JWT süresi dolması (PGRST303):** Supabase access token'ı kısa ömürlüdür. Süresi dolduğunda API çağrıları `401 Unauthorized` döner. Mevcut kod hatayı yakalayıp oturumu temizliyor, ancak kullanıcıyı tekrar giriş yaptıramıyor ve işlemler kesiliyor.
2. **Eksik Supabase ortam değişkenleri:** `SUPABASE_URL` ve `SUPABASE_ANON_KEY` `--dart-define` ile verilmezse uygulama çalışmaz ancak hata sessizce bastırılıyordu (şu an düzeltildi).
3. **Çevrimdışı kuyruk tek-JHE dosyası:** `OfflineQueueService` tüm bekleyen notları tek bir Hive anahtarında JSON olarak saklar. Dosya bozulma riski yüksek, tek not bozulunca tüm kuyruk erişilemez olur.
4. **Boş/stub dosyalar:** `pairing_page.dart` sadece 248 byte, `note_editor_page.dart` 16KB ve karmaşık, okunabilirliği düşük.
5. **Native widget entegrasyonu eksik:** iOS WidgetKit Xcode target'ına bağlı değil, FCM/APNs yok. Uygulama kapalıyken uzaktaki cihaz widget'ı güncellenmiyor.

---

## 2. Seçilen Yaklaşımlar (Brain fork sonuçları)

| Fork | Seçilen Yaklaşım | Neden |
|---|---|---|
| **A** — Auth/Token | **A1 — Proaktif token yenileme** | Supabase `auth.currentSession` expiry'sini 5 dakika önce takip edip `refreshSession` çağırır. Kullanıcı asla "süresi doldu" görmez. |
| **B** — Kuyruk | **B2 — Hive'de not başına ayrı kayıt** | Tek JSON dosyası yerine her bekleyen not kendi Hive kaydında tutulur. Bozulma riski azalır, tek not silinebilir/güncellenir. |
| **C** — Mimari | **C1 — Repository wrapper katmanı** | Supabase direk çağrıları repository arayüzü üzerinden sıkılaştırılır. Test edilebilirlik artar, Supabase bağımlılığı izole edilir. |
| **D** — Widget/Native | **D1 — Sadece belgele** | iOS WidgetKit Xcode target'ına bağlı değil, FCM/APNs yok. Bu milestone'da sadece README/ROADMAP'te belgelenir, kod değişikliği yok. |

---

## 3. Değişiklik Kapsamı (Files Touched)

| Dosya | Değişiklik | Fork |
|---|---|---|
| `lib/core/services/supabase_service.dart` | `refreshSession` proaktif çağırması ve `isSessionValid` getter eklenir | A1 |
| `lib/features/authentication/auth_provider.dart` | `AuthNotifier` içinde `Timer` ile periyodik session kontrolü, `refreshSession` çağrısı, hata anında otomatik yeniden deneme | A1 |
| `lib/core/services/offline_queue_service.dart` | Tek JSON anahtarından not-başına Hive kaydına geçiş (`pending_note_<id>`), `add`/`getAll`/`remove`/`retryPending` güncellenir | B2 |
| `lib/data/repositories/auth_repository.dart` | Supabase çağrıları wrapper'a sıkıştırılır, hata yakalama merkezi hale getirilir | C1 |
| `lib/data/repositories/note_repository.dart` | Repository wrapper'a dönüştürülür, `sendNote` wrapped | C1 |
| `lib/features/pairing/pairing_page.dart` | Boş stub dosya silin veya gerçek içerikle doldurulur | C3 (brainstorm'dan) |
| `README.md` / `ROADMAP.md` | iOS WidgetKit target'ı yok, FCM/APNs yok — sadece belgele | D1 |

---

## 4. Başarı Kriterleri (Acceptance Criteria)

- [ ] `flutter analyze lib/` → 0 error
- [ ] `flutter build apk --debug` → başarılı
- [ ] Supabase `SUPABASE_URL`/`SUPABASE_ANON_KEY` eksikse net hata mesajı (zaten mevcut)
- [ ] Token süresi dolmadan önce otomatik refresh denemesi yapılır (A1)
- [ ] Çevrimdışı not kuyruğu not başına ayrı Hive kaydıyla saklanır (B2)
- [ ] Repository wrapper üzerinden Supabase çağrıları yapılır (C1)
- `pairing_page.dart` boş stub'dan çıkar (C3)
- `README.md`/`ROADMAP.md` widget/FCM sınırı belgelendi (D1)

---

## 5. Non-Goals (Bu milestone'da yapılmayacaklar)

- iOS WidgetKit Xcode target entegrasyonu (D1 — sadece belgele)
- FCM/APNs push bildirimi kurulumu (D1 — sadece belgele)
- Test yazımı (ayrı milestone)
- Supabase veritabanı şeması değişikliği

---

*To-Spec DRAFT — kullanıcı onayı bekliyor.*