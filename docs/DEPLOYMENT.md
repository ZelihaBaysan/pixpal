# Deployment Notları

- Backend `.env` dosyasında rate limiting ve moderasyon için `MODERATION_ENABLED`, `RATE_LIMIT_PER_MIN` gibi değişkenler kullanın.
- Alembic migrasyonlarını deploy öncesi çalıştırın: `alembic upgrade head`.
- AI servisleri için GPU kaynakları opsiyonel; JSON kontratlarının aynı olduğundan emin olun.
- Mobil istemci, `.env` benzeri bir yapılandırma ile API taban adresini almalıdır.


