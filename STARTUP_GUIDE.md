# PixPal Manuel Başlatma & Durdurma Rehberi

Bu rehber, otomatik scriptler olmadan projenin tüm bileşenlerini nasıl başlatıp durduracağını adım adım anlatır.

## 1) Backend ve altyapı (Docker)

```powershell
cd C:\Users\zelha\Downloads\pixpal
docker compose up --build

# Arka planda çalıştırmak istersen
docker compose up -d --build

# Logları izlemek
docker compose logs -f backend
```

Kapatma:
```powershell
docker compose down
# Tam sıfırlama için
docker compose down -v
```

## 2) (Opsiyonel) AI servisleri

```powershell
cd C:\Users\zelha\Downloads\pixpal\ai
docker compose -f docker-compose.ai.yml up --build

# Arka plan
docker compose -f docker-compose.ai.yml up -d --build

# Loglar
docker compose -f docker-compose.ai.yml logs -f
```

Kapatma: `docker compose -f docker-compose.ai.yml down`

## 3) Flutter mobil uygulaması

1. Android Studio'dan `pixpal` emülatörünü başlat veya fiziksel cihazı bağla (`adb devices` ile kontrol edebilirsin).
2. Flutter uygulamasını çalıştır:

```powershell
cd C:\Users\zelha\Downloads\pixpal\mobile
flutter pub get
flutter run
# Belirli cihazda çalıştırmak için
flutter run -d pixpal
```

Mobil oturumu durdurmak: terminalde `Ctrl+C`.

## 4) Sağlık kontrolleri

```powershell
curl http://localhost:8000/health
curl http://localhost:8001/health   # chatbot
curl http://localhost:8002/health   # avatar
curl http://localhost:8003/health   # pixel
docker compose ps
```

## 5) Faydalı notlar

- Android emülatörü için backend URL'si `http://10.0.2.2:8000` olmalı.
- Fiziksel cihazda test ederken makinenin yerel IP adresini kullan.
- Log inceleme için: `docker compose logs -f backend` veya `flutter run` çıktısı.
- Konteynerleri yeniden kurarken sırayla `docker compose down` ve `docker compose up --build` komutlarını kullan.

## 6) Durdurma özet

```powershell
# Backend ve altyapı
docker compose down

# AI servisleri (varsa)
cd ai
docker compose -f docker-compose.ai.yml down

# Flutter uygulaması
Ctrl+C (flutter run terminali)

# Emülatör
adb emu kill   # veya Android Studio’dan kapat
```

Bu adımları izleyerek projeyi tamamen manuel şekilde yönetebilirsin.
