# Mimo

Mimo, iki kişinin birbirine özel metin ve çizim notları göndermesi için bir Flutter uygulamasıdır. Not akışı Supabase Realtime ile güncellenir; alınan son not, uygulama açıkken yerel Android/iOS ana ekran widget’ına aktarılır. Çevrimdışı oluşturulan notlar Hive kuyruğunda tutulur ve bağlantı geri geldiğinde yeniden gönderilir.

## Teknoloji

- Flutter ve Riverpod
- Supabase Auth, Postgres, Realtime ve Storage
- Hive tabanlı çevrimdışı gönderim kuyruğu
- Android App Widget; iOS WidgetKit kaynak dosyaları

## Kurulum

1. Flutter bağımlılıklarını yükle:

   ```sh
   flutter pub get
   ```

2. `supabase/migrations` içindeki SQL dosyalarını numara sırasıyla Supabase projesine uygula (`001`–`011`). Bu dosyalar profil/ilişki/not şemasını, RLS kurallarını, Storage bucket’larını, güvenli davet RPC’lerini, Realtime yayınını, kişisel not desteğini, çizim görselleri için Storage erişimini, not arka planı seçimini, not silmeyi ve not Realtime yayınını kurar.

3. Uygulamayı Supabase proje bilgileriyle başlat:

   ```sh
   flutter run \
     --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=<publishable-key>
   ```

   Proje URL’si ve publishable key `lib/core/constants/app_constants.dart` içinde varsayılan olarak da tanımlı. Başka bir proje kullanıyorsan Dart define değerleri varsayılanları geçersiz kılar. Secret/service-role key’i uygulamaya ekleme.

4. Supabase Auth’ta e-posta/şifre girişini aç. Uygulamada kayıt, profil oluşturma ve davet akışı bundan sonra çalışır.

## Uygulama akışı

- Profil ekranında takma ad ve avatar seçilir.
- Bağlantılar ekranında süreli davet kodu oluşturulur veya karşı tarafın kodu girilir.
- Aktif bağlantı seçilerek metin, çizim veya karışık not gönderilir.
- Ana ekran ve anılar, aktif bağlantılardan gelen/giden notları gösterir. Alınan not detayını açmak `seen` durumunu günceller.
- Not görseli özel Storage bucket’ında tutulur; uygulama notu okuyabildiğinde süreli imzalı URL alır.
- Gelen son not, uygulamadaki Realtime akışı çalışırken yerel ana ekran widget’ına yazılır.

## Platform notları

Push bildirimi servisi şu anda yer tutucudur. Uygulama kapalıyken yeni not bildirimi ve uzaktaki cihaz widget’ının anında güncellenmesi için FCM/APNs kimlik bilgileri ile sunucu tarafı bildirim/işleme entegrasyonu gerekir. Android widget hedefi entegredir ve uygulama açıkken gelen Realtime verisiyle güncellenir. iOS WidgetKit Swift kaynakları hazırdır, ancak mevcut `Runner.xcodeproj` içinde widget extension target’ı henüz tanımlı değildir.

## Geliştirme planı

Uygulama adımlarının durumu ve devam eden işler [ROADMAP.md](ROADMAP.md) içinde tutulur.
