# Mimo geliştirme planı

## Uygulamanın mevcut amacı

Mimo, iki kişinin özel metin ve çizim notları paylaşmasını; alınan notları uygulamada ve ana ekran widget'ında görmesini hedefleyen Flutter uygulaması. İstemci tarafında Riverpod, Supabase Auth/Database/Storage ve yerel Hive kuyruğu kullanılıyor. Android ve iOS widget uzantıları da mevcut.

## Adım adım yol haritası

1. **Veri akışını tekilleştir — tamamlandı.** Oturum başına not provider’ı, Realtime not akışı ve aktif bağlantı akışı kuruldu. Supabase snake_case model eşlemeleri düzeltildi.
2. **Ana ekranı canlı veriye bağla — tamamlandı.** Profil, bağlantılar ve notlar gerçek veriden geliyor; boş/hata/yükleme durumları ve aşağı çekerek yenileme eklendi.
3. **Anılar ve not detayını tamamla — tamamlandı.** Tarih grupları ve gönderilen/alınan filtreleri çalışıyor. Not detayı içerik ve çizimi gösteriyor, alınan notu görüldü olarak işaretliyor.
4. **Not gönderimini uçtan uca sağlamlaştır — tamamlandı.** Aktif alıcı seçimi, çizim/metin/karışık not desteği, gönderim geri bildirimi ve istemci not kimliğiyle tekrar deneme güvenliği eklendi.
5. **Çevrimdışı ve widget senkronunu geliştir — kısmen tamamlandı.** Kuyruk yeniden deniyor ve aynı notun iki kez yazılmasını önlüyor. Realtime akışı gelen son notu yerel widget’a aktarıyor; uygulama kapalıyken uzak widget güncellemesi için sunucu bildirimi hâlâ gerekiyor.
6. **Onboarding ve bağlantı akışını tamamla — tamamlandı.** Avatar/takma ad profili, davet kodu oluşturma/doğrulama/kabul, aktif bağlantı listesi ve koparma akışı gerçek backend’e bağlandı. RLS ve atomik davet RPC’leri eklendi.
7. **Platform hazırlığı — kısmen tamamlandı.** Android widget görseli ve iOS davet deep link’i eklendi; kurulum adımları README’ye yazıldı. iOS WidgetKit kaynakları Xcode extension target’ına bağlı değil. FCM/APNs yapılandırması da olmadığı için uygulama kapalıyken uzaktaki cihaz bildirimi/widget yenilemesi bekliyor.

## Uygulama sırası ve sınırlar

Öncelik, mevcut Supabase şeması ve Riverpod düzenini koruyarak sabit örnek ekranları çalışan veri akışına taşımak. Mevcut çalışma ağacında çok sayıda düzenleme bulunduğu için değişiklikler küçük, dosya bazlı ve bu mevcut düzenlemeleri ezmeden yapılacak. Her dilimden sonra kapsamı ve doğrulama durumunu raporlayacağım.

## Bu uygulama turunda yapılan

- Ana ekran, anılar ve not detayı gerçek veriye bağlandı.
- Metin/çizim gönderimi ve aktif alıcı seçimi tamamlandı.
- Profil ve bağlantı/davet ekranlarındaki demo içerikleri kaldırıldı.
- Snake_case JSON eşlemeleri, davet RPC’leri, not/görsel RLS’i ve profil avatar kaydı tamamlandı.
- Not ve bağlantı listeleri Supabase Realtime ile yenileniyor; gelen not yerel widget’a aktarılıyor.
- Push servisinin ve uygulama kapalıyken widget senkronunun sunucu/FCM/APNs yapılandırmasına bağlı olduğu belgelendi.
- iOS projede WidgetKit dosyaları var, ancak Xcode target entegrasyonu eksik olarak raporlandı.
