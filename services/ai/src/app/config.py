from functools import lru_cache

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "N'Sera AI"
    openai_api_key: str = Field(default="", description="Optionnel : génération de messages")
    openai_base_url: str = "https://api.openai.com/v1"
    openai_model: str = "gpt-4o-mini"
    openai_emergency_model: str = Field(
        default="gpt-4o",
        description="Modèle pour /v1/messages/emergency-context",
    )


@lru_cache
def get_settings() -> Settings:
    return Settings()
