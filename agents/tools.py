from __future__ import annotations

from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field

from pydantic import JsonValue
from pydantic_ai import RunContext

from storage.postgres import InputError, Lookup, PostgresStorage

SchemaSearch = Callable[[str], Awaitable[list[dict[str, str]]]]


@dataclass
class ChatTools:
    business: PostgresStorage
    search: SchemaSearch
    searched: bool = False
    lookups: list[Lookup] = field(default_factory=list)
    updated: bool = False


async def search_schema(ctx: RunContext[ChatTools], query: str) -> list[dict[str, str]]:
    """Find descriptions of business tables, fields, relationships and calculation rules.

    Args:
        query: A descriptive business search phrase derived from the employee's request.
    """
    matches = await ctx.deps.search(query)
    ctx.deps.searched = True
    return matches


async def read_sql(ctx: RunContext[ChatTools], sql: str, params: list[JsonValue]) -> dict[str, JsonValue]:
    """Run one PostgreSQL SELECT in a read-only transaction and return its columns and rows.

    Args:
        sql: SELECT with schema-qualified tables. Use $1, $2, and so on for parameter values.
        params: Values for the placeholders in order. Pass an empty array for queries without parameters.
    """
    if not ctx.deps.searched:
        return {"error": "Search the business schema before querying it."}
    try:
        result = await ctx.deps.business.read_sql(sql, params)
    except InputError as exc:
        return {"error": str(exc)}
    if result.lookup:
        ctx.deps.lookups.append(result.lookup)
    return {"columns": result.columns, "rows": result.rows, "truncated": result.truncated}


async def update_record(
    ctx: RunContext[ChatTools], table: str, id: JsonValue, changes: dict[str, JsonValue]
) -> dict[str, JsonValue]:
    """Change specified fields of one existing record after an explicit employee request and a lookup.

    Args:
        table: Schema-qualified name of the business table found by search_schema.
        id: Primary-key value from a single matching row, or a mapping of all composite key columns.
        changes: Exact writable column names and the new values the employee requested.
    """
    if ctx.deps.updated:
        return {"updated": False, "error": "One record was already updated in this turn."}
    if not ctx.deps.lookups:
        return {"updated": False, "error": "Find exactly one record and its primary key using read_sql first."}
    try:
        await ctx.deps.business.update_record(table, id, changes, lookups=ctx.deps.lookups)
    except InputError as exc:
        return {"updated": False, "error": str(exc)}
    ctx.deps.updated = True
    return {"updated": True}
