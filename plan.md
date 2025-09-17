# 🚀 Yol Haritası Ağacı

```
1. Planlama ve Temel Kurulum
   ├─ Gereksinimleri çıkar (özellik listesi, ekranlar, AI kısımları)
   ├─ Proje repo yapısı oluştur (backend, mobile, ai, docs)
   ├─ Teknoloji stack seçimi:
   │    • Backend → Python + FastAPI
   │    • DB → PostgreSQL + SQLAlchemy
   │    • Mobil → Flutter (Android & iOS)
   │    • Web (ileride) → Next.js + React 18
   │    • AI → 
   │        - Sohbet: LLaMA 3 8B (Meta, open-source, ticari kullanım serbest)
   │        - Görsel: Stable Diffusion XL 1.0 (Stability AI)
   │        - Pixel Art: SDXL + Pixel Art LoRA
   │    • Deployment → Docker + Docker Compose
   │    • Cloud Storage → MinIO (lokalde) / AWS S3 (production)
   │    • Auth → JWT (PyJWT + Flutter secure storage)
```

---

```
2. Backend İskeleti (FastAPI)
   ├─ Kullanıcı yönetimi (register/login, JWT)
   ├─ DB şeması (users, characters, game_state, purchases)
   ├─ Routers:
   │    • /auth → kullanıcı giriş/kayıt
   │    • /characters → CRUD (şimdilik AI yok, dummy veri)
   │    • /chat → dummy cevap döndür
   │    • /games → dummy oyun verisi
   │    • /store → dummy satın alma
   ├─ Çıktı: Çalışan backend + Swagger dokümantasyonu
```

---

```
3. Mobil Uygulama İskeleti (Flutter)
   ├─ Ekranlar:
   │    • Login / Register
   │    • Home (karakter + menü)
   │    • Character Create (dummy karakter kaydı)
   │    • Chat (dummy bot cevabı)
   │    • Game (dummy sprite + can bar)
   │    • Store (dummy ürün listesi)
   ├─ State Management: Riverpod 3 (veya Bloc)
   ├─ Backend bağlantısı: Dio HTTP client
   ├─ Çıktı: Kullanıcı uygulamada giriş yapıp, dummy ekranları gezebiliyor
```

---

```
4. AI Entegrasyonu Başlangıç (Backend tarafında)
   ├─ Sohbet AI:
   │    • LLaMA 3 8B modelini HuggingFace'ten indir
   │    • vLLM veya TGI ile inference server kur
   │    • /chat endpointini gerçek modele bağla
   │    • Prompt pipeline: kullanıcı karakter özelliklerini "persona" olarak ekle
   ├─ Çıktı: Uygulamada kullanıcı yazınca AI cevap veriyor
```

---

```
5. Avatar Üretimi (Gerçekçi Çizim)
   ├─ Stable Diffusion XL 1.0 indir
   ├─ ControlNet + IP-Adapter kur (aynı karakteri farklı ifadelerle üretmek için)
   ├─ Backend → /characters endpointine "generate avatar" ekle
   ├─ Flutter → Character Create ekranına "Avatar oluştur" butonu ekle
   ├─ Çıktı: Kullanıcı karakteri oluşturunca 1 ana avatar + 5-6 yüz ifadesi geliyor
```

---

```
6. Pixel Karakter (Sprite)
   ├─ Pixel Art LoRA ile SDXL pipeline kur
   ├─ Sprite sheet template hazırla (idle, walk, attack vs.)
   ├─ Backend → /games endpointine "generate sprite" ekle
   ├─ Flutter → Game ekranında dummy sprite yerine AI sprite göster
   ├─ Çıktı: Kullanıcı karakterinin pixel sprite'ı oyun ekranında görünüyor
```

---

```
7. Oyun Mekanikleri
   ├─ Basit mini oyunlar (Flutter içinde 2D):
   │    • Flame Engine (Flutter 2D oyun motoru)
   │    • Örnek: duş alma oyunu, avlanma oyunu
   ├─ Oyun state → backend'de game_state tablosuna kaydedilsin
   ├─ Can bar, dinlenme süresi (cooldown), yaralanma
   ├─ Çıktı: Kullanıcı karakteri oyunla etkileşime giriyor, backend state tutuyor
```

---

```
8. Monetizasyon (Para Kazanma)
   ├─ Google Play Billing entegrasyonu (Flutter plugin: in_app_purchase)
   ├─ Backend → /store gerçek ürünler + satın alma doğrulama
   ├─ Örn: Acil şifa paketi, kostümler, ekspres dinlenme
   ├─ Çıktı: Kullanıcı gerçek parayla mağazadan ürün satın alabiliyor
```

---

```
9. Web Uygulaması (Opsiyonel, mobil sonrası)
   ├─ Next.js + React 18 + Tailwind
   ├─ Ekranlar mobildekiyle aynı (Login, Chat, Character, Game)
   ├─ Backend aynı kullanılacak
   ├─ Çıktı: Web tarayıcıdan da aynı deneyim
```

---

```
10. Production & Ölçekleme
   ├─ Docker Compose → dev ortam
   ├─ Kubernetes (opsiyonel, ölçek büyüyünce)
   ├─ Cloud deploy:
   │    • Backend → Railway / Render / AWS ECS
   │    • DB → AWS RDS (Postgres)
   │    • Storage → AWS S3
   │    • AI modelleri → RunPod / Vast.ai GPU kiralama
   ├─ Çıktı: Proje cloud ortamda çalışır, kullanıcıya hazır
```

---

# 🔑 Kritik Noktalar

* **Başlangıçta AI değil, iskelet** → önce kullanıcı akışı, backend + mobil temel.
* **AI entegrasyonu modüler** → backend’de `/services/ai_chat.py`, `/ai_image.py`, `/ai_pixel.py` dosyaları.
* **Oyun için Flutter Flame** kullan, AI sadece sprite üretir.
* **Tüm AI’ları kendi sunucunda open-source çalıştırırsan lisans sıkıntın olmaz.**

---

👉 Yani sıralama şu:
**İskelet → Backend → Mobil → Sohbet AI → Avatar AI → Pixel AI → Oyun → Monetizasyon → Web → Production.**

