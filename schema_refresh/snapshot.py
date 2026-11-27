import asyncio
import os
from dataclasses import dataclass
from math import ceil
from typing import Any

from psycopg import AsyncConnection, sql
from psycopg.conninfo import conninfo_to_dict, make_conninfo
from psycopg.rows import dict_row

TableName = tuple[str, str]


@dataclass(frozen=True)
class SchemaSnapshot:
    ddl: str
    samples: dict[TableName, list[dict[str, Any]]]


async def _dump_schema(
    connection_params: dict[str, str],
    schemas: tuple[str, ...],
    snapshot_id: str,
    binary: str,
    timeout: float,
) -> str:
    env = os.environ.copy()
    dump_params = connection_params.copy()
    # Do not expose the PostgreSQL password in the command line.
    password = dump_params.pop("password", None)
    if password is not None:
        env["PGPASSWORD"] = password
    # A double-quoted pg_dump pattern matches one exact schema identifier.
    schema_patterns = [sql.Identifier(schema).as_string() for schema in schemas]
    command = [
        binary,
        "--schema-only",
        "--no-owner",
        "--no-privileges",
        "--no-password",
        "--strict-names",
        "--encoding=UTF8",
        f"--snapshot={snapshot_id}",
        f"--lock-wait-timeout={max(1, ceil(timeout * 1000))}ms",
        "--dbname",
        make_conninfo(**dump_params),
        *(f"--schema={pattern}" for pattern in schema_patterns),
    ]
    process = await asyncio.create_subprocess_exec(
        *command,
        env=env,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    try:
        stdout, stderr = await process.communicate()
    except (asyncio.CancelledError, Exception):
        if process.returncode is None:
            process.kill()
            await process.wait()
        raise
    if process.returncode:
        message = stderr.decode("utf-8", errors="replace").strip()
        raise RuntimeError(f"pg_dump failed ({process.returncode})\n{message}")
    return stdout.decode("utf-8")


async def take_snapshot(
    dsn: str, schemas: tuple[str, ...], *, binary: str, timeout: float
) -> SchemaSnapshot:
    connection_params = conninfo_to_dict(dsn)
    connection_params.setdefault("connect_timeout", str(max(2, ceil(timeout))))
    async with await AsyncConnection.connect(**connection_params) as conn:
        await conn.execute("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY")
        await conn.execute(
            "SELECT pg_catalog.set_config('statement_timeout', %s, true)",
            (str(max(1, ceil(timeout * 1000))),),
        )
        snapshot = await (await conn.execute("SELECT pg_catalog.pg_export_snapshot()")).fetchone()
        assert snapshot is not None
        ddl = await _dump_schema(connection_params, schemas, snapshot[0], binary, timeout)

        cursor = await conn.execute(
            """
            SELECT n.nspname, c.relname
            FROM pg_catalog.pg_class AS c
            JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
            WHERE n.nspname = ANY(%s) AND c.relkind IN ('r', 'p', 'f')
            ORDER BY n.nspname, c.relname
            """,
            (list(schemas),),
        )
        tables = await cursor.fetchall()
        samples = {}
        async with conn.cursor(row_factory=dict_row) as rows:
            for schema, table in tables:
                await rows.execute(
                    sql.SQL("SELECT * FROM {} LIMIT 5").format(sql.Identifier(schema, table))
                )
                samples[schema, table] = await rows.fetchall()
        return SchemaSnapshot(ddl, samples)
