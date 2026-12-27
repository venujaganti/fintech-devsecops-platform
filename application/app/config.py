"""Typed application configuration loaded from environment variables."""
from functools import lru_cache

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    app_name: str = "FinTech Payment API"
    environment: str = "local"
    log_level: str = "INFO"
    database_url: str = Field(
        default="postgresql+psycopg://fintech:fintech@localhost:5432/fintech"
    )
    api_v1_prefix: str = "/api/v1"
    metrics_enabled: bool = True
    jwt_secret: str | None = None


@lru_cache
def get_settings() -> Settings:
    """Return one cached settings instance."""
    return Settings()


settings = get_settings()
