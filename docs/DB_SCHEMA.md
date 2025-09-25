# Veritabanı Şeması (Özet)

## users
- id (PK)
- email (unique)
- password_hash
- created_at

## characters
- id (PK)
- user_id (FK → users)
- name
- appearance (JSON)
- personality (JSON)
- stats (JSON)
- money (int)
- mood_valence (float)
- mood_arousal (float)
- portrait_main_url
- expressions (JSON)
- pixel_sprite_id
- pixel_sprite_url
- created_at / updated_at

## chat_sessions
- id (PK)
- character_id (FK → characters)
- user_id (FK → users)
- started_at / ended_at
- mood_valence_start / mood_arousal_start
- mood_valence_end / mood_arousal_end

## chat_messages
- id (PK)
- session_id (FK → chat_sessions)
- sender (user | ai | system)
- text
- mood_valence_delta / mood_arousal_delta
- expression_key
- created_at

## activity_logs
- id (PK)
- character_id (FK → characters)
- user_id (FK → users)
- activity
- hunger_delta / sleep_delta / cleanliness_delta / money_delta
- mood_valence_delta / mood_arousal_delta
- created_at

## purchases
- id (PK)
- user_id (FK → users)
- item_id
- receipt (unique)
- status
- created_at

## ai_jobs
- id (PK)
- user_id (FK → users)
- character_id (FK → characters, nullable)
- job_type (portrait | expressions | pixel_sprite)
- status (pending | processing | done | failed)
- payload (JSON)
- result (JSON)
- error
- created_at / updated_at


