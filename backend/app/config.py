from typing import List
from pydantic_settings import BaseSettings
from pydantic import Field, field_validator, ValidationInfo


class Settings(BaseSettings):
    app_env: str = Field(default="local", alias="APP_ENV")
    port: int = Field(default=8000, alias="PORT")

    database_url: str = Field(default="postgresql+asyncpg://pixpal:pixpal@localhost:5432/pixpal", alias="DATABASE_URL")
    redis_url: str = Field(default="redis://localhost:6379/0", alias="REDIS_URL")

    minio_endpoint: str = Field(default="http://localhost:9000", alias="MINIO_ENDPOINT")
    minio_access_key: str = Field(default="minioadmin", alias="MINIO_ACCESS_KEY")
    minio_secret_key: str = Field(default="minioadmin", alias="MINIO_SECRET_KEY")

    jwt_secret: str = Field(default="", alias="JWT_SECRET")
    jwt_algorithm: str = Field(default="HS256", alias="JWT_ALGORITHM")
    jwt_expire_hours: int = Field(default=12, alias="JWT_EXPIRE_HOURS")

    # Email Settings
    smtp_host: str = Field(default="smtp.gmail.com", alias="SMTP_HOST")
    smtp_port: int = Field(default=587, alias="SMTP_PORT")
    smtp_username: str = Field(default="", alias="SMTP_USERNAME")
    smtp_password: str = Field(default="", alias="SMTP_PASSWORD")
    smtp_use_tls: bool = Field(default=True, alias="SMTP_USE_TLS")
    from_email: str = Field(default="noreply@pixpal.com", alias="FROM_EMAIL")
    from_name: str = Field(default="PixPal", alias="FROM_NAME")

    # Security Settings
    email_verification_expire_hours: int = Field(default=24, alias="EMAIL_VERIFICATION_EXPIRE_HOURS")
    password_reset_expire_hours: int = Field(default=1, alias="PASSWORD_RESET_EXPIRE_HOURS")
    two_factor_issuer: str = Field(default="PixPal", alias="TWO_FACTOR_ISSUER")

    # AI Service URLs
    chatbot_url: str = Field(default="http://localhost:8001", alias="CHATBOT_URL")
    avatar_url: str = Field(default="http://localhost:8002", alias="AVATAR_URL")
    pixel_url: str = Field(default="http://localhost:8003", alias="PIXEL_URL")

    # CORS Settings
    cors_origins: List[str] = Field(default=["http://localhost:3000", "http://localhost:8080"], alias="CORS_ORIGINS")
    cors_credentials: bool = Field(default=True, alias="CORS_CREDENTIALS")

    @field_validator("jwt_secret", mode="before")
    @classmethod
    def generate_jwt_secret(cls, v: str | None, info: ValidationInfo) -> str:
        """Generate or validate JWT secret based on environment."""
        app_env = str(info.data.get("app_env", "local")).lower()

        if app_env in {"local", "development", "dev"}:
            # Allow empty or placeholder secrets for local development
            return v or "devsecret"

        # Production-like environments must supply a stable, non-placeholder secret
        if not v or v == "devsecret":
            raise ValueError("JWT_SECRET must be set for production environments")

        return v

    @field_validator("cors_origins", mode="before")
    @classmethod
    def parse_cors_origins(cls, v):
        """Parse comma-separated CORS origins"""
        if isinstance(v, str):
            return [origin.strip() for origin in v.split(",") if origin.strip()]
        elif isinstance(v, list):
            return v
        return v

    @property
    def is_production(self) -> bool:
        return self.app_env.lower() in ["production", "prod"]

    @property
    def is_development(self) -> bool:
        return self.app_env.lower() in ["local", "development", "dev"]

    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False


settings = Settings()  # singleton for simple usage


