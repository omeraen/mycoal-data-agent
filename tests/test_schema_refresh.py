import unittest

from schema_refresh.catalog import _read_tables


class DumpRestrictionsTest(unittest.TestCase):
    def test_numeric_key_and_quoted_directive(self):
        ddl = r"""\restrict 31Bi3yts
CREATE TABLE public.organization (id bigint PRIMARY KEY);
COMMENT ON TABLE public.organization IS 'Организации
\restrict 91abc
\unrestrict 91abc
Конец примечания';
\unrestrict 31Bi3yts
"""
        tables = _read_tables(ddl, ("public",))
        organization = tables["public", "organization"]
        self.assertEqual(organization.columns, ("id",))
        self.assertEqual(organization.table_comment, "Организации\n\\restrict 91abc\n\\unrestrict 91abc\nКонец примечания")
