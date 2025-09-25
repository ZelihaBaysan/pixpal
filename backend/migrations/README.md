# Alembic

`alembic.ini` ve `migrations` yapılandırması hazır.

Yeni migration oluşturmak için:

```bash
cd backend
alembic revision --autogenerate -m "initial schema"
```

Migration uygulamak için:

```bash
alembic upgrade head
```



