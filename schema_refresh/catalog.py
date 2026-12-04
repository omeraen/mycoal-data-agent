from __future__ import annotations

import re
from collections.abc import Iterator
from dataclasses import dataclass, field
from hashlib import sha256
from typing import TYPE_CHECKING

from openai import AsyncOpenAI
from pglast import ast, parse_sql, scan, split
from pglast.enums import ObjectType
from pglast.parser import ParseError
from pglast.stream import RawStream, maybe_double_quote_name
from psycopg import sql

from schema_refresh.agent import SchemaDocumenter, TableDocumentation
from schema_refresh.snapshot import TableName, take_snapshot
from storage.catalog_snapshots import CatalogSnapshot, CatalogSnapshots
from storage.qdrant import PublishedCatalog, QdrantCatalog

if TYPE_CHECKING:
    from config import CatalogSettings, RefreshSettings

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


def _schema_hash(ddl: str) -> bytes:
    statements = (
        RawStream()(statement)
        for _, statement in _statements(ddl, legacy=False)
        if statement is not None and not isinstance(statement, ast.VariableSetStmt)
    )
    return sha256("\n".join(statements).encode("utf-8")).digest()


async def _publish_snapshot(
    snapshots: CatalogSnapshots, catalog: QdrantCatalog, snapshot: CatalogSnapshot, model: str
) -> PublishedCatalog:
    if snapshot.embedding_model != model:
        snapshot = await snapshots.save(snapshot.schema_hash, snapshot.schema_ddl, snapshot.descriptions, model)
    collection = await catalog.find_collection(snapshot.qdrant_collection) if snapshot.qdrant_collection else None
    if collection is None or collection.model != model:
        collection = await catalog.build_collection(snapshot.descriptions)
        await snapshots.save_collection(snapshot.id, collection.name)
    await catalog.switch_alias(collection.name)
    await snapshots.mark_published(snapshot.id)
    return collection


async def bootstrap_catalog(
    settings: CatalogSettings, catalog: QdrantCatalog, snapshots: CatalogSnapshots, *, if_missing: bool = False
) -> PublishedCatalog:
    snapshot = await snapshots.latest() if if_missing else None
    if snapshot is None:
        ddl = settings.ddl_path.read_text(encoding="utf-8")
        tables = _read_tables(ddl, settings.business_schemas, legacy=True)
        schema_hash = sha256(b"seed\0" + ddl.encode("utf-8")).digest()
        snapshot = await snapshots.save(schema_hash, ddl, _descriptions(tables), settings.embedding_model)
    return await _publish_snapshot(snapshots, catalog, snapshot, settings.embedding_model)


async def refresh_catalog(
    settings: RefreshSettings, catalog: QdrantCatalog, client: AsyncOpenAI, snapshots: CatalogSnapshots
) -> PublishedCatalog:
    previous = await snapshots.latest()
    snapshot = await take_snapshot(
        settings.business_database_url.get_secret_value(),
        settings.business_schemas,
        binary=settings.pg_dump_binary,
        timeout=settings.db_timeout,
    )
    schema_hash = _schema_hash(snapshot.ddl)
    if previous is not None and previous.schema_hash == schema_hash:
        return await _publish_snapshot(snapshots, catalog, previous, settings.embedding_model)

    previous_ddl = previous.schema_ddl if previous is not None else ""
    if previous is None and settings.ddl_path.is_file():
        previous_ddl = settings.ddl_path.read_text(encoding="utf-8")
    previous_tables = _read_tables(previous_ddl, settings.business_schemas, legacy=True)
    tables = _read_tables(snapshot.ddl, settings.business_schemas)

    documenter = SchemaDocumenter(client, settings.schema_model)
    comments = []
    for name, table in tables.items():
        if name in previous_tables:
            table.preserve_notes_from(previous_tables[name])
        docs = await documenter.describe(
            table.qualified_name, table.describe(), table.columns, snapshot.samples.get(name, [])
        )
        comments.extend(_comment_sql(table, docs))

    ddl = snapshot.ddl.rstrip() + "\n\n" + "\n".join(comments) + "\n"
    candidate = _read_tables(ddl, settings.business_schemas)
    saved = await snapshots.save(schema_hash, ddl, _descriptions(candidate), settings.embedding_model)
    return await _publish_snapshot(snapshots, catalog, saved, settings.embedding_model)
