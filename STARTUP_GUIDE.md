# 🚀 PixPal Projesini Çalıştırma Rehberi

Bu rehber, PixPal projesini yerel geliştirme ortamında çalıştırmanız için gerekli adımları içerir.

## 📋 Gereksinimler

### Sistem Gereksinimleri
- **Docker & Docker Compose** (En güncel versiyon)
- **Python 3.11+** (Backend için)
- **Flutter SDK 3.3+** (Mobile app için)
- **Git** (Proje klonlama için)

### Disk Alanı
- En az **5GB** boş disk alanı
- AI servisleri için ekstra alan gerekebilir

## 🛠️ Kurulum Adımları

### 1. Projeyi Klonlama
```bash
git clone <repository-url>
cd pixpal
```

### 2. Backend Kurulumu

#### A. Docker ile Çalıştırma (Önerilen)
```bash
# Ana dizinde
docker-compose up -d

# Servisleri kontrol et
docker-compose ps

# Logları görüntüle
docker-compose logs -f backend
```

#### B. Manuel Kurulum
```bash
cd backend

# Python sanal ortamı oluştur
python -m venv venv

# Sanal ortamı aktifleştir
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Bağımlılıkları yükle
pip install -r requirements.txt

# Uygulamayı çalıştır
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

### 3. AI Servislerini Çalıştırma

#### Docker ile (Önerilen)
```bash
# AI servisleri dizininde
cd ai
docker-compose -f docker-compose.ai.yml up -d

# Servisleri kontrol et
docker-compose -f docker-compose.ai.yml ps
```

#### Manuel Kurulum
```bash
# Her AI servisi için ayrı terminal açın

# Terminal 1 - Chatbot Service
cd ai/chatbot
pip install -r requirements.txt
python main.py

# Terminal 2 - Avatar Service  
cd ai/avatar
pip install -r requirements.txt
python main.py

# Terminal 3 - Pixel Service
cd ai/pixel
pip install -r requirements.txt
python main.py
```

### 4. Mobile App Kurulumu

```bash
cd mobile

# Flutter bağımlılıklarını yükle
flutter pub get

# Android emülatör veya fiziksel cihazda çalıştır
flutter run

# iOS için (macOS'ta)
flutter run -d ios
```

## 🌐 Servis URL'leri

Çalıştırdıktan sonra şu URL'lerde servislere erişebilirsiniz:

| Servis | URL | Açıklama |
|--------|-----|----------|
| **Backend API** | http://localhost:8000 | Ana API servisi |
| **API Docs** | http://localhost:8000/docs | Swagger dokümantasyonu |
| **Chatbot AI** | http://localhost:8001 | AI sohbet servisi |
| **Avatar AI** | http://localhost:8002 | Avatar üretim servisi |
| **Pixel AI** | http://localhost:8003 | Pixel art servisi |
| **MinIO Console** | http://localhost:9001 | Dosya depolama yönetimi |
| **Redis** | localhost:6379 | Cache ve kuyruk servisi |
| **PostgreSQL** | localhost:55432 | Veritabanı |

## 📱 Mobile App Test

### Demo Hesap
- **Email:** `demo@example.com`
- **Şifre:** `demo123`

### Test Senaryoları
1. **Kayıt/Giriş:** Demo hesap ile giriş yapın
2. **Karakter Oluşturma:** Yeni karakter oluşturun
3. **Sohbet:** Karakterinizle konuşun
4. **Oyun:** Mini oyunları test edin
5. **Mağaza:** Ürünleri görüntüleyin

## 🔧 Sorun Giderme

### Backend Çalışmıyor
```bash
# Port kontrolü
netstat -an | grep :8000

# Docker container'ları yeniden başlat
docker-compose down
docker-compose up -d

# Logları kontrol et
docker-compose logs backend
```

### AI Servisleri Bağlanamıyor
```bash
# AI servislerini kontrol et
curl http://localhost:8001/health
curl http://localhost:8002/health  
curl http://localhost:8003/health

# Docker ile yeniden başlat
cd ai
docker-compose -f docker-compose.ai.yml restart
```

### Mobile App Bağlanamıyor
```bash
# Android emülatör için IP adresi
# 10.0.2.2:8000 kullanın (localhost yerine)

# Fiziksel cihaz için
# Bilgisayarınızın IP adresini kullanın
# mobile/lib/main.dart dosyasında baseUrl'i güncelleyin
```

### Veritabanı Sorunları
```bash
# PostgreSQL container'ını yeniden başlat
docker-compose restart postgres

# Veritabanını sıfırla (dikkatli olun!)
docker-compose down -v
docker-compose up -d
```

## 📊 Sistem Durumu Kontrolü

### Tüm Servisleri Kontrol Et
```bash
# Backend health check
curl http://localhost:8000/health

# AI servisleri health check
curl http://localhost:8001/health
curl http://localhost:8002/health
curl http://localhost:8003/health

# Docker container durumları
docker-compose ps
```

### Performans İzleme
```bash
# Container kaynak kullanımı
docker stats

# Log takibi
docker-compose logs -f

# Belirli servisin logları
docker-compose logs -f backend
```

## 🚀 Production Hazırlığı

### Environment Variables
```bash
# .env dosyası oluşturun
cp env.example .env

# Güvenli değerlerle güncelleyin
nano .env
```

### Önemli Ayarlar
- `JWT_SECRET`: Güçlü bir secret key
- `DATABASE_URL`: Production veritabanı
- `CORS_ORIGINS`: İzin verilen domain'ler
- `APP_ENV`: `production` olarak ayarlayın

## 📝 Geliştirme Notları

### Hot Reload
- **Backend:** `--reload` flag ile otomatik yeniden başlatma
- **Mobile:** Flutter hot reload (r tuşu)
- **AI Servisleri:** Manuel yeniden başlatma gerekli

### Debug Modu
- Backend log seviyesi: `INFO`
- Mobile app debug modunda çalışır
- AI servisleri detaylı loglar verir

### Veritabanı Migrasyonları
```bash
# Alembic ile migration (gelecekte)
cd backend
alembic upgrade head
```

## 🆘 Yardım

### Yaygın Hatalar
1. **Port çakışması:** Farklı portlar kullanın
2. **Docker izinleri:** `sudo` ile çalıştırın
3. **Flutter SDK:** En güncel versiyonu kullanın
4. **Python versiyonu:** 3.11+ gerekli

### Destek
- GitHub Issues: Hata bildirimi
- Docker logs: Detaylı hata mesajları
- Flutter doctor: SDK durumu kontrolü

---

**🎉 Tebrikler!** PixPal projenizi başarıyla çalıştırdınız. Artık AI destekli sanal arkadaş uygulamanızı test edebilirsiniz!
