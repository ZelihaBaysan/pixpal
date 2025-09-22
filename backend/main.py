from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import ai_jobs as ai_jobs_router
from app.routers import auth as auth_router
from app.routers import characters as characters_router
from app.routers import chat as chat_router
from app.routers import games as games_router
from app.routers import store as store_router
from app.routers import storage as storage_router
from app import settings
from app.database import engine
from app.models import Base


app = FastAPI(title="PixPal Backend", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins if settings.is_production else ["*"],
    allow_credentials=settings.cors_credentials,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["*"],
)


@app.get("/health")
async def health_check():
    return {"status": "ok", "env": settings.app_env}


# Routers
app.include_router(ai_jobs_router.router, prefix="/ai/jobs", tags=["ai-jobs"])
app.include_router(auth_router.router, prefix="/auth", tags=["auth"])
app.include_router(characters_router.router, prefix="/characters", tags=["characters"])
app.include_router(chat_router.router, prefix="/chat", tags=["chat"])
app.include_router(games_router.router, prefix="/games", tags=["games"])
app.include_router(store_router.router, prefix="/store", tags=["store"])
app.include_router(storage_router.router, prefix="/storage", tags=["storage"])


@app.on_event("startup")
async def on_startup() -> None:
    # Local dev convenience: auto-create tables
    if settings.app_env == "local":
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)


