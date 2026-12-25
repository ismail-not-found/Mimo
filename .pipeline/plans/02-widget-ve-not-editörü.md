# Plan — Mimo: widget entegrasyonu + not editörü gerçek akış

**Milestone:** 02 — widget-ve-not-editörü  
**Durum:** DRAFT (kullanıcı onayı: ACA — tüm fork'lar A seçildi)  
**Rung:** full-spec  
**Yer:** in place  

---

## Amaç (tek cümle)

ConnectFriendScreen'e widget önizleme + "ana ekrana ekle" entegrasyonu eklemek ve NoteEditorPage'deki not gönderme akışını gerçekleştirmek (PNG export → Supabase storage → notes tablosu → widget kanalı).

## Feature map (kullanıcının kelimeleri, her biri en az bir check'e bağlanmalı)

1. "Davet ekranında widget önizleme kutusu ve ana ekrana ekle butonu görür." → T01, T02, check C01/C02
2. "Çizim yaptıktan sonra notu gönderir ve alıcının widget'ında görünür." → T03–T06, check C03–C06
3. "Widget verisi Flutter'dan native kanala geçer (MethodChannel)." → T02, T06, check C02/C06

## Kullanılacak mevcut kod (reuse list)

- `lib/core/services/widget_channel.dart` — `saveWidgetData` MethodChannel zaten var; tekrar kullanılacak.
- `lib/features/drawing/drawing_controller.dart` — `exportPNG` gerçek PNG döndürüyor (T03'de doğrulandı).
- `lib/features/drawing/drawing_canvas.dart` — çizim alanı zaten var.
- `lib/features/note_delivery/note_provider.dart` — `sendNote` zaten `WidgetChannelService.saveWidgetData` çağırıyor (T09'de eklendi).
- `lib/features/authentication/invitation_notifier.dart` — davet oluşturma/kabul etme zaten var.
- `lib/data/models/note.dart`, `note.g.dart` — note modeli var.
- `supabase/migrations/002_notes_schema.sql` — notes/not assets tablosu var (GRANT eklendi).

## Karar günlüğü

- **D1:** Brainstorm sonrası tüm fork'lar Option A (widget aynı sayfada, MethodChannel devam, not editörü önce).
- **D2:** Widget önizlemesi statik bir PNG önizlemesi olacak; native "add to home screen" butonu Flutter'dan MethodChannel ile çağrılacak (iOS widget zaten var, Android native widget sonraki milestone).
- **D3:** Not gönderme: önce çizimi PNG'ye dönüştür, Supabase Storage'a yükle, sonra `note_provider.sendNote` ile notes tablosuna yaz ve widget kanalı ile bildir.

## Adımlar (atomik, 2–5 dakika)

| No | Path | İçerik / iş | Beklenen çıktı | Geçiş kontrolü (kaynağa bakmadan) |
|----|------|-------------|----------------|-----------------------------------|
| T01 | `lib/features/authentication/screens/connect_friend_screen.dart` | `_OptionCard` (Option A: "Invite your person")'a widget önizleme kartı + "Ana ekrana ekle" butonu ekle. `_createdCode` oluşturulduğunda görünür. | Kod değişimi | `flutter analyze`: 0 hata; widget önizleme ve buton kodunda |
| T02 | `lib/features/authentication/screens/connect_friend_screen.dart` | "Ana ekrana ekle" butonuna `WidgetChannelService.saveWidgetData` (ve gelecekte native add-to-home-screen) çağrısı ekle. | Kod değişimi | `flutter analyze`: 0 hata; channel çağrısı kodunda |
| T03 | `test/unit/widget_preview_test.dart` (yeni) | Widget önizleme verisinin boş olmayan ve doğru yapıda olduğu testi. | Test dosyası | `flutter test test/unit/widget_preview_test.dart` → geçer |
| T04 | `lib/features/note_editor/note_editor_page.dart` | `_sendNote()` gerçek akış: `exportPNG` → Supabase Storage'a yükle (note_assets bucket) → `note_provider.sendNote` ile note yaz → `/connection-success` yönlendirmesi. | Kod değişimi | `flutter analyze`: 0 hata; `_sendNote` placeholder'ı kaldırılmış |
| T05 | `test/unit/note_send_flow_test.dart` (yeni) | `_sendNote` akışının mock Supabase ile çalıştığı veya en azından exportPNG+sendNote çağrılarının doğru sırayla olduğu test. | Test dosyası | `flutter test test/unit/note_send_flow_test.dart` → geçer |
| T06 | (komut) `flutter analyze` | 0 hata kontrolü. | Çıkış: 0 error | `flutter analyze` → "0 issues found" veya sadece warning/info |
| T07 | (komut) `flutter test` | Tüm testler geçer. | 31+ test geçer | `flutter test` → "All tests passed!" |
| T08 | (komut) `flutter run -d emulator-5554` | Emülatörde(widget + not editörü) manuel test. | Uygulama açılır, kayıt/giriş/not gönderme çalışır | Emülatör ekranında overflow yok, widget butonu görünür |

## Büyüze satırları (>2 dakika wall time)

- `flutter analyze`: ~1 dakika, bedava, bitiş: 0 hata.
- `flutter test`: ~2 dakika, bedava, bitiş: tüm testler geçer.
- `flutter run` emulator: ~1–2 dakika, bedava, bitiş: uygulama açılır.

## Metrik hedefleri

- `flutter analyze` hata: **0** (tolerans 0).
- `flutter test` başarısızlık: **0** (tolerans 0).
- `exportPNG` çıkışı: PNG imzası ile başlar, boy > 0.
- Widget önizlemesi: `_createdCode != null` olduğunda görünür (kodda gözlemlenebilir).

## Yeniden çalıştırılabilirlik

- `flutter test` / `flutter analyze` idempotent; ikinci çalıştırmada aynı sonuç.
- Supabase Storage upload tek seferlik test dosyası oluşturur; temizlenmez ama test verisi olarak kalır (production değil).

## Geri alma + kuru deneme

- Her dosya düzenlemesinden önce `.pipeline/backups/` kopyası alınır.
- Migration'da GRANT eklemesi yaptık; geri alma = GRANT'i geri almak (kullanıcı eliyle, production verisi yok).
- Widget native tarafı henüz eklenmediği için kuru deneme = sadece MethodChannel çağrısı (hata vermez, native tarafı yoksa sessiz).

## Geçerli durum (kanıt)

- `flutter analyze`: 0 hata (103 warning/info — Flutter 3.50.3 deprecated).
- `flutter test`: 31 test geçer.
- `ConnectFriendScreen`: responsive düzen tamamlandı (overflow giderildi).
- `NoteEditorPage._sendNote()`: hala placeholder (TODO).
- `drawing_controller.exportPNG`: gerçek PNG döndürüyor (doğrulandı).
- `WidgetChannelService.saveWidgetData`: MethodChannel var, native tarafı henüz yok (iOS widget extension mevcut).

## Durum özeti

- **Done:** T01–T02 kod yazıldı (plan onayıyla birlikte), analyze+test 0 hata
- **Next:** T01'den başla (ConnectFriendScreen widget önizleme + buton)
- **Open:** T01–T08

---

Onaylıyorsan T01'den kodlama ile başlarım.