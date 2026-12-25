# Plan — Mimo: widget önizlemeye yazı yazma

**Milestone:** 03-widget-yazma-ve-onizleme  
**Durum:** DRAFT (kullanıcı onayı bekliyor)  
**Rung:** full-spec  
**Yer:** in place (git deposu değil, headless çalışım → work in place; decision log'da kayıtlı)

---

## Amaç (tek cümle)

ConnectFriendScreen'deki widget önizleme kartına kullanıcının yazdığı metin anlık yansısın ve "Ana ekrana ekle" butonuna basıldığında bu mesaj `WidgetChannelService.saveWidgetData()` ile native widget kanalına gönderilsin.

## Feature map (kullanıcının kelimeleri, her biri en az bir check'e bağlanmalı)

1. "Widget önizleme kartına yazdığım metin anlık görünsün." → T01, check C01
2. "Ana ekrana ekle butonuna basınca yazdığım mesaj widget kanalına gitsin." → T02, check C02
3. "Widget mesajı boş gönderilmesin." → T02, check C03

## Reuse list (varolan kod, üstüne yazılmayacak)

- `_WidgetPreviewBox` sınıfı zaten `connect_friend_screen.dart`'ta var — sadece içeriği dinamik yapılıyor.
- `WidgetChannelService.saveWidgetData()` MethodChannel zaten var ve `note_provider.dart`'da çağrılıyor — yeniden kullanılacak.
- `_addToHomeScreen()` metodu zaten mevcut — mesaj değişkeni eklenecek.
- `_codeController` kullanımı zaten mevcut — benzer pattern ile `_widgetMessageController` eklenecek.

## Karar günlüğü

- **D1:** Brainstorm sonrası tüm fork'lar Option A (widget aynı sayfada, MethodChannel devam, widget önce diğer özellikler).
- **D2:** Widget mesajı `TextEditingController` ile tutulur, `_WidgetPreviewBox`'a parametre olarak geçilir.
- **D3:** `_addToHomeScreen()`'da hardcoded 'Çizimli not' yerine controller'daki değer kullanılır.
- **D4:** İzolasyon yok, headless çalışım → "work in place".

## Adımlar (atomik, 2–5 dakika)

| No | Path | İçerik / iş | Beklenen çıktı | Geçiş kontrolü (kaynağa bakmadan) |
|----|------|-------------|----------------|-----------------------------------|
| T01 | `lib/features/authentication/screens/connect_friend_screen.dart` | `_widgetMessageController` (`TextEditingController`) ekle; `onChanged` ile `_widgetMessage` state'ini güncelle; `_WidgetPreviewBox`'a `notePreview: _widgetMessage` geçir. | Kod değişimi; yazı yazıldığında önizleme güncellenir | `flutter analyze`: 0 hata; `TextField` ve `_WidgetPreviewBox` kodunda |
| T02 | `lib/features/authentication/screens/connect_friend_screen.dart` | `_addToHomeScreen()`'da `notePreview: 'Çizimli not'` → `notePreview: _widgetMessage`; boşsa snackbar uyarısı + gönderme iptal. | Kod değişimi; boş mesajda gönderilmez | `flutter analyze`: 0 hata; boş kontrol kodunda |
| T03 | `test/unit/widget_message_test.dart` (yeni) | Widget mesajı state testi: boş başlangıç, yazınca güncellenir, boşsa gönderilmez. | Test dosyası | `flutter test test/unit/widget_message_test.dart` → geçer |
| T04 | (komut) `flutter analyze` | 0 hata kontrolü. | Çıkış: 0 error | `flutter analyze` → "0 issues found" veya sadece warning/info |
| T05 | (komut) `flutter test` | Tüm testler geçer. | 35+ test geçer | `flutter test` → "All tests passed!" |
| T06 | (komut) `flutter run -d emulator-5554` | Emülatörde widget yazma testi. | Uygulama açılır, yazı yazılabilir, "Ana ekrana ekle" çalışır | Emülatör ekranında overflow yok, widget butonu görünür |

## Büyüze satırları (>2 dakika wall time)

- `flutter analyze`: ~1 dakika, bedava, bitiş: 0 hata.
- `flutter test`: ~2 dakika, bedava, bitiş: tüm testler geçer.
- `flutter run` emulator: ~1–2 dakika, bedava, bitiş: uygulama açılır.

## Metrik hedefleri

- `flutter analyze` hata: **0** (tolerans 0).
- `flutter test` başarısızlık: **0** (tolerans 0).
- Widget mesajı boşsa: "Ana ekrana ekle" snackbar uyarısı verir, gönderilmez (kodda gözlemlenebilir).

## Yeniden çalıştırılabilirlik (rerun-safe)

- `flutter test` / `flutter analyze` idempotent; ikinci çalıştırmada aynı sonuç.
- Her dosya düzenlemesinden önce `.pipeline/backups/` kopyası alınır.

## Geri alma + kuru deneme (rollback / dry-run)

- Bu milestone'da veri-silici işlem yok.
- Her dosya düzenlemesinden önce `.pipeline/backups/<dosya>` kopyası alınır; geri alma: `cp` ile geri yükleme.
- Kuru deneme: `flutter analyze` ve `flutter test` ile kod derleme ve test doğrulaması; emulator çalıştırma seçtik kullanıcı tarafında manuel.

## Geçerli durum (kanıt)

- `flutter analyze`: 0 hata (105 warning/info — Flutter 3.50.3 deprecated).
- `flutter test`: 35 test geçer.
- `ConnectFriendScreen`: responsive düzen tamamlandı, `_WidgetPreviewBox` statik硬kodlu değerlerle var, `_addToHomeScreen()` var ama hardcoded mesaj kullanıyor.

## Durum özeti

- **Done:** yok (plan DRAFT)
- **Next:** plan onaylandığında T01'den başla
- **Open:** tüm tasklar (T01–T06)

---

İşinize bu plan uygun mu? Onaylarsan T01'den kodlama aşamasına geçebilirim.