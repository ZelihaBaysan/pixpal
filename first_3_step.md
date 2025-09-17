# 1️⃣ Planlama ve Temel Kurulum (1 hafta)

### A. Gereksinimleri Belirle

* **Kullanıcı Senaryoları (User Stories)**:

  1. Kullanıcı kayıt olabilir, giriş yapabilir.
  2. Kullanıcı karakter oluşturabilir (isim, cinsiyet, saç, göz, kişilik özellikleri).
  3. Kullanıcı dummy chat ile konuşabilir.
  4. Kullanıcı dummy oyun ekranında karakterini görebilir.
  5. Kullanıcı dummy mağazadan ürün listeleyebilir.

* **Ekran Listesi**:

  * Login
  * Register
  * Home
  * Character Create
  * Chat
  * Game
  * Store

* **AI Kısımları (sonradan eklenecek)**:

  * Sohbet modeli
  * Avatar üretimi
  * Pixel sprite üretimi

---

### B. Proje Yapısı Oluştur

```
/my-virtual-friend
│── /backend
│── /mobile
│── /ai
│── /docs
│── docker-compose.yml
│── README.md
```

* **Amaç:** Her şey modüler olsun; AI servisleri sonradan `/ai` içinde çalışacak.
* Docker Compose ile PostgreSQL + backend + AI servislerini başlatmayı planla ama AI prototipleri sonraya bırak.

---

### C. Teknoloji Stack

| Katman          | Teknoloji                            | Sebep                                           |
| --------------- | ------------------------------------ | ----------------------------------------------- |
| Backend         | Python + FastAPI                     | Hızlı, async destekli, Swagger ile kolay test   |
| DB              | PostgreSQL + SQLAlchemy              | Güçlü ve open-source, embedding tabloları kolay |
| Mobil           | Flutter                              | Android + iOS tek kod tabanı                    |
| Web (opsiyonel) | Next.js + React 18                   | MVP sonrası Progressive Web App                 |
| AI              | LLaMA 3 8B, SDXL, Pixel LoRA         | Açık kaynak, ticari kullanım serbest            |
| Deployment      | Docker + Docker Compose              | Local + production uyumlu                       |
| Storage         | MinIO / AWS S3                       | Görselleri saklamak için                        |
| Auth            | JWT (PyJWT) + Flutter secure storage | Güvenli token yönetimi                          |

---

# 2️⃣ Backend İskeleti (FastAPI, 2 hafta)

### A. Dosya Yapısı Önerisi

```
/backend
│── main.py                  # FastAPI giriş noktası
│── requirements.txt
│── /app
│    │── __init__.py
│    │── config.py           # DB URL, secret key, env değişkenleri
│    │── database.py         # SQLAlchemy DB engine
│    │── models.py           # User, Character, GameState, Purchases
│    │── schemas.py          # Pydantic request/response
│    │── utils.py            # JWT helper, password hashing
│
│    /routers
│       │── auth.py          # register/login
│       │── characters.py    # CRUD, dummy veri
│       │── chat.py          # dummy cevap
│       │── games.py         # dummy game state
│       │── store.py         # dummy ürün listesi
```

### B. Adım Adım Backend Kurulumu

1. **Sanal ortam oluştur:** `python -m venv venv` + `pip install fastapi uvicorn sqlalchemy psycopg2-binary pydantic python-jose passlib`

2. **DB bağlantısı:** `database.py` içinde SQLAlchemy engine + session.

3. **Model tanımları:** `models.py` → User(id, username, email, hashed\_password), Character(id, user\_id, name, attributes), GameState, Purchases.

4. **Routers:**

   * `/auth/register` → kullanıcı kaydı, password hash
   * `/auth/login` → JWT token üret
   * `/characters` → GET, POST, PUT (dummy veri)
   * `/chat` → POST, dummy cevap “Merhaba!”
   * `/games` → GET dummy can bar + sprite URL
   * `/store` → GET dummy ürün listesi

5. **Swagger / Docs:** `http://localhost:8000/docs` üzerinden test et.

### C. Çıktı

* Çalışan backend
* Swagger ile test edilebilir endpointler
* Dummy veri ile mobil prototip bağlantısına hazır

---

# 3️⃣ Mobil Uygulama İskeleti (Flutter, 2 hafta)

### A. Dosya Yapısı

```
/mobile
│── lib
│    │── main.dart
│    │── /core
│    │    │── api_client.dart       # HTTP client (Dio)
│    │    │── app_config.dart       # baseURL, env
│    │── /models
│    │    │── user.dart
│    │    │── character.dart
│    │    │── chat_message.dart
│    │    │── game_state.dart
│    │── /providers
│    │    │── auth_provider.dart
│    │    │── character_provider.dart
│    │    │── chat_provider.dart
│    │    │── game_provider.dart
│    │── /screens
│    │    │── login_screen.dart
│    │    │── register_screen.dart
│    │    │── home_screen.dart
│    │    │── character_create_screen.dart
│    │    │── chat_screen.dart       # dummy mesaj
│    │    │── game_screen.dart       # dummy sprite
│    │    │── store_screen.dart
│    │── /widgets
│    │    │── chat_bubble.dart
│    │    │── character_card.dart
│    │    │── game_hud.dart
│── pubspec.yaml
```

---

### B. Adım Adım Flutter Kurulumu

1. Flutter SDK kur
2. `flutter create my_virtual_friend`
3. `pubspec.yaml` → bağımlılıklar:

   * `dio` → backend bağlantısı
   * `flutter_riverpod` → state management
   * `flutter_secure_storage` → JWT token saklama
   * `cached_network_image` → avatar / sprite için
4. **Login/Register ekranları** → backend ile bağlantı test
5. **Home + Character Create ekranları** → dummy karakter oluşturma
6. **Chat ekranı** → dummy mesaj “Merhaba, ben test karakteriyim”
7. **Game ekranı** → dummy sprite + can bar göster
8. **Store ekranı** → dummy ürün listesi göster

### C. Çıktı

* Kullanıcı giriş yapabilir
* Karakter oluşturabilir (dummy)
* Chat ekranı ve oyun ekranı çalışır
* Mobil uygulama backend ile iletişim kurabiliyor

---

Bu üç adım **MVP’nin temel iskeleti** olacak. Bundan sonra yapacağın adımlar: AI entegrasyonu (chat, avatar, pixel sprite), oyun mekaniği ve IAP olacak.

---
