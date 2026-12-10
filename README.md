# Ezanım (`ezanim`)

Modern Flutter altyapısıyla geliştirilmiş kapsamlı İslami yaşam, namaz vakitleri, kıble pusulası, Kur'an-ı Kerim ve ibadet takip uygulaması.

## Özellikler

- **Namaz Vakitleri & İmsakiye:** Konum tabanlı vakit hesaplama (`adhan`, `geolocator`, `geocoding`), bildirimler ve imsakiye görünümü
- **Kıble Pusulası:** Gerçek zamanlı pusula ile kıble yönü tespiti (`flutter_qiblah`)
- **Kur'an-ı Kerim & Sesli Dinleme:** Sure/ayet okuma ve sesli dinleme desteği (`just_audio`, `audio_service`)
- **Zikirmatik & Esmaül Hüsna:** Sayaç takibi, zikir kayıtları ve Esmaül Hüsna ekranları
- **Kaza & İbadet / Alışkanlık Takibi:** Kaza namazı sayacı, alışkanlık takibi ve başarımlar
- **Yakındaki Camiler:** Harita üzerinde yakındaki camileri görüntüleme (`flutter_map`, `latlong2`)
- **Dini Günler & Hava Durumu:** Hicri takvim (`hijri`), dini günler ve hava durumu entegrasyonu
- **İslami AI Asistan:** Opsiyonel Groq veya Google Gemini API anahtarıyla çalışan sohbet asistanı
- **Ana Ekran Widget'ları:** Android/iOS ana ekran widget desteği (`home_widget`)
- **Çoklu Dil & Tema:** Türkçe / İngilizce dil desteği (`easy_localization`) ve özelleştirilebilir tema
- **Bulut Senkronizasyonu:** Supabase kimlik doğrulama ve ilerleme senkronizasyonu (`supabase_flutter`, `google_sign_in`)

## Gereksinimler

- Dart SDK: `>=3.0.0 <4.0.0`
- Flutter SDK (Android, iOS, Web veya Masaüstü hedefleri için)

## Kurulum ve Çalıştırma

1. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```

2. Uygulamayı çalıştırın:
   ```bash
   flutter run
   ```

3. *(Opsiyonel)* İslami AI Asistanı etkinleştirmek için build-time API anahtarlarını geçebilirsiniz:
   ```bash
   flutter run --dart-define=GROQ_API_KEY=YOUR_GROQ_KEY
   # veya
   flutter run --dart-define=GEMINI_API_KEY=YOUR_GEMINI_KEY
   ```

## Yapılandırma Notları

- **Supabase & Google Sign-In:** İstemci yapılandırması `lib/core/constants/supabase_constants.dart` dosyasında yer alır. Kendi ortamınız için kendi Supabase URL / anon key ve Google Web Client ID değerlerinizi kullanabilirsiniz.
- **Android Release İmzalama:** `android/key.properties` ve `.jks` / `.keystore` imza dosyaları güvenlik nedeniyle sürüm kontrolüne dahil edilmemiştir. Release derlemesi almadan önce yerel ortamınızda kendi `android/key.properties` ve keystore dosyanızı oluşturmanız gerekir.
