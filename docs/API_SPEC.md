# PixPal API Taslağı

## Authentication

- `POST /auth/register` — Kullanıcı kaydı
- `POST /auth/login` — JWT token üretimi

`Authorization: Bearer <token>` header’ı tüm korumalı uç noktalarda gerekli.

## Karakter Yönetimi

- `POST /characters/`
  - Body: `{ name, appearance, personality, stats?, money?, mood? }`
  - Response: `CharacterResponse`
- `GET /characters/{id}`
- `PATCH /characters/{id}` — Görünüş, kişilik, istatistik ve mood güncellemeleri

Karakter objesi mood (`valence`, `arousal`), bar değerleri ve asset URL’larını içerir.

## Sohbet

- `POST /chat/send`
  - Body: `{ character_id, session_id?, text }`
  - Response: `{ session_id, reply, mood, bars }`
  - AI servisi JSON döner: `reply`, `mood_delta`, `tone|expression`
  - Moderasyon filtresi uygular, rate limit varsayılanı 30 istek/dk
- Chat mesajları otomatik olarak `chat_sessions` ve `chat_messages` tablolarına kaydedilir.

## Aktiviteler

- `POST /activities/perform`
  - Body: `{ character_id, activity, bars }`
  - Response mood ve bar değişimleri, animasyon adı ve expression anahtarını döner.

Aktiviteler: `bed`, `kitchen`, `shower`, `game`.

## AI Job Servisi

- `POST /ai/jobs/` – `avatar`, `pixel_sprite`
- `GET /ai/jobs/{id}` – Kuyruk durumunu döner

## Depolama

- `POST /storage/presign` — MinIO/S3 presigned URL üretimi

## Mağaza & Oyun

- `GET /store/items`
- `POST /store/purchase`
- `POST /games/state`
- `POST /games/actions`

## Notlar

- Rate limiting ve moderasyon kontrolleri backend seviyesinde planlandı
- Tüm yeni mood/bar değişimleri clamp fonksiyonlarıyla sınırlandırılır


