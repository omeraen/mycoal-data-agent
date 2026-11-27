from __future__ import annotations

import math
import re
from collections.abc import AsyncIterator, Sequence
from contextlib import asynccontextmanager
from dataclasses import dataclass
from typing import Any

from pglast import ast, parse_sql
from pglast.parser import ParseError
from psycopg import (
    AsyncConnection,
    AsyncRawServerCursor,
    DataError,
    OperationalError,
    ProgrammingError,
    errors,
    sql,
)
from psycopg.rows import dict_row
from psycopg.types.json import Json, Jsonb
from psycopg_pool import AsyncConnectionPool, PoolClosed, PoolTimeout, TooManyRequests
from pydantic import JsonValue
from pydantic_core import to_jsonable_python

from api.errors import ServiceError


class InputError(ValueError):
    """An invalid SQL request or field value that the agent can explain or correct."""


class PostgresPool:
    def __init__(self, dsn: str, *, timeout: float, name: str) -> None:
        self._statement_timeout = f"{max(1, min(int(timeout * 1000), 2**31 - 1))}ms"
        self._pool = AsyncConnectionPool(
            dsn,
            name=name,
            open=False,
            min_size=0,
            max_size=10,
            timeout=timeout,
            kwargs={"autocommit": True},
            configure=self._configure,
            check=AsyncConnectionPool.check_connection,
        )

    async def _configure(self, connection: AsyncConnection[Any]) -> None:
        await connection.execute("SET search_path TO pg_catalog, pg_temp")
        await connection.execute("SET standard_conforming_strings TO ON")
        await connection.execute("SET TIME ZONE 'UTC'")
        await connection.execute(
            "SELECT pg_catalog.set_config('statement_timeout', %s, false)",
            (self._statement_timeout,),
        )

    async def open(self) -> None:
        await self._pool.open(wait=False)

    async def close(self) -> None:
        await self._pool.close()

    @asynccontextmanager
    async def _connection(self) -> AsyncIterator[AsyncConnection[Any]]:
        try:
            async with self._pool.connection() as connection:
                yield connection
        except (PoolTimeout, PoolClosed, TooManyRequests, OperationalError) as exc:
            raise ServiceError(503, "storage_unavailable") from exc


_ANALYTIC_FUNCTIONS = frozenset(
    """
    abs age array_agg array_append array_cat array_length array_position array_remove
    avg bit_and bit_or bool_and bool_or btrim cardinality ceil ceiling char_length
    chr concat concat_ws corr count covar_pop covar_samp cume_dist current_date
    date_bin date_part date_trunc decode degrees dense_rank exp extract first_value
    floor format generate_series initcap json_agg json_array_elements json_array_length
    json_build_array json_build_object json_each json_each_text json_object_agg
    jsonb_agg jsonb_array_elements jsonb_array_length jsonb_build_array jsonb_build_object
    jsonb_each jsonb_each_text jsonb_object_agg jsonb_typeof lag last_value lead left
    length ln log lower lpad ltrim make_date make_interval make_time make_timestamp
    max min mod normalize now nth_value ntile octet_length percent_rank percentile_cont
    percentile_disc position power rank regexp_count regexp_match regexp_matches
    regexp_replace regexp_split_to_array regexp_split_to_table replace right round row_number
    rpad rtrim sign split_part sqrt stddev stddev_pop stddev_samp string_agg
    string_to_array strpos substr substring sum timezone to_char to_date to_json to_jsonb
    to_number to_timestamp translate trunc unnest upper var_pop var_samp variance
    width_bucket
    """.split()  # noqa: SIM905 - group SQL names to keep the list scannable.
)

_ANALYTIC_TYPES = frozenset(
    """
    bool boolean box bpchar bytea char cidr date decimal float4 float8 inet
    int2 int4 int8 interval json jsonb macaddr macaddr8 money name numeric oid
    text time timestamp timestamptz timetz uuid varbit varchar
    """.split()  # noqa: SIM905 - group SQL names to keep the list scannable.
)


def _builtin_name(parts: tuple[ast.String, ...] | None) -> str:
    if parts and (len(parts) == 1 or (len(parts) == 2 and parts[0].sval == "pg_catalog")):
        return parts[-1].sval
    raise InputError("Only PostgreSQL built-in SQL functions, types and operators are supported.")


def _validate_read(
    query: str, schemas: frozenset[str], parameter_count: int
) -> ast.SelectStmt:
    if "\x00" in query:
        raise InputError("The SQL is not valid PostgreSQL syntax.")
    try:
        statements = parse_sql(query)
    except (ParseError, UnicodeError, ValueError) as exc:
        raise InputError("The SQL is not valid PostgreSQL syntax.") from exc
    if len(statements) != 1 or not isinstance(statements[0].stmt, ast.SelectStmt):
        raise InputError("Provide exactly one SELECT statement.")

    references: set[int] = set()

    def validate(node: Any, visible_ctes: frozenset[str]) -> None:
        if isinstance(node, tuple):
            for item in node:
                validate(item, visible_ctes)
            return
        if not isinstance(node, ast.Node):
            return

        if isinstance(node, ast.SelectStmt):
            if node.intoClause or node.lockingClause:
                raise InputError("SELECT must read data without creating or locking records.")
            if node.withClause:
                ctes = node.withClause.ctes
                if node.withClause.recursive:
                    visible_ctes = visible_ctes.union(cte.ctename for cte in ctes)
                for cte in ctes:
                    if not isinstance(cte.ctequery, ast.SelectStmt):
                        raise InputError("Common table expressions must also be SELECT queries.")
                    validate(cte, visible_ctes)
                    visible_ctes = visible_ctes.union((cte.ctename,))
        elif isinstance(node, ast.RangeVar):
            permitted = node.schemaname in schemas if node.schemaname else node.relname in visible_ctes
            if node.catalogname or not permitted:
                raise InputError("Use schema-qualified tables from the permitted business schemas.")
        elif isinstance(node, ast.FuncCall):
            if _builtin_name(node.funcname) not in _ANALYTIC_FUNCTIONS:
                raise InputError("The SQL function is not supported for business queries.")
        elif isinstance(node, ast.TypeName):
            if node.pct_type or _builtin_name(node.names) not in _ANALYTIC_TYPES:
                raise InputError("Use a built-in scalar or array type in SQL type casts.")
        elif isinstance(node, ast.A_Expr) and node.name:
            _builtin_name(node.name)
        elif isinstance(node, ast.SortBy) and node.useOp:
            _builtin_name(node.useOp)
        elif isinstance(node, ast.RangeTableSample):
            if _builtin_name(node.method) not in {"bernoulli", "system"}:
                raise InputError("Use a built-in TABLESAMPLE method.")
        elif isinstance(node, ast.ParamRef):
            references.add(node.number)

        for name in node:
            if name != "withClause":
                validate(getattr(node, name), visible_ctes)

    statement = statements[0].stmt
    try:
        validate(statement, frozenset())
    except RecursionError as exc:
        raise InputError("The SQL statement is too deeply nested.") from exc
    if references != set(range(1, parameter_count + 1)):
        raise InputError("Provide one value for each parameter, using $1, $2, and so on.")
    return statement


def _json_value(value: Any) -> JsonValue:
    return to_jsonable_python(value, fallback=str, bytes_mode="base64", inf_nan_mode="strings")


def _sql_value(value: JsonValue, pg_type: str | None = None) -> Any:
    if isinstance(value, str) and "\x00" in value:
        raise InputError("PostgreSQL text fields cannot contain a null character.")
    if isinstance(value, float) and not math.isfinite(value):
        raise InputError("Use a finite number.")
    if value is not None and pg_type in {"json", "jsonb"}:
        return Json(value) if pg_type == "json" else Jsonb(value)
    if isinstance(value, dict):
        if pg_type is not None:
            raise InputError("A JSON object requires a JSON column.")
        return Jsonb(value)
    if isinstance(value, list):
        return [_sql_value(item) for item in value]
    return value


KeySource = tuple[int, int]
Lookup = dict[KeySource, JsonValue]


@dataclass
class ReadResult:
    columns: list[str]
    rows: list[list[JsonValue]]
    truncated: bool
    lookup: Lookup


@dataclass
class Column:
    name: str
    number: int
    pg_type: str
    required: bool
    generated: bool
    key_position: int | None
    can_update: bool


_COLUMNS = """
SELECT c.oid AS relation_oid, c.relkind = 'p' AS partitioned,
       a.attnum AS number, a.attname AS name,
       COALESCE(base.typname, t.typname) AS pg_type, a.attnotnull AS required,
       (a.attgenerated <> '' OR a.attidentity <> '') AS generated,
       array_position(pk.conkey, a.attnum) AS key_position,
       has_column_privilege(c.oid, a.attnum, 'UPDATE') AS can_update
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
JOIN pg_attribute AS a ON a.attrelid = c.oid
JOIN pg_type AS t ON t.oid = a.atttypid
LEFT JOIN pg_type AS base ON base.oid = t.typbasetype
LEFT JOIN pg_constraint AS pk ON pk.conrelid = c.oid AND pk.contype = 'p'
WHERE n.nspname = %s AND c.relname = %s AND c.relkind IN ('r', 'p')
      AND has_schema_privilege(n.oid, 'USAGE')
      AND a.attnum > 0 AND NOT a.attisdropped
"""

_IDENTIFIER = re.compile(r'(?:"(?:[^"]|"")+"|[^.\s"\x00]+)')


def _split_table(table: str, schemas: frozenset[str]) -> tuple[str, str]:
    # Qdrant names are plain schema.table. Also accept SQL-quoted identifiers.
    parts = _IDENTIFIER.findall(table)
    if len(parts) != 2 or f"{parts[0]}.{parts[1]}" != table:
        raise InputError("Specify the table by its schema-qualified name.")
    schema, name = (
        part[1:-1].replace('""', '"') if part.startswith('"') else part for part in parts
    )
    if schema not in schemas:
        raise InputError("The table must belong to a permitted business schema.")
    return schema, name


def _key_values(key: JsonValue, columns: list[Column]) -> list[JsonValue]:
    if isinstance(key, dict):
        if key.keys() != {column.name for column in columns}:
            raise InputError("Provide exactly the columns of the primary key.")
        values = [key[column.name] for column in columns]
    elif len(columns) == 1:
        values = [key]
    else:
        raise InputError("Provide a mapping of all composite primary-key columns.")
    if any(value is None for value in values):
        raise InputError("A primary-key value is required for each key column.")
    return values


class PostgresStorage(PostgresPool):
    def __init__(
        self,
        dsn: str,
        business_schemas: tuple[str, ...],
        *,
        timeout: float,
        max_rows: int,
    ) -> None:
        super().__init__(dsn, timeout=timeout, name="pet-business")
        self._schemas = frozenset(business_schemas)
        self._max_rows = max_rows

    async def check(self) -> None:
        async with self._connection() as connection:
            await connection.execute("SELECT 1")

    async def read_sql(self, query: str, params: list[JsonValue]) -> ReadResult:
        statement = _validate_read(query, self._schemas, len(params))
        values = [_sql_value(value) for value in params]
        async with self._connection() as connection:
            try:
                async with connection.transaction():
                    await connection.execute("SET TRANSACTION READ ONLY")
                    async with AsyncRawServerCursor(connection, "pet_select") as cursor:
                        await cursor.execute(query, values or None)
                        columns = [column.name for column in cursor.description or ()]
                        records = await cursor.fetchmany(self._max_rows + 1)
                        rows = [[_json_value(value) for value in row] for row in records[: self._max_rows]]
                        lookup = {}
                        if len(records) == 1 and statement.limitCount is None and not statement.limitOffset:
                            pg_result = cursor.pgresult
                            if pg_result is not None:
                                for index, value in enumerate(rows[0]):
                                    table_oid = pg_result.ftable(index)
                                    if table_oid:
                                        lookup[(table_oid, pg_result.ftablecol(index))] = value
                        return ReadResult(columns, rows, len(records) > self._max_rows, lookup)
            except errors.InsufficientPrivilege as exc:
                raise InputError("The database account cannot read the requested data.") from exc
            except (ProgrammingError, DataError, errors.ReadOnlySqlTransaction) as exc:
                detail = exc.diag.message_primary or "The query or a parameter is invalid."
                raise InputError(detail) from exc

    async def update_record(
        self,
        table: str,
        key: JsonValue,
        changes: dict[str, JsonValue],
        *,
        lookups: Sequence[Lookup] | None = None,
    ) -> None:
        schema, name = _split_table(table, self._schemas)
        if not changes:
            raise InputError("Provide at least one field to change.")
        async with self._connection() as connection:
            try:
                async with connection.transaction(), connection.cursor(row_factory=dict_row) as cursor:
                    await cursor.execute(_COLUMNS, (schema, name))
                    rows = await cursor.fetchall()
                    if not rows:
                        raise InputError("The requested business table is unavailable.")
                    relation_oid = rows[0]["relation_oid"]
                    columns = {}
                    for row in rows:
                        column = Column(
                            row["name"], row["number"], row["pg_type"], row["required"],
                            row["generated"], row["key_position"], row["can_update"],
                        )
                        columns[column.name] = column
                    primary_key = sorted(
                        (column for column in columns.values() if column.key_position is not None),
                        key=lambda column: column.key_position,
                    )
                    if not primary_key:
                        raise InputError("This table has no primary key for selecting one record.")
                    keys = _key_values(key, primary_key)
                    if lookups is not None and not any(
                        all(
                            (relation_oid, column.number) in lookup
                            and type(lookup[(relation_oid, column.number)]) is type(value)
                            and lookup[(relation_oid, column.number)] == value
                            for column, value in zip(primary_key, keys)
                        )
                        for lookup in lookups
                    ):
                        raise InputError(
                            "Find one matching record first. Select its primary-key columns "
                            "without a row limit or offset."
                        )

                    arguments = []
                    for field, value in changes.items():
                        column = columns.get(field)
                        if column is None:
                            raise InputError(f"The field {field!r} does not exist in the selected table.")
                        if column.key_position is not None or column.generated or not column.can_update:
                            raise InputError(f"The field {field!r} is not writable.")
                        if column.required and value is None:
                            raise InputError(f"The field {field!r} requires a value.")
                        arguments.append(_sql_value(value, column.pg_type))
                    arguments.extend(_sql_value(value, column.pg_type) for column, value in zip(primary_key, keys))

                    assignment = sql.SQL(", ").join(
                        sql.SQL("{} = %s").format(sql.Identifier(field)) for field in changes
                    )
                    predicate = sql.SQL(" AND ").join(
                        sql.SQL("{} = %s").format(sql.Identifier(column.name)) for column in primary_key
                    )
                    target = sql.Identifier(schema, name)
                    only = sql.SQL("") if rows[0]["partitioned"] else sql.SQL("ONLY ")
                    await cursor.execute(
                        sql.SQL("UPDATE {}{} SET {} WHERE {}").format(only, target, assignment, predicate),
                        arguments,
                    )
                    if cursor.rowcount != 1:
                        raise ServiceError(409, "write_conflict")
            except (
                errors.UniqueViolation,
                errors.ExclusionViolation,
                errors.SerializationFailure,
                errors.DeadlockDetected,
                errors.LockNotAvailable,
            ) as exc:
                raise ServiceError(409, "write_conflict") from exc
            except errors.NotNullViolation as exc:
                raise InputError(f"The field {exc.diag.column_name!r} requires a value.") from exc
            except errors.CheckViolation as exc:
                raise InputError(f"The value violates the constraint {exc.diag.constraint_name!r}.") from exc
            except errors.ForeignKeyViolation as exc:
                raise InputError(
                    "The value must reference a valid record and preserve existing relationships."
                ) from exc
            except errors.InsufficientPrivilege as exc:
                raise InputError("The database account cannot make this change.") from exc
            except (DataError, errors.DatatypeMismatch, errors.UndefinedFunction) as exc:
                detail = exc.diag.message_primary or "A field value has the wrong format for its column."
                raise InputError(detail) from exc
            except (errors.UndefinedTable, errors.UndefinedColumn) as exc:
                raise ServiceError(409, "write_conflict") from exc
