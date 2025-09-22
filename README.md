# 🎮 PixPal - AI Destekli Sanal Arkadaş Uygulaması

PixPal, kullanıcıların AI destekli sanal karakterler oluşturabileceği, onlarla sohbet edebileceği ve mini oyunlar oynayabileceği modern bir mobil uygulamadır.

## ✨ Özellikler

### 🤖 AI Destekli Karakterler
- **Akıllı Sohbet:** LLaMA tabanlı chatbot ile doğal konuşma
- **Avatar Üretimi:** Stable Diffusion ile özel karakter görselleri
- **Pixel Art:** Retro tarzda oyun sprite'ları

### 🎮 Oyun Mekanikleri
- **Yaşam Simülasyonu:** HP ve Energy sistemi
- **Mini Oyunlar:** Karakterinizle etkileşimli aktiviteler
- **Dinlenme Sistemi:** Cooldown mekanikleri

### 💰 Monetizasyon
- **In-App Purchase:** Sağlık, enerji ve kozmetik ürünler
- **Premium Paketler:** Özel özellikler ve bonuslar

## 🏗️ Teknoloji Stack

### Backend
- **FastAPI** - Modern Python web framework
- **PostgreSQL** - Güçlü ilişkisel veritabanı
- **Redis** - Cache ve kuyruk sistemi
- **MinIO** - Object storage
- **SQLAlchemy** - ORM

### Mobile
- **Flutter** - Cross-platform mobil geliştirme
- **Riverpod** - State management
- **Dio** - HTTP client

### AI Services
- **LLaMA 3 8B** - Sohbet AI'sı
- **Stable Diffusion XL** - Avatar üretimi
- **Pixel Art LoRA** - Sprite üretimi

### DevOps
- **Docker** - Containerization
- **Docker Compose** - Multi-service orchestration

## 🚀 Hızlı Başlangıç

### 1. Gereksinimler
- Docker & Docker Compose
- Flutter SDK 3.3+
- Python 3.11+

### 2. Projeyi Çalıştırma

#### Windows
```cmd
start.bat
```

#### macOS/Linux
```bash
./start.sh
```

#### Manuel Kurulum
```bash
# Backend ve AI servisleri
docker-compose up -d
cd ai && docker-compose -f docker-compose.ai.yml up -d

# Mobile app
cd mobile
flutter pub get
flutter run
```

### 3. Demo Hesap
- **Email:** `demo@example.com`
- **Şifre:** `demo123`

## 📱 Kullanım

1. **Kayıt/Giriş** - Demo hesap ile giriş yapın
2. **Karakter Oluştur** - İsim, kişilik ve stil seçin
3. **Sohbet Et** - AI ile doğal konuşmalar yapın
4. **Oyun Oyna** - Mini oyunlar ve aktiviteler
5. **Mağaza** - Ürün satın al ve karakterinizi geliştirin

## 🌐 Servis URL'leri

| Servis | URL | Açıklama |
|--------|-----|----------|
| Backend API | http://localhost:8000 | Ana API |
| API Docs | http://localhost:8000/docs | Swagger UI |
| Chatbot AI | http://localhost:8001 | Sohbet servisi |
| Avatar AI | http://localhost:8002 | Görsel üretimi |
| Pixel AI | http://localhost:8003 | Sprite üretimi |
| MinIO | http://localhost:9001 | Dosya yönetimi |

## 📁 Proje Yapısı

```
pixpal/
├── backend/           # FastAPI backend
│   ├── app/
│   │   ├── routers/   # API endpoints
│   │   ├── models/    # Database models
│   │   ├── services/  # Business logic
│   │   └── workers/   # Background tasks
├── mobile/            # Flutter app
│   ├── lib/
│   │   ├── screens/   # UI screens
│   │   ├── providers/ # State management
│   │   └── models/    # Data models
├── ai/                # AI services
│   ├── chatbot/       # Chat AI service
│   ├── avatar/        # Avatar generation
│   └── pixel/         # Pixel art service
└── docs/              # Documentation
```

## 🔧 Geliştirme

### Backend Geliştirme
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload
```

### Mobile Geliştirme
```bash
cd mobile
flutter pub get
flutter run
```

### AI Servisleri
```bash
cd ai/chatbot
pip install -r requirements.txt
python main.py
```

## 🧪 Test

### API Test
```bash
# Health check
curl http://localhost:8000/health

# AI services
curl http://localhost:8001/health
curl http://localhost:8002/health
curl http://localhost:8003/health
```

### Mobile Test
- Android emülatör veya fiziksel cihaz
- iOS simülatör (macOS'ta)

## 📊 Performans

### Sistem Gereksinimleri
- **RAM:** En az 8GB (AI servisleri için)
- **CPU:** 4+ core önerilen
- **Disk:** 5GB+ boş alan
- **GPU:** AI üretimi için (opsiyonel)

### Optimizasyon
- Docker container'ları için resource limits
- AI model cache'leme
- Database connection pooling
- Redis cache stratejileri

## 🔒 Güvenlik

### Production Ayarları
- Güçlü JWT secret key
- CORS origin kısıtlamaları
- Environment variables
- HTTPS zorunluluğu

### Veri Koruma
- Şifre hash'leme (bcrypt)
- JWT token expiration
- Input validation
- SQL injection koruması

## 🚀 Deployment

### Docker Production
```bash
# Environment variables
cp env.example .env
# .env dosyasını production değerleriyle güncelleyin

# Production build
docker-compose -f docker-compose.prod.yml up -d
```

### Cloud Deployment
- **Backend:** Railway, Render, AWS ECS
- **Database:** AWS RDS, Google Cloud SQL
- **Storage:** AWS S3, Google Cloud Storage
- **AI Models:** RunPod, Vast.ai

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add amazing feature'`)
4. Push edin (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için [LICENSE](LICENSE) dosyasına bakın.

## 📞 İletişim

- **Proje:** [GitHub Repository](https://github.com/yourusername/pixpal)
- **Issues:** [GitHub Issues](https://github.com/yourusername/pixpal/issues)
- **Discussions:** [GitHub Discussions](https://github.com/yourusername/pixpal/discussions)

## 🙏 Teşekkürler

- **FastAPI** - Modern Python web framework
- **Flutter** - Cross-platform mobil geliştirme
- **Stable Diffusion** - AI görsel üretimi
- **LLaMA** - Open source language model
- **Docker** - Containerization platform

---

**🎉 PixPal ile AI destekli sanal arkadaş deneyiminin keyfini çıkarın!**
