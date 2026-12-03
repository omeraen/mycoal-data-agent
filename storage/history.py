from __future__ import annotations

import asyncio
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from dataclasses import dataclass
from datetime import UTC, datetime
from hashlib import sha256
from typing import Any, Literal, TypedDict, cast

from anyio import CancelScope
from psycopg import AsyncConnection, Error, errors

from api.errors import ServiceError
from storage.postgres import PostgresPool


class HistoryMessage(TypedDict):
    timestamp: datetime
    role: Literal["user", "assistant"]
    content: str


_CREATE_MESSAGES = """
CREATE TABLE IF NOT EXISTS app.chat_messages (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_key bytea NOT NULL,
    session bytea NOT NULL,
    timestamp timestamptz NOT NULL DEFAULT clock_timestamp(),
    role text NOT NULL CHECK (role IN ('user', 'assistant')),
    content bytea NOT NULL
)
"""
_CREATE_INDEX = """
CREATE INDEX IF NOT EXISTS chat_messages_session_time_idx
ON app.chat_messages (session_key, timestamp DESC, id DESC)
"""
_SELECT_MESSAGES = """
SELECT timestamp, role, content
FROM app.chat_messages
WHERE session_key = %s AND session = %s
ORDER BY timestamp DESC, id DESC
LIMIT %s
"""
_INSERT_MESSAGE = """
INSERT INTO app.chat_messages (session_key, session, role, content)
VALUES (%s, %s, %s, %s)
"""
_SCHEMA_LOCK = int.from_bytes(sha256(b"app.chat_messages").digest()[:8], signed=True)


def _session_values(session: str) -> tuple[bytes, bytes]:
    encoded = session.encode("utf-8", errors="surrogatepass")
    return sha256(encoded).digest(), encoded


@dataclass
class HistoryTurn:
    previous_messages: list[HistoryMessage]
    _connection: AsyncConnection[Any]
    _session: tuple[bytes, bytes]

    async def add_response(self, response: str) -> None:
        await self._connection.execute(
            _INSERT_MESSAGE, (*self._session, "assistant", response.encode("utf-8", errors="surrogatepass"))
        )


class HistoryStore(PostgresPool):
    def __init__(self, dsn: str, *, timeout: float) -> None:
        super().__init__(dsn, timeout=timeout, name="history-db")
        self._initialized = False
        self._initializing = asyncio.Lock()

    @staticmethod
    async def _table_exists(connection: AsyncConnection[Any]) -> bool:
        cursor = await connection.execute("SELECT to_regclass('app.chat_messages') IS NOT NULL")
        row = await cursor.fetchone()
        return bool(row and row[0])

    async def _initialize(self, connection: AsyncConnection[Any]) -> None:
        if self._initialized:
            return
        async with self._initializing:
            if self._initialized:
                return
            if not await self._table_exists(connection):
                async with connection.transaction():
                    await connection.execute("SELECT pg_advisory_xact_lock(%s)", (_SCHEMA_LOCK,))
                    if not await self._table_exists(connection):
                        cursor = await connection.execute("SELECT to_regnamespace('app') IS NOT NULL")
                        row = await cursor.fetchone()
                        if not row or not row[0]:
                            await connection.execute("CREATE SCHEMA IF NOT EXISTS app")
                        await connection.execute(_CREATE_MESSAGES)
                        await connection.execute(_CREATE_INDEX)
            self._initialized = True

    @asynccontextmanager
    async def _history_connection(self) -> AsyncIterator[AsyncConnection[Any]]:
        try:
            async with self._connection() as connection:
                await self._initialize(connection)
                yield connection
        except (errors.UndefinedTable, errors.InvalidSchemaName, errors.InsufficientPrivilege) as exc:
            self._initialized = False
            raise ServiceError(503, "storage_unavailable") from exc

    @asynccontextmanager
    async def _locked_session(self, session: tuple[bytes, bytes]) -> AsyncIterator[AsyncConnection[Any]]:
        # Session-level lock keeps conversations ordered across service workers without an open
        # database transaction while waiting for the model. Separate short statements commit promptly.
        high = int.from_bytes(session[0][:4], signed=True)
        low = int.from_bytes(session[0][4:8], signed=True)
        async with self._history_connection() as connection:
            try:
                await connection.execute("SELECT pg_advisory_lock(%s::int, %s::int)", (high, low))
            except BaseException:
                # A cancelled connection may have acquired the lock before returning a result.
                with CancelScope(shield=True):
                    await connection.close()
                raise
            try:
                yield connection
            finally:
                with CancelScope(shield=True):
                    try:
                        await connection.execute("SELECT pg_advisory_unlock(%s::int, %s::int)", (high, low))
                    except Error:
                        await connection.close()

    async def check(self) -> None:
        async with self._history_connection() as connection:
            await connection.execute("SELECT timestamp, role, content FROM app.chat_messages LIMIT 0")
            cursor = await connection.execute(
                "SELECT has_table_privilege('app.chat_messages', 'INSERT') "
                "AND has_table_privilege('app.chat_messages', 'DELETE')"
            )
            row = await cursor.fetchone()
            if not row or not row[0]:
                raise ServiceError(503, "storage_unavailable")

    @staticmethod
    async def _list_messages(
        connection: AsyncConnection[Any], session: tuple[bytes, bytes], limit: int
    ) -> list[HistoryMessage]:
        cursor = await connection.execute(_SELECT_MESSAGES, (*session, min(limit, 2**63 - 1)))
        rows = await cursor.fetchall()
        return [
            HistoryMessage(
                timestamp=timestamp.astimezone(UTC),
                role=cast(Literal["user", "assistant"], role),
                content=content.decode("utf-8", errors="surrogatepass"),
            )
            for timestamp, role, content in rows
        ]

    async def list_messages(self, session: str, limit: int) -> list[HistoryMessage]:
        async with self._history_connection() as connection:
            return await self._list_messages(connection, _session_values(session), limit)

    @asynccontextmanager
    async def turn(self, session: str, message: str, history_limit: int) -> AsyncIterator[HistoryTurn]:
        values = _session_values(session)
        async with self._locked_session(values) as connection:
            recent = await self._list_messages(connection, values, history_limit)
            await connection.execute(
                _INSERT_MESSAGE, (*values, "user", message.encode("utf-8", errors="surrogatepass"))
            )
            yield HistoryTurn(list(reversed(recent)), connection, values)

    async def delete_session(self, session: str) -> None:
        values = _session_values(session)
        async with self._locked_session(values) as connection:
            await connection.execute(
                "DELETE FROM app.chat_messages WHERE session_key = %s AND session = %s", values
            )
