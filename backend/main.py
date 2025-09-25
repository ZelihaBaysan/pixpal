from datetime import datetime
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text

from app.routers import ai_jobs as ai_jobs_router
from app.routers import auth as auth_router
from app.routers import characters as characters_router
from app.routers import chat as chat_router
from app.routers import games as games_router
from app.routers import activities as activities_router
from app.routers import store as store_router
from app.routers import storage as storage_router
from app.config import settings
from app.database import engine
from app.models import Base
from app.utils.exceptions import register_exception_handlers


app = FastAPI(
    title="PixPal Backend API",
    version="0.1.0",
    description="""
    ## PixPal - AI Destekli Sanal Arkadaş Uygulaması
    
    PixPal, kullanıcıların AI destekli sanal karakterler oluşturabileceği, onlarla sohbet edebileceği ve mini oyunlar oynayabileceği modern bir mobil uygulamadır.
    
    ### Özellikler
    * **AI Destekli Karakterler**: LLaMA tabanlı chatbot ile doğal konuşma
    * **Avatar Üretimi**: Stable Diffusion ile özel karakter görselleri
    * **Pixel Art**: Retro tarzda oyun sprite'ları
    * **Yaşam Simülasyonu**: HP ve Energy sistemi
    * **Mini Oyunlar**: Karakterinizle etkileşimli aktiviteler
    
    ### Authentication
    Bu API JWT token tabanlı authentication kullanır. Token'ı `Authorization: Bearer <token>` header'ında gönderin.
    """,
    contact={
        "name": "PixPal Development Team",
        "url": "https://github.com/yourusername/pixpal",
        "email": "support@pixpal.com",
    },
    license_info={
        "name": "MIT License",
        "url": "https://opensource.org/licenses/MIT",
    },
    servers=[
        {
            "url": "http://localhost:8000",
            "description": "Development server"
        },
        {
            "url": "https://api.pixpal.com",
            "description": "Production server"
        },
    ],
)

# Register exception handlers
register_exception_handlers(app)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins if settings.is_production else ["http://localhost:3000", "http://localhost:8080", "http://10.0.2.2:8000"],
    allow_credentials=settings.cors_credentials,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["*"],
)


@app.get("/health")
async def health_check():
    """Comprehensive health check endpoint"""
    from app.utils.logging import logger
    from app.database import engine
    
    health_status = {
        "status": "ok",
        "env": settings.app_env,
        "timestamp": datetime.utcnow().isoformat(),
        "services": {}
    }
    
    # Check database connection
    try:
        async with engine.begin() as conn:
            await conn.execute(text("SELECT 1"))
        health_status["services"]["database"] = "healthy"
    except Exception as e:
        health_status["services"]["database"] = "unhealthy"
        health_status["status"] = "degraded"
        logger.error("Database health check failed", error=str(e))
    
    # Check AI services (skip degrading status in non-production)
    ai_services = {
        "chatbot": settings.chatbot_url,
        "avatar": settings.avatar_url,
        "pixel": settings.pixel_url,
    }

    if settings.is_production:
        for service_name, service_url in ai_services.items():
            try:
                import httpx
                async with httpx.AsyncClient(timeout=5.0) as client:
                    response = await client.get(f"{service_url}/health")
                    if response.status_code == 200:
                        health_status["services"][service_name] = "healthy"
                    else:
                        health_status["services"][service_name] = "unhealthy"
                        health_status["status"] = "degraded"
            except Exception as e:
                health_status["services"][service_name] = "unavailable"
                health_status["status"] = "degraded"
                logger.warning(f"AI service {service_name} health check failed", error=str(e))
    else:
        # In local/dev, skip AI health checks to avoid unnecessary timeouts
        for service_name in ai_services.keys():
            health_status["services"][service_name] = "skipped"
    
    return health_status


# Routers
app.include_router(ai_jobs_router.router, prefix="/ai/jobs", tags=["ai-jobs"])
app.include_router(auth_router.router, prefix="/auth", tags=["auth"])
app.include_router(characters_router.router, prefix="/characters", tags=["characters"])
app.include_router(chat_router.router, prefix="/chat", tags=["chat"])
app.include_router(games_router.router, prefix="/games", tags=["games"])
app.include_router(store_router.router, prefix="/store", tags=["store"])
app.include_router(storage_router.router, prefix="/storage", tags=["storage"])
app.include_router(activities_router.router, prefix="/activities", tags=["activities"])


@app.on_event("startup")
async def on_startup() -> None:
    # Local dev convenience: auto-create tables
    if settings.app_env == "local":
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)


