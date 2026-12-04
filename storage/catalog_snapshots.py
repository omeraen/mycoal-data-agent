from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from dataclasses import dataclass
from hashlib import sha256
from math import ceil
from typing import Any

from psycopg import AsyncConnection, Error
from psycopg.types.json import Jsonb

from api.errors import ServiceError

_LOCK_KEY = int.from_bytes(sha256(b"app.schema_catalog_snapshots").digest()[:8], signed=True)
_CREATE_SNAPSHOTS = """
CREATE TABLE IF NOT EXISTS app.schema_catalog_snapshots (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalog_alias text NOT NULL,
    schema_hash bytea NOT NULL CHECK (octet_length(schema_hash) = 32),
    schema_ddl text NOT NULL,
    descriptions jsonb NOT NULL CHECK (jsonb_typeof(descriptions) = 'array'),
    embedding_model text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    qdrant_collection text UNIQUE,
    published_at timestamptz,
    CHECK (published_at IS NULL OR qdrant_collection IS NOT NULL)
)
"""


@dataclass(frozen=True)
class CatalogSnapshot:
    id: int
    schema_hash: bytes
    schema_ddl: str
    descriptions: list[dict[str, str]]
    embedding_model: str
    qdrant_collection: str | None


class CatalogSnapshots:
    def __init__(self, connection: AsyncConnection[Any], alias: str) -> None:
        self._connection = connection
        self._alias = alias

    async def latest(self) -> CatalogSnapshot | None:
        cursor = await self._connection.execute(
            """
            SELECT id, schema_hash, schema_ddl, descriptions, embedding_model, qdrant_collection
            FROM app.schema_catalog_snapshots
            WHERE catalog_alias = %s
            ORDER BY id DESC
            LIMIT 1
            """,
            (self._alias,),
        )
        row = await cursor.fetchone()
        return CatalogSnapshot(*row) if row is not None else None

    async def save(
        self, schema_hash: bytes, ddl: str, descriptions: list[dict[str, str]], model: str
    ) -> CatalogSnapshot:
        cursor = await self._connection.execute(
            """
            INSERT INTO app.schema_catalog_snapshots
                (catalog_alias, schema_hash, schema_ddl, descriptions, embedding_model)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
            """,
            (self._alias, schema_hash, ddl, Jsonb(descriptions), model),
        )
        row = await cursor.fetchone()
        assert row is not None
        return CatalogSnapshot(row[0], schema_hash, ddl, descriptions, model, None)

    async def save_collection(self, snapshot_id: int, name: str) -> None:
        await self._connection.execute(
            """
            UPDATE app.schema_catalog_snapshots
            SET qdrant_collection = %s, published_at = NULL
            WHERE id = %s
            """,
            (name, snapshot_id),
        )

    async def mark_published(self, snapshot_id: int) -> None:
        await self._connection.execute(
            """
            UPDATE app.schema_catalog_snapshots
            SET published_at = now()
            WHERE id = %s AND published_at IS NULL
            """,
            (snapshot_id,),
        )


@asynccontextmanager
async def locked_snapshots(dsn: str, alias: str, timeout: float) -> AsyncIterator[CatalogSnapshots]:
    try:
        async with await AsyncConnection.connect(dsn, autocommit=True, connect_timeout=max(2, ceil(timeout))) as conn:
            await conn.execute("SET search_path TO pg_catalog, pg_temp")
            await conn.execute("SELECT set_config('statement_timeout', %s, false)", (f"{ceil(timeout * 1000)}ms",))
            cursor = await conn.execute("SELECT pg_try_advisory_lock(%s)", (_LOCK_KEY,))
            if await cursor.fetchone() != (True,):
                raise RuntimeError("A schema catalog update is already running")

            cursor = await conn.execute("SELECT to_regnamespace('app'), to_regclass('app.schema_catalog_snapshots')")
            row = await cursor.fetchone()
            assert row is not None
            schema, table = row
            if schema is None:
                await conn.execute("CREATE SCHEMA IF NOT EXISTS app")
            if table is None:
                await conn.execute(_CREATE_SNAPSHOTS)
            yield CatalogSnapshots(conn, alias)
    except Error as exc:
        raise ServiceError(503, "storage_unavailable") from exc
