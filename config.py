from pathlib import Path

import httpx
from openai import AsyncOpenAI
from pydantic import AnyHttpUrl, Field, SecretStr, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

PROJECT_DIR = Path(__file__).resolve().parent


class CatalogSettings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=PROJECT_DIR / ".env",
        env_prefix="PET_",
        env_ignore_empty=True,
        extra="ignore",
        hide_input_in_errors=True,
    )

    litellm_base_url: AnyHttpUrl = AnyHttpUrl("http://127.0.0.1:4000/v1")
    litellm_api_key: SecretStr = Field(min_length=1)
    model_timeout: float = Field(default=90, gt=0, allow_inf_nan=False)
    embedding_model: str = Field(default="pet-embeddings-v1", min_length=1)

    qdrant_url: AnyHttpUrl = AnyHttpUrl("http://127.0.0.1:6333")
    qdrant_api_key: SecretStr | None = None
    qdrant_timeout: float = Field(default=10, gt=0, allow_inf_nan=False)
    qdrant_catalog_alias: str = Field(default="pet-schema", min_length=1)
    schema_search_limit: int = Field(default=8, gt=0)

    business_schemas: tuple[str, ...] = ("public",)
    ddl_path: Path = PROJECT_DIR / "ddl.sql"

    @field_validator("business_schemas")
    @classmethod
    def validate_business_schemas(cls, names: tuple[str, ...]) -> tuple[str, ...]:
        if not names or len(names) != len(set(names)):
            raise ValueError("Supply distinct business schema names")
        for name in names:
            if (
                not name.strip()
                or "\x00" in name
                or name in {"information_schema", "pet_chat"}
                or name.lower().startswith("pg_")
            ):
                raise ValueError("System and chat storage schemas are outside the business schemas")
        return names

    @field_validator("ddl_path")
    @classmethod
    def resolve_ddl_path(cls, path: Path) -> Path:
        return PROJECT_DIR / path


class RefreshSettings(CatalogSettings):
    database_url: SecretStr = Field(min_length=1)
    db_timeout: float = Field(default=10, gt=0, allow_inf_nan=False)
    pg_dump_binary: str = Field(default="pg_dump", min_length=1)
    schema_model: str = Field(default="pet-schema", min_length=1)


class Settings(RefreshSettings):
    api_key: SecretStr = Field(min_length=1)
    history_database_url: SecretStr | None = None
    chat_model: str = Field(default="pet-chat", min_length=1)
    stt_model: str = Field(default="pet-stt", min_length=1)
    readiness_timeout: float = Field(default=5, gt=0, allow_inf_nan=False)
    history_context_messages: int = Field(default=40, gt=0)
    sql_max_rows: int = Field(default=200, gt=0)


def litellm_client(settings: CatalogSettings) -> AsyncOpenAI:
    return AsyncOpenAI(
        base_url=str(settings.litellm_base_url),
        api_key=settings.litellm_api_key.get_secret_value(),
        timeout=settings.model_timeout,
        max_retries=0,
    )


def qdrant_http_client(settings: CatalogSettings) -> httpx.AsyncClient:
    headers = {}
    if settings.qdrant_api_key is not None:
        headers["api-key"] = settings.qdrant_api_key.get_secret_value()
    return httpx.AsyncClient(
        base_url=str(settings.qdrant_url),
        headers=headers,
        timeout=settings.qdrant_timeout,
    )
