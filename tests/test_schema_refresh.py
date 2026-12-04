import unittest

from schema_refresh.catalog import _read_tables, _schema_hash


class DumpRestrictionsTest(unittest.TestCase):
    def test_numeric_key_and_quoted_directive(self):
        ddl = r"""\restrict 31Bi3yts
CREATE TABLE public.warehouse (id bigint PRIMARY KEY);
COMMENT ON TABLE public.warehouse IS 'Склады
\restrict 91abc
\unrestrict 91abc
Конец примечания';
\unrestrict 31Bi3yts
"""
        tables = _read_tables(ddl, ("public",))
        warehouse = tables["public", "warehouse"]
        self.assertEqual(warehouse.columns, ("id",))
        self.assertEqual(warehouse.table_comment, "Склады\n\\restrict 91abc\n\\unrestrict 91abc\nКонец примечания")

    def test_fingerprint_ignores_dump_restriction_keys(self):
        ddl = "CREATE TABLE public.warehouse (id bigint PRIMARY KEY);"
        dump = "\\restrict 31Bi3yts\n" + ddl + "\n\\unrestrict 31Bi3yts\n"
        self.assertEqual(_schema_hash(dump), _schema_hash(ddl))
        self.assertNotEqual(_schema_hash(ddl.replace("bigint", "integer")), _schema_hash(ddl))
