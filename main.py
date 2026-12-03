import asyncio
import logging
from collections.abc import Awaitable, Callable
from contextlib import AsyncExitStack, asynccontextmanager
from typing import TypeVar

from fastapi import FastAPI
from openai import AsyncOpenAI

from agents.chat import ChatService
from api import chat, health, sessions, stt
from api.auth import ApiKeyMiddleware
from api.errors import install_error_handlers
from audio import Transcriber
from config import Settings, litellm_client, qdrant_http_client
from embeddings import Embeddings
from storage.history import HistoryStore
from storage.postgres import PostgresStorage
from storage.qdrant import QdrantCatalog

logger = logging.getLogger(__name__)
T = TypeVar("T")


class Readiness:
    def __init__(
        self,
        settings: Settings,
        business: PostgresStorage,
        history: HistoryStore,
        catalog: QdrantCatalog,
        embeddings: Embeddings,
        client: AsyncOpenAI,
    ) -> None:
        self.settings = settings
        self.business = business
        self.history = history
        self.catalog = catalog
        self.embeddings = embeddings
        self.client = client

    async def _probe(self, name: str, check: Callable[[], Awaitable[T]]) -> tuple[bool, T | None]:
        try:
            async with asyncio.timeout(self.settings.readiness_timeout):
                return True, await check()
        except Exception as exc:  # noqa: BLE001 - each probe must report its own failure.
            logger.debug("Readiness probe %s failed (%s)", name, type(exc).__name__)
            return False, None

    async def _check_chat_model(self) -> None:
        response = await self.client.chat.completions.create(
            model=self.settings.chat_model,
            messages=[{"role": "user", "content": "Reply OK."}],
            max_completion_tokens=8,
        )
        if not response.choices:
            raise ValueError("Chat model returned no choices")

    async def __call__(self) -> dict[str, str]:
        published = asyncio.create_task(self._probe("qdrant", self.catalog.resolve))

        async def probe_embedding_model() -> tuple[bool, None]:
            _, collection = await published
            model = collection.model if collection else self.settings.embedding_model

            async def check() -> None:
                vectors = await self.embeddings.embed(["readiness probe"], model=model)
                if collection and len(vectors[0]) != collection.dimension:
                    raise ValueError("Embedding dimension differs from the published collection")

            return await self._probe("embedding model", check)

        business, history, qdrant, chat_model, embedding_model = await asyncio.gather(
            self._probe("business database", self.business.check),
            self._probe("history database", self.history.check),
            published,
            probe_embedding_model(),
            self._probe("chat model", self._check_chat_model),
        )
        return {
            "database": "ok" if business[0] and history[0] and qdrant[0] else "fail",
            "model": "ok" if chat_model[0] and embedding_model[0] else "fail",
        }


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings if settings is not None else Settings()

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        async with AsyncExitStack() as stack:
            client = await stack.enter_async_context(litellm_client(settings))
            qdrant_http = await stack.enter_async_context(qdrant_http_client(settings))
            embeddings = Embeddings(client, settings.embedding_model)
            catalog = QdrantCatalog(
                qdrant_http, embeddings, settings.qdrant_catalog_alias,
                search_limit=settings.schema_search_limit,
            )
            business = PostgresStorage(
                settings.business_database_url.get_secret_value(),
                settings.business_schemas,
                timeout=settings.db_timeout,
                max_rows=settings.sql_max_rows,
            )
            history_dsn = settings.history_database_url or settings.business_database_url
            history = HistoryStore(history_dsn.get_secret_value(), timeout=settings.db_timeout)
            stack.push_async_callback(business.close)
            stack.push_async_callback(history.close)
            await business.open()
            await history.open()

            app.state.chat = ChatService(
                client, settings.chat_model, business, history, catalog.search_schema,
                history_limit=settings.history_context_messages,
            )
            app.state.history = history
            app.state.transcriber = Transcriber(client, settings.stt_model)
            app.state.readiness = Readiness(settings, business, history, catalog, embeddings, client)
            yield

    app = FastAPI(title="PostgreSQL chat agent", version="1.0.0", lifespan=lifespan)
    install_error_handlers(app)
    app.add_middleware(ApiKeyMiddleware, api_key=settings.api_key.get_secret_value())
    for router in (chat.router, stt.router, sessions.router, health.router):
        app.include_router(router)
    return app
