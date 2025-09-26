# PixPal - AI Virtual Pet Companion

PixPal, kullanıcıların kendi sanal evcil hayvanlarını oluşturup onlarla etkileşim kurabileceği bir mobil uygulamadır. Flutter ile geliştirilmiş olan bu proje, backend API'leri, AI servisleri ve mobil uygulama olmak üzere üç ana bileşenden oluşur.

## 📁 Proje Yapısı

```
pixpal/
├── ai/                    # AI servisleri (Python)
├── backend/               # FastAPI backend
├── mobile/                # Flutter mobil uygulama
├── docs/                  # Dokümantasyon
├── scripts/               # Yardımcı scriptler
└── docker-compose.yml     # Docker konfigürasyonu
```

## 🤖 AI Servisleri (`ai/`)

### Avatar Servisi (`ai/avatar/`)
**Dosya:** `main.py`, `pipeline.py`, `requirements.txt`, `Dockerfile`

**Ne yapar:**
- Karakter avatar görsellerini AI ile oluşturur
- Kullanıcının girdiği kişilik ve stil tanımlarına göre görsel üretir
- Farklı duygusal ifadeler (mutlu, üzgün, kızgın vb.) oluşturur

**Geliştirilmesi gerekenler:**
- Daha kaliteli görsel üretimi için model iyileştirmeleri
- Farklı sanat stilleri desteği (anime, gerçekçi, çizgi film vb.)
- Avatar animasyonları
- Kullanıcı özelleştirme seçenekleri (saç rengi, göz rengi vb.)

### Chatbot Servisi (`ai/chatbot/`)
**Dosya:** `main.py`, `pipeline.py`, `requirements.txt`, `Dockerfile`

**Ne yapar:**
- Karakterlerle doğal dil ile sohbet etmeyi sağlar
- Karakterin kişiliğine uygun yanıtlar üretir
- Duygusal durum takibi yapar

**Geliştirilmesi gerekenler:**
- Daha akıllı konuşma algoritmaları
- Hafıza sistemi (geçmiş konuşmaları hatırlama)
- Çoklu dil desteği
- Sesli sohbet özelliği
- Emoji ve ifade kullanımı

### Pixel Art Servisi (`ai/pixel/`)
**Dosya:** `main.py`, `pipeline.py`, `requirements.txt`, `Dockerfile`

**Ne yapar:**
- Oyun içi karakter sprite'larını oluşturur
- Pixel art tarzında görseller üretir
- Animasyon frame'leri hazırlar

**Geliştirilmesi gerekenler:**
- Daha detaylı pixel art stilleri
- Animasyon sistemi
- Farklı boyut seçenekleri
- Renk paleti özelleştirme

## 🖥️ Backend API (`backend/`)

### Ana Uygulama (`main.py`)
**Ne yapar:**
- FastAPI uygulamasının giriş noktası
- Tüm API endpoint'lerini birleştirir
- CORS ve middleware konfigürasyonları

**Geliştirilmesi gerekenler:**
- Rate limiting
- API versioning
- Health check endpoint'leri
- Metrics ve monitoring

### Veritabanı (`app/database.py`, `app/models.py`)
**Ne yapar:**
- PostgreSQL veritabanı bağlantısı
- SQLAlchemy ORM modelleri
- Veritabanı migration'ları

**Geliştirilmesi gerekenler:**
- Veritabanı optimizasyonları
- Index'ler
- Backup sistemi
- Connection pooling

### API Router'ları (`app/routers/`)

#### Auth Router (`auth.py`)
**Ne yapar:**
- Kullanıcı kayıt ve giriş
- JWT token yönetimi
- Email doğrulama sistemi
- 2FA (Two-Factor Authentication) desteği
- Şifre sıfırlama sistemi
- Backup kodları

**Geliştirilmesi gerekenler:**
- Sosyal medya girişi
- Biyometrik giriş
- Refresh token sistemi
- Token blacklist

#### Character Router (`characters.py`)
**Ne yapar:**
- Karakter oluşturma, listeleme, güncelleme
- Karakter silme
- Metin tabanlı karakter oluşturma (kişilik + dış görünüş)
- AI entegrasyonu ile karakter üretimi

**Geliştirilmesi gerekenler:**
- Karakter paylaşma sistemi
- Karakter kopyalama
- Karakter istatistikleri
- Karakter kategorileri

#### Chat Router (`chat.py`)
**Ne yapar:**
- Sohbet mesajları gönderme
- Sohbet geçmişi
- AI yanıtları

**Geliştirilmesi gerekenler:**
- Gerçek zamanlı sohbet (WebSocket)
- Mesaj şifreleme
- Sohbet odaları
- Grup sohbetleri

#### AI Jobs Router (`ai_jobs.py`)
**Ne yapar:**
- AI iş kuyruğu yönetimi
- İş durumu takibi
- Sonuç alma

**Geliştirilmesi gerekenler:**
- İş önceliklendirme
- Hata yönetimi
- Retry mekanizması
- İş geçmişi

#### Game Router (`games.py`)
**Ne yapar:**
- Mini oyunlar
- Oyun durumu senkronizasyonu
- Puan sistemi

**Geliştirilmesi gerekenler:**
- Daha fazla mini oyun
- Liderlik tablosu
- Başarımlar sistemi
- Çok oyunculu oyunlar

#### Store Router (`store.py`)
**Ne yapar:**
- Mağaza sistemi
- Satın alma işlemleri
- Öğe yönetimi

**Geliştirilmesi gerekenler:**
- Ödeme sistemi entegrasyonu
- İndirim kuponları
- Abonelik sistemi
- Öğe kategorileri

#### Storage Router (`storage.py`)
**Ne yapar:**
- Dosya yükleme/indirme
- MinIO entegrasyonu
- Presigned URL'ler

**Geliştirilmesi gerekenler:**
- Dosya sıkıştırma
- CDN entegrasyonu
- Dosya güvenliği
- Otomatik temizlik

### Servisler (`app/services/`)

#### Email Service (`email_service.py`)
**Ne yapar:**
- SMTP ile email gönderimi
- Email doğrulama token'ları
- Şifre sıfırlama email'leri
- HTML/TXT email şablonları

**Geliştirilmesi gerekenler:**
- Email template sistemi
- Email analytics
- A/B testing
- Email queue sistemi

#### Two-Factor Service (`two_factor_service.py`)
**Ne yapar:**
- TOTP (Google Authenticator) desteği
- QR kod üretimi
- Backup kodları
- 2FA doğrulama

**Geliştirilmesi gerekenler:**
- SMS 2FA desteği
- Hardware token desteği
- 2FA analytics
- Güvenlik raporları

#### AI Client (`ai/ai_client.py`)
**Ne yapar:**
- AI servisleri ile iletişim
- HTTP istekleri
- Hata yönetimi

**Geliştirilmesi gerekenler:**
- Circuit breaker pattern
- Load balancing
- Caching
- Monitoring

#### MinIO Service (`storage/minio_service.py`)
**Ne yapar:**
- MinIO object storage yönetimi
- Bucket işlemleri
- Dosya yönetimi

**Geliştirilmesi gerekenler:**
- Dosya sıkıştırma
- Metadata yönetimi
- Lifecycle policies
- Backup stratejileri

### Worker'lar (`app/workers/`)

#### Queue Worker (`queue.py`, `tasks.py`)
**Ne yapar:**
- Arka plan işleri
- AI iş kuyruğu
- E-posta gönderimi

**Geliştirilmesi gerekenler:**
- Daha fazla worker türü
- İş önceliklendirme
- Hata yönetimi
- Monitoring

### Yardımcı Araçlar (`app/utils/`)

#### Auth Utils (`auth.py`)
**Ne yapar:**
- JWT token işlemleri
- Şifre hash'leme
- Kullanıcı doğrulama
- Token validation

**Geliştirilmesi gerekenler:**
- Refresh token sistemi
- Token blacklist
- Güvenlik iyileştirmeleri
- Session management

#### Rate Limiting (`rate_limit.py`)
**Ne yapar:**
- API rate limiting
- Kullanıcı bazlı sınırlar

**Geliştirilmesi gerekenler:**
- Daha esnek limitler
- IP bazlı sınırlar
- Premium kullanıcı ayrıcalıkları

#### Moderation (`moderation.py`)
**Ne yapar:**
- İçerik moderasyonu
- Uygunsuz içerik filtreleme

**Geliştirilmesi gerekenler:**
- AI tabanlı moderasyon
- Kullanıcı şikayet sistemi
- Otomatik yasaklama

## 📱 Mobil Uygulama (`mobile/`)

### Ana Uygulama (`lib/main.dart`)
**Ne yapar:**
- Uygulamanın giriş noktası
- API client konfigürasyonu
- Ana widget yapısı

**Geliştirilmesi gerekenler:**
- Splash screen
- App lifecycle yönetimi
- Deep linking
- Push notification

### Modeller (`lib/models/`)

#### Character Model (`character.dart`)
**Ne yapar:**
- Karakter veri yapısı
- JSON serialization
- Karakter özellikleri
- Metin tabanlı kişilik ve dış görünüş

**Geliştirilmesi gerekenler:**
- Daha fazla karakter özelliği
- Karakter seviye sistemi
- Karakter istatistikleri
- Karakter koleksiyonları

#### Chat Message Model (`chat_message.dart`)
**Ne yapar:**
- Sohbet mesajı yapısı
- Mesaj türleri
- Timestamp yönetimi

**Geliştirilmesi gerekenler:**
- Medya mesajları
- Mesaj reaksiyonları
- Mesaj düzenleme
- Mesaj silme

#### Pet State Model (`pet_state.dart`)
**Ne yapar:**
- Evcil hayvan durumu
- İstatistikler (açlık, uyku, temizlik)
- Ruh hali

**Geliştirilmesi gerekenler:**
- Daha fazla istatistik
- Hastalık sistemi
- Yaşlanma mekaniği
- Evrim sistemi

#### Mood Model (`mood.dart`)
**Ne yapar:**
- Ruh hali yönetimi
- Duygusal durum takibi
- Emoji eşleştirme

**Geliştirilmesi gerekenler:**
- Daha karmaşık duygular
- Duygusal geçişler
- Duygusal hafıza
- Duygusal bağımlılıklar

#### Game State Model (`game_state.dart`)
**Ne yapar:**
- Oyun durumu
- HP/Energy sistemi
- Cooldown yönetimi

**Geliştirilmesi gerekenler:**
- Daha fazla oyun türü
- Seviye sistemi
- Başarım sistemi
- Çok oyunculu mod

#### User Model (`user.dart`)
**Ne yapar:**
- Kullanıcı bilgileri
- Profil yönetimi
- Ayarlar

**Geliştirilmesi gerekenler:**
- Profil resmi
- Kullanıcı istatistikleri
- Sosyal özellikler
- Gizlilik ayarları

### Provider'lar (`lib/providers/`)

#### Auth Provider (`auth_provider.dart`)
**Ne yapar:**
- Kimlik doğrulama durumu
- Giriş/çıkış işlemleri
- Token yönetimi
- Email doğrulama durumu
- 2FA durumu
- Şifre sıfırlama

**Geliştirilmesi gerekenler:**
- Biyometrik giriş
- Otomatik giriş
- Çoklu hesap
- Güvenlik iyileştirmeleri

#### Character Provider (`character_provider.dart`)
**Ne yapar:**
- Karakter listesi yönetimi
- Karakter oluşturma
- AI iş takibi

**Geliştirilmesi gerekenler:**
- Karakter senkronizasyonu
- Offline mod
- Karakter paylaşma
- Karakter yedekleme

#### Chat Provider (`chat_provider.dart`)
**Ne yapar:**
- Sohbet durumu
- Mesaj gönderme
- Sohbet geçmişi

**Geliştirilmesi gerekenler:**
- Gerçek zamanlı sohbet
- Mesaj şifreleme
- Sohbet arama
- Mesaj yedekleme

#### Game Provider (`game_provider.dart`)
**Ne yapar:**
- Oyun durumu yönetimi
- Oyun aksiyonları
- İstatistik takibi

**Geliştirilmesi gerekenler:**
- Çoklu oyun desteği
- Oyun kaydetme
- Oyun paylaşma
- Oyun istatistikleri

#### Pet Provider (`pet_provider.dart`)
**Ne yapar:**
- Evcil hayvan durumu
- İstatistik güncellemeleri
- Otomatik azalma

**Geliştirilmesi gerekenler:**
- Daha akıllı AI
- Pet eğitimi
- Pet sosyalleşmesi
- Pet bakım rehberi

### Ekranlar (`lib/screens/`)

#### Login Screen (`login_screen.dart`)
**Ne yapar:**
- Kullanıcı girişi
- Form validasyonu
- Hata yönetimi
- 2FA kodu girişi

**Geliştirilmesi gerekenler:**
- Biyometrik giriş
- Sosyal medya girişi
- Şifre sıfırlama
- "Beni hatırla" özelliği
- 2FA kurulum ekranı

#### Register Screen (`register_screen.dart`)
**Ne yapar:**
- Kullanıcı kaydı
- Email doğrulama
- Form validasyonu

**Geliştirilmesi gerekenler:**
- Sosyal medya kaydı
- Kullanım şartları
- Gizlilik politikası
- Email doğrulama ekranı

#### Home Screen (`home_screen.dart`)
**Ne yapar:**
- Ana sayfa
- Karakter listesi
- Navigasyon

**Geliştirilmesi gerekenler:**
- Dashboard widget'ları
- Hızlı erişim
- Bildirimler
- Kişiselleştirme

#### Character Create Screen (`character_create_screen.dart`)
**Ne yapar:**
- Karakter oluşturma
- Metin tabanlı kişilik girişi
- Metin tabanlı dış görünüş girişi
- AI iş başlatma

**Geliştirilmesi gerekenler:**
- Gelişmiş karakter editörü
- Önizleme sistemi
- Karakter şablonları
- Topluluk karakterleri

#### Chat Room Screen (`chat_room_screen.dart`)
**Ne yapar:**
- Sohbet arayüzü
- Mesaj gönderme
- Pet durumu

**Geliştirilmesi gerekenler:**
- Sesli mesajlar
- Görsel mesajlar
- Mesaj reaksiyonları
- Sohbet temaları

#### Bedroom Screen (`bedroom_screen.dart`)
**Ne yapar:**
- Uyku odası
- Pet uyutma
- Uyku animasyonları

**Geliştirilmesi gerekenler:**
- Daha fazla oda
- Oda dekorasyonu
- Pet animasyonları
- Etkileşimli öğeler

#### Kitchen Screen (`kitchen_screen.dart`)
**Ne yapar:**
- Mutfak
- Pet besleme
- Yemek seçimi

**Geliştirilmesi gerekenler:**
- Yemek tarifleri
- Yemek pişirme
- Beslenme takibi
- Yemek koleksiyonu

#### Game Screen (`game_screen.dart`)
**Ne yapar:**
- Mini oyunlar
- Oyun aksiyonları
- İstatistik takibi

**Geliştirilmesi gerekenler:**
- Daha fazla oyun
- Oyun zorluk seviyeleri
- Başarım sistemi
- Çok oyunculu mod

#### Store Screen (`store_screen.dart`)
**Ne yapar:**
- Mağaza arayüzü
- Ürün listesi
- Satın alma

**Geliştirilmesi gerekenler:**
- Ödeme sistemi
- Ürün kategorileri
- İndirimler
- Abonelik sistemi

### Widget'lar (`lib/widgets/`)

#### Character Card (`character_card.dart`)
**Ne yapar:**
- Karakter kartı
- Karakter bilgileri
- Aksiyon butonları

**Geliştirilmesi gerekenler:**
- Animasyonlar
- Daha fazla bilgi
- Etkileşimli öğeler
- Özelleştirme

#### Chat Bubble (`chat_bubble.dart`)
**Ne yapar:**
- Sohbet balonu
- Mesaj gösterimi
- Zaman damgası

**Geliştirilmesi gerekenler:**
- Animasyonlar
- Mesaj türleri
- Reaksiyonlar
- Özelleştirme

#### Game HUD (`game_hud.dart`)
**Ne yapar:**
- Oyun arayüzü
- HP/Energy göstergeleri
- Butonlar

**Geliştirilmesi gerekenler:**
- Animasyonlar
- Daha fazla bilgi
- Etkileşimli öğeler
- Özelleştirme

#### Pet Status Bar (`pet_status_bar.dart`)
**Ne yapar:**
- Pet durum çubuğu
- İstatistik göstergeleri
- Ruh hali

**Geliştirilmesi gerekenler:**
- Animasyonlar
- Daha fazla istatistik
- Etkileşimli öğeler
- Özelleştirme

#### PixPal Logo (`pixpal_logo.dart`)
**Ne yapar:**
- Logo widget'ı
- Tıklanabilir logo
- Animasyonlar

**Geliştirilmesi gerekenler:**
- Daha fazla animasyon
- Etkileşimli öğeler
- Özelleştirme
- Ses efektleri

### Tema (`lib/theme/pixpal_theme.dart`)
**Ne yapar:**
- Uygulama teması
- Renk paleti
- Stil tanımları

**Geliştirilmesi gerekenler:**
- Karanlık tema
- Özelleştirilebilir temalar
- Animasyonlar
- Erişilebilirlik

### API Client (`lib/core/api_client.dart`)
**Ne yapar:**
- Backend API iletişimi
- HTTP istekleri
- Hata yönetimi

**Geliştirilmesi gerekenler:**
- Offline mod
- Caching
- Retry mekanizması
- Monitoring

### App Config (`lib/core/app_config.dart`)
**Ne yapar:**
- Uygulama konfigürasyonu
- API URL'leri
- Ayarlar

**Geliştirilmesi gerekenler:**
- Dinamik konfigürasyon
- Environment yönetimi
- Feature flags
- A/B testing

## 🐳 Docker Konfigürasyonu

### Ana Docker Compose (`docker-compose.yml`)
**Ne yapar:**
- Tüm servisleri başlatır
- Servisler arası iletişim
- Volume yönetimi

**Geliştirilmesi gerekenler:**
- Production konfigürasyonu
- Monitoring
- Logging
- Backup

### AI Docker Compose (`ai/docker-compose.ai.yml`)
**Ne yapar:**
- AI servislerini başlatır
- AI servisleri arası iletişim

**Geliştirilmesi gerekenler:**
- Load balancing
- Scaling
- Monitoring
- Health checks

## 📚 Dokümantasyon (`docs/`)

### API Spec (`API_SPEC.md`)
**Ne yapar:**
- API endpoint dokümantasyonu
- Request/Response örnekleri
- Hata kodları

**Geliştirilmesi gerekenler:**
- Daha detaylı örnekler
- SDK dokümantasyonu
- Postman collection
- OpenAPI spec

### Database Schema (`DB_SCHEMA.md`)
**Ne yapar:**
- Veritabanı şeması
- Tablo yapıları
- İlişkiler

**Geliştirilmesi gerekenler:**
- ER diyagramları
- Index stratejileri
- Performans optimizasyonları
- Migration rehberi

### AI Pipeline (`AI_PIPELINE.md`)
**Ne yapar:**
- AI servisleri dokümantasyonu
- Pipeline akışı
- Model bilgileri

**Geliştirilmesi gerekenler:**
- Model eğitimi rehberi
- Performans metrikleri
- A/B testing
- Model versioning

### Deployment (`DEPLOYMENT.md`)
**Ne yapar:**
- Deployment rehberi
- Environment setup
- Production konfigürasyonu

**Geliştirilmesi gerekenler:**
- CI/CD pipeline
- Monitoring setup
- Backup stratejileri
- Scaling rehberi

### Mobile Flow (`MOBILE_FLOW.md`)
**Ne yapar:**
- Mobil uygulama akışı
- Kullanıcı deneyimi
- Ekran geçişleri

**Geliştirilmesi gerekenler:**
- Kullanıcı testleri
- Performans optimizasyonları
- Erişilebilirlik
- Çoklu platform desteği

### Roadmap (`ROADMAP.md`)
**Ne yapar:**
- Gelecek özellikler
- Geliştirme planı
- Öncelikler

**Geliştirilmesi gerekenler:**
- Detaylı timeline
- Kaynak planlaması
- Risk analizi
- Başarı metrikleri

## 🚀 Başlangıç Rehberi

### Gereksinimler
- Docker & Docker Compose
- Python 3.9+
- Flutter 3.0+
- PostgreSQL
- MinIO
- SMTP Server (Email gönderimi için)
- Redis (Cache ve queue için)

### Kurulum
1. Repository'yi klonlayın
2. `backend/env.example` dosyasını `.env` olarak kopyalayın ve SMTP ayarlarını yapın
3. `docker-compose up -d` ile servisleri başlatın
4. `cd mobile && flutter pub get` ile bağımlılıkları yükleyin
5. `flutter run` ile uygulamayı başlatın

### Geliştirme
- Backend: `backend/` klasöründe FastAPI ile geliştirin
- AI: `ai/` klasöründe Python servisleri geliştirin
- Mobile: `mobile/` klasöründe Flutter ile geliştirin

## 🔧 Önemli Notlar

### Eksik Özellikler
1. **Gerçek zamanlı sohbet** - WebSocket entegrasyonu
2. **Ödeme sistemi** - Store için gerekli
3. **Push notification** - Mobil uygulama için
4. **Offline mod** - Mobil uygulama için
5. **Monitoring** - Production için gerekli
6. **Backup sistemi** - Veri güvenliği için
7. **Load balancing** - Ölçeklenebilirlik için
8. **Sosyal medya girişi** - OAuth entegrasyonu

### Güvenlik
- JWT token güvenliği
- API rate limiting
- Input validation
- SQL injection koruması
- XSS koruması
- Email doğrulama sistemi
- 2FA (Two-Factor Authentication)
- Şifre sıfırlama sistemi
- Backup kodları
- Güvenli token üretimi

### Performans
- Database indexing
- Caching stratejileri
- Image optimization
- API response optimization
- Mobile app performance

### Ölçeklenebilirlik
- Microservices architecture
- Load balancing
- Database sharding
- CDN integration
- Auto-scaling

## ✅ Tamamlanan Özellikler

### Authentication & Security
- ✅ Email doğrulama sistemi
- ✅ 2FA (Two-Factor Authentication) 
- ✅ Şifre sıfırlama sistemi
- ✅ Backup kodları
- ✅ Güvenli token üretimi
- ✅ JWT token yönetimi

### Character System
- ✅ Metin tabanlı karakter oluşturma
- ✅ Kişilik ve dış görünüş tanımlama
- ✅ AI entegrasyonu ile karakter üretimi
- ✅ Avatar ve pixel art oluşturma

### Backend Services
- ✅ Email servisi (SMTP)
- ✅ 2FA servisi (TOTP)
- ✅ AI servisleri entegrasyonu
- ✅ Veritabanı modelleri
- ✅ API endpoint'leri

### Mobile App
- ✅ Auth provider güncellemeleri
- ✅ API client güncellemeleri
- ✅ Karakter oluşturma ekranı
- ✅ 2FA ve email doğrulama desteği

Bu README dosyası, projenin tüm bileşenlerini ve geliştirilmesi gereken alanları kapsamlı bir şekilde açıklamaktadır. Her dosya ve klasör için ne yapıldığı ve neyin geliştirilmesi gerektiği belirtilmiştir.
