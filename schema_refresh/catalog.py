from __future__ import annotations

import asyncio
import fcntl
import logging
import os
import re
from collections.abc import Iterator
from contextlib import contextmanager
from dataclasses import dataclass, field
from pathlib import Path
from stat import S_IMODE
from tempfile import NamedTemporaryFile
from typing import TYPE_CHECKING

from openai import AsyncOpenAI
from pglast import ast, parse_sql, scan, split
from pglast.enums import ObjectType
from pglast.parser import ParseError
from pglast.stream import RawStream, maybe_double_quote_name
from psycopg import sql

from api.errors import ServiceError
from schema_refresh.agent import SchemaDocumenter, TableDocumentation
from schema_refresh.snapshot import TableName, take_snapshot
from storage.qdrant import PublishedCatalog, QdrantCatalog

if TYPE_CHECKING:
    from config import CatalogSettings, RefreshSettings

logger = logging.getLogger(__name__)

_DEFAULT_SCHEMA = "public"
_GENERATED_PREFIX = "Описание по снимку:\n"
_LEGACY_TABLE = re.compile(r"^create table (?:([a-z_][\w$]*)\.)?([a-z_][\w$]*)\b", re.IGNORECASE | re.MULTILINE)
_LEGACY_COLUMN = re.compile(r"^ {4}([a-z_][\w$]*)[ \t]+\S", re.IGNORECASE | re.MULTILINE)
_TABLE_CONSTRAINT = {"constraint", "check", "primary", "foreign", "unique", "exclude", "like"}
_PSQL_RESTRICTION = re.compile(r"^(\\(?:un)?restrict[ \t]+)([A-Za-z0-9]+)([ \t\r]*)$", re.MULTILINE)


def _unique_notes(notes: list[str]) -> str:
    return "\n\n".join(dict.fromkeys(note.strip() for note in notes if note.strip()))


def _previous_notes(comment: str) -> str:
    if comment.startswith(_GENERATED_PREFIX):
        return ""
    return comment.partition("\n\n" + _GENERATED_PREFIX)[0].strip()


@dataclass
class _Table:
    name: TableName
    definition: str
    columns: tuple[str, ...]
    notes: list[str] = field(default_factory=list)
    column_notes: dict[str, list[str]] = field(default_factory=dict)
    table_comment: str = ""
    column_comments: dict[str, str] = field(default_factory=dict)
    related_ddl: list[str] = field(default_factory=list)
    type_names: set[TableName] = field(default_factory=set)
    foreign: bool = False

    @property
    def qualified_name(self) -> str:
        return ".".join(maybe_double_quote_name(part) for part in self.name)

    def describe(self) -> str:
        comments = _unique_notes([*self.notes, self.table_comment])
        fields = []
        for name in self.columns:
            explanation = _unique_notes(
                [*self.column_notes.get(name, []), self.column_comments.get(name, "")]
            )
            if explanation:
                fields.append(f"{maybe_double_quote_name(name)}: {explanation}")

        return "\n\n".join(
            section
            for section in [
                f"Таблица {self.qualified_name}",
                comments,
                "\n".join(fields),
                self.definition,
                *self.related_ddl,
            ]
            if section
        )

    def preserve_notes_from(self, previous: _Table) -> None:
        self.notes = [*previous.notes, *self.notes]
        self.table_comment = _unique_notes(
            [_previous_notes(previous.table_comment), self.table_comment]
        )
        for name in self.columns:
            self.column_notes[name] = [
                *previous.column_notes.get(name, []),
                *self.column_notes.get(name, []),
            ]
            self.column_comments[name] = _unique_notes(
                [
                    _previous_notes(previous.column_comments.get(name, "")),
                    self.column_comments.get(name, ""),
                ]
            )


def _table_name(relation: ast.RangeVar) -> TableName:
    return relation.schemaname or _DEFAULT_SCHEMA, relation.relname


def _qualified_pair(parts: tuple[str, ...]) -> TableName:
    if len(parts) >= 2:
        return parts[-2], parts[-1]
    return _DEFAULT_SCHEMA, parts[0]


def _source_for_parser(ddl: str) -> str:
    if _PSQL_RESTRICTION.search(ddl) is None:
        return ddl
    # Mask psql keys for the SQL lexer, which could read a digit-led key as a
    # malformed number. Equal-length replacements preserve token locations.
    masked = _PSQL_RESTRICTION.sub(lambda match: match[1] + "x" * len(match[2]) + match[3], ddl)
    commands = {token.start for token in scan(masked) if token.name == "ASCII_92"}
    return _PSQL_RESTRICTION.sub(lambda match: "" if match.start() in commands else match[0], ddl)


def _statements(
    ddl: str, *, legacy: bool
) -> Iterator[tuple[str, ast.Node | None]]:
    source = _source_for_parser(ddl)
    try:
        fragments = split(source)
    except ParseError:
        if not legacy:
            raise
        fragments = split(source, with_parser=False)
    for fragment in fragments:
        try:
            nodes = parse_sql(fragment)
        except ParseError:
            if not legacy:
                raise
            yield fragment, None
        else:
            if nodes:
                yield fragment, nodes[0].stmt


def _read_inline_notes(
    table: _Table, fragment: str, locations: list[tuple[int, str | None]]
) -> None:
    nodes = iter(locations)
    next_node = next(nodes, None)
    active_column = None
    after_create = False
    for token in scan(fragment):
        if token.name == "CREATE":
            after_create = True
        if not after_create or token.name not in ("SQL_COMMENT", "C_COMMENT"):
            continue
        while next_node is not None and next_node[0] < token.start:
            active_column = next_node[1]
            next_node = next(nodes, None)
        raw = fragment[token.start : token.end + 1]
        note = (raw[2:] if token.name == "SQL_COMMENT" else raw[2:-2]).strip()
        if note:
            if active_column is None:
                table.notes.append(note)
            else:
                table.column_notes.setdefault(active_column, []).append(note)


def _parse_create(node: ast.CreateStmt | ast.CreateForeignTableStmt, fragment: str) -> _Table:
    foreign = isinstance(node, ast.CreateForeignTableStmt)
    create = node.base if foreign else node
    columns = [entry for entry in create.tableElts or () if isinstance(entry, ast.ColumnDef)]
    table = _Table(
        name=_table_name(create.relation),
        definition=RawStream()(node) + ";",
        columns=tuple(entry.colname for entry in columns),
        type_names={
            _qualified_pair(tuple(name.sval for name in entry.typeName.names))
            for entry in columns
            if entry.typeName is not None and entry.typeName.names
        },
        foreign=foreign,
    )
    locations = [
        (entry.location, entry.colname if isinstance(entry, ast.ColumnDef) else None)
        for entry in create.tableElts or ()
        if hasattr(entry, "location")
    ]
    _read_inline_notes(table, fragment, sorted(locations, key=lambda pair: pair[0]))
    return table


def _parse_legacy(fragment: str) -> _Table:
    match = _LEGACY_TABLE.search(fragment)
    if match is None:
        raise ValueError("Could not interpret a statement in the supplied catalog DDL")
    schema, name = match.groups()
    locations = [
        (entry.start(1), entry[1].lower())
        for entry in _LEGACY_COLUMN.finditer(fragment, match.end())
        if entry[1].lower() not in _TABLE_CONSTRAINT
    ]
    # The supplied legacy DDL has missing commas in a few definitions. Keep
    # those definitions as documentation with their constraints and comments.
    table = _Table(
        (schema.lower() if schema else _DEFAULT_SCHEMA, name.lower()),
        fragment.strip() + ";",
        tuple(column for _, column in locations),
    )
    _read_inline_notes(table, fragment, locations)
    return table


def _read_tables(
    ddl: str, schemas: tuple[str, ...], *, legacy: bool = False
) -> dict[TableName, _Table]:
    statements = list(_statements(ddl, legacy=legacy))
    tables = {}
    for fragment, node in statements:
        if isinstance(node, (ast.CreateStmt, ast.CreateForeignTableStmt)):
            table = _parse_create(node, fragment)
        elif node is None:
            table = _parse_legacy(fragment)
        else:
            continue
        if table.name[0] in schemas:
            tables[table.name] = table

    for _, node in statements:
        if isinstance(node, ast.CommentStmt) and node.objtype in (
            ObjectType.OBJECT_TABLE,
            ObjectType.OBJECT_FOREIGN_TABLE,
            ObjectType.OBJECT_COLUMN,
        ):
            parts = tuple(name.sval for name in node.object)
            if node.objtype == ObjectType.OBJECT_COLUMN:
                if table := tables.get(_qualified_pair(parts[:-1])):
                    table.column_comments[parts[-1]] = node.comment or ""
            else:
                if table := tables.get(_qualified_pair(parts)):
                    table.table_comment = node.comment or ""
        elif isinstance(node, ast.AlterTableStmt) or (isinstance(node, ast.IndexStmt) and node.unique):
            if table := tables.get(_table_name(node.relation)):
                table.related_ddl.append(RawStream()(node) + ";")
        elif isinstance(node, ast.CreateEnumStmt):
            type_name = _qualified_pair(tuple(name.sval for name in node.typeName))
            for table in tables.values():
                if type_name in table.type_names:
                    table.related_ddl.append(RawStream()(node) + ";")
    return tables


def _descriptions(tables: dict[TableName, _Table]) -> list[dict[str, str]]:
    return [
        {"table": table.qualified_name, "description": table.describe()}
        for table in tables.values()
    ]


def _comment_sql(table: _Table, docs: TableDocumentation) -> list[str]:
    table_kind = sql.SQL("FOREIGN TABLE" if table.foreign else "TABLE")
    comment = _unique_notes(
        [*table.notes, table.table_comment, _GENERATED_PREFIX + docs.description]
    )
    statements = [
        sql.SQL("COMMENT ON {} {} IS {};").format(
            table_kind, sql.Identifier(*table.name), sql.Literal(comment)
        ).as_string()
    ]
    for column in docs.columns:
        comment = _unique_notes(
            [
                *table.column_notes.get(column.name, []),
                table.column_comments.get(column.name, ""),
                _GENERATED_PREFIX + column.description,
            ]
        )
        statements.append(
            sql.SQL("COMMENT ON COLUMN {} IS {};").format(
                sql.Identifier(*table.name, column.name), sql.Literal(comment)
            ).as_string()
        )
    return statements


@contextmanager
def _catalog_lock(path: Path) -> Iterator[None]:
    lock_path = path.with_name(path.name + ".lock")
    with lock_path.open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError as exc:
            raise RuntimeError(f"A catalog update is already using {path}") from exc
        yield


def _stage_ddl(path: Path, ddl: str) -> Path:
    staged = None
    try:
        with NamedTemporaryFile(
            mode="w", encoding="utf-8", dir=path.parent, prefix=f".{path.name}.", delete=False
        ) as temp:
            staged = Path(temp.name)
            if path.exists():
                os.fchmod(temp.fileno(), S_IMODE(path.stat().st_mode))
            temp.write(ddl)
            temp.flush()
            os.fsync(temp.fileno())
    except OSError:
        if staged is not None:
            staged.unlink(missing_ok=True)
        raise
    return staged


async def _publish_ddl(
    catalog: QdrantCatalog, collection: PublishedCatalog, staged: Path, path: Path
) -> None:
    previous = await catalog.switch_alias(collection.name)
    try:
        staged.replace(path)
    except OSError:
        try:
            await catalog.switch_alias(previous)
        except ServiceError:
            logger.exception("Could not restore the Qdrant alias after a DDL write failure")
        raise


async def bootstrap_catalog(
    settings: CatalogSettings, catalog: QdrantCatalog, *, if_missing: bool = False
) -> PublishedCatalog:
    path = settings.ddl_path.resolve()
    with _catalog_lock(path):
        if if_missing:
            published = await catalog.find_published()
            if published is not None and published.model == settings.embedding_model:
                return published
        ddl = path.read_text(encoding="utf-8")
        tables = _read_tables(ddl, settings.business_schemas, legacy=True)
        collection = await catalog.build_collection(_descriptions(tables))
        await catalog.switch_alias(collection.name)
    return collection


async def refresh_catalog(
    settings: RefreshSettings, catalog: QdrantCatalog, client: AsyncOpenAI
) -> PublishedCatalog:
    path = settings.ddl_path.resolve()
    with _catalog_lock(path):
        previous_ddl = path.read_text(encoding="utf-8") if path.exists() else ""
        previous = _read_tables(previous_ddl, settings.business_schemas, legacy=True)
        snapshot = await take_snapshot(
            settings.business_database_url.get_secret_value(),
            settings.business_schemas,
            binary=settings.pg_dump_binary,
            timeout=settings.db_timeout,
        )
        tables = _read_tables(snapshot.ddl, settings.business_schemas)

        documenter = SchemaDocumenter(client, settings.schema_model)
        comments = []
        for name, table in tables.items():
            if name in previous:
                table.preserve_notes_from(previous[name])
            docs = await documenter.describe(
                table.qualified_name, table.describe(), table.columns, snapshot.samples.get(name, [])
            )
            comments.extend(_comment_sql(table, docs))

        ddl = snapshot.ddl.rstrip() + "\n\n" + "\n".join(comments) + "\n"
        candidate = _read_tables(ddl, settings.business_schemas)
        staged = _stage_ddl(path, ddl)
        try:
            collection = await catalog.build_collection(_descriptions(candidate))
            publication = asyncio.create_task(_publish_ddl(catalog, collection, staged, path))
            try:
                await asyncio.shield(publication)
            except asyncio.CancelledError:
                # Finish both publication steps before releasing the file lock.
                await publication
                raise
        finally:
            staged.unlink(missing_ok=True)
        return collection
