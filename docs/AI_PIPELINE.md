# AI Pipeline Güncellemesi

## Chatbot
- İstek payload’ı: `{ character, mood, stats, bars, message, session_id?, user_id, language }`
- Yanıt: `{ reply, mood_delta, tone, expression }`
- Mood delta backend’de clamp edilip expression seçimi yapılır.
- Mesajlar gönderilmeden önce moderasyon filtresi uygular (küfür/self-harm vb.).

## Avatar & Pixel
- Kuyruk işlerinde appearance/personality bilgileri gönderilir.
- Sonuç: `main_image_url`, isimlendirilmiş expression seti (`neutral`, `happy`, `sad`, ...), sprite metadata.


