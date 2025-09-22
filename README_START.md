# 🚀 PixPal - Mobil Başlatma Kılavuzu

## 📁 Start Dosyaları

### 1. `start_mobile.bat` - Mobil Başlatma ⭐
**En kapsamlı mobil deneyim:**
- ✅ Docker servisleri (PostgreSQL, Redis, MinIO)
- ✅ AI servisleri (Chatbot, Avatar, Pixel Art)
- ✅ Backend API (FastAPI)
- ✅ Android emülatörü
- ✅ Flutter uygulaması (Android'de)

**Kullanım:** `start_mobile.bat` dosyasına çift tıklayın

### 2. `stop_mobile.bat` - Durdurma
**Tüm mobil servisleri durdurur:**
- ✅ Flutter uygulaması
- ✅ Backend API
- ✅ Docker servisleri

**Kullanım:** `stop_mobile.bat` dosyasına çift tıklayın

## 🌐 Servis URL'leri

| Servis | URL | Açıklama |
|--------|-----|----------|
| Backend API | http://localhost:8000 | Ana API |
| API Docs | http://localhost:8000/docs | Swagger UI |
| Chatbot AI | http://localhost:8001 | Sohbet servisi |
| Avatar AI | http://localhost:8002 | Görsel üretimi |
| Pixel AI | http://localhost:8003 | Sprite üretimi |
| MinIO | http://localhost:9001 | Dosya yönetimi |

## 🔑 Hesap Oluşturma

- Uygulamada **"Register"** butonuna tıklayın
- Email ve şifre ile hesap oluşturun
- Giriş yapıp karakterinizi oluşturun

## ⚠️ Gereksinimler

- **Docker Desktop** (start_all.bat için)
- **Flutter SDK** (mobile uygulaması için)
- **Python 3.11+** (backend için)

## 🎮 Kullanım

1. **`start_mobile.bat`** dosyasına çift tıklayın
2. Android emülatöründe uygulama açılacak
3. Hesap oluşturun ve giriş yapın
4. Karakterinizi detaylı prompt ile oluşturun ve oynayın!

## 🛠️ Sorun Giderme

### Docker Hatası
```
HATA: Docker servisleri başlatılamadı!
```
**Çözüm:** Docker Desktop'u başlatın ve tekrar deneyin.

### Flutter Hatası
```
Error: No pubspec.yaml file found.
```
**Çözüm:** `mobile` klasöründe olduğunuzdan emin olun.

### Port Hatası
```
Port 8000 is already in use
```
**Çözüm:** `stop_mobile.bat` çalıştırıp tekrar deneyin.

## 📞 Yardım

Sorun yaşarsanız:
1. `stop_mobile.bat` çalıştırın
2. Birkaç saniye bekleyin
3. `start_mobile.bat` tekrar çalıştırın

---

**🎉 PixPal ile AI destekli sanal arkadaş deneyiminin keyfini çıkarın!**
