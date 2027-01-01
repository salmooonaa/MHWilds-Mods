from contextlib import closing
import json
from pathlib import Path
import sqlite3
import tempfile
import unittest

from tools import compare_enums, report_symbols, search_dump


class EvidenceTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name) / "mock.hpp"

    def test_enum_list_rejects_truncation_and_duplicates(self):
        header = "namespace app::Probe {\n    enum Values {\n        A = -1,\n    };\n}\n"
        self.path.write_text(header, encoding="utf-8")
        self.assertEqual(compare_enums.parse_header(self.path), {"app.Probe.Values": (2, {"A": (-1, 3)})})
        for data in (header[:-3], header * 2, header.replace("A = -1,", "A = -1,\nA = 1,")):
            self.path.write_text(data, encoding="utf-8")
            with self.assertRaises(ValueError):
                compare_enums.parse_header(self.path)

    def test_signed_and_unsigned_are_separate(self):
        classify = compare_enums.classify
        self.assertEqual(classify(0, 0, "System.Byte"), "exact")
        self.assertEqual(classify(-1, 2**32 - 1, "System.Int32"), "signed")
        self.assertEqual(classify(-1, 2**32 - 1, "System.Int64"), "different")
        self.assertEqual(classify(-(2**63), 2**63, "System.UInt64"), "unsigned_bits")
        self.assertEqual(classify(1, True, "System.UInt32"), "no_integer")
        self.assertEqual(classify(-129, 127, "System.SByte"), "different")

    def make_db(self):
        source = Path(self.path.parent) / "mock.json"
        index = source.with_suffix(".db")
        method = {"id": 4, "function": "abcd", "returns": {"type": "System.Boolean"},
                  "params": [{"type": "System.Int32", "name": "", "modifier": "ByRef", "flags": "Out"}]}
        source.write_text(json.dumps({
            "via.Test": {"id": 1, "methods": {"Alias4": method}},
            "app.Test": {"id": 2, "methods": {"Run4": method, "Run5": {**method, "id": 5,
                         "function": "0", "params": []}}},
            "app.Probe.Values": {"id": 3, "parent": "System.Enum", "fields": {
                "value__": {"type": "System.Int32"},
                "A": {"type": "app.Probe.Values", "flags": "Static | Literal", "default": 2**32 - 1},
                "B": {"type": "app.Probe.Values", "flags": "Static | Literal", "default": 1},
            }},
        }), encoding="utf-8")
        search_dump.build(source, index)
        return sqlite3.connect(index)

    def test_missing_type_and_field_are_not_numeric_matches(self):
        local = {"app.Probe.Values": (2, {"A": (-1, 3), "C": (4, 4)}),
                 "via.Other": (8, {"X": (0, 9)})}
        with closing(self.make_db()) as db:
            rows = list(compare_enums.compare(db, local))
        self.assertCountEqual([row[2] for row in rows],
                              ["missing_type", "signed", "extra_field", "missing_field"])

    def test_overloads_shared_address_and_ref_modifier(self):
        with closing(self.make_db()) as db:
            group = report_symbols.select_rows(db, {"app.Test": {"methods": ["Run"]}})
            counts = report_symbols.address_counts(db, {"hp": group})
        self.assertEqual(counts, {0xabcd: 2})
        rendered = report_symbols.render("hp", group, counts, {"sha256": "mock"})
        for word in ("Run(System.Int32)", "Run()", "ByRef", "Out", "同址 2", "无有效入口",
                     "/app.Test/methods/Run4", "/app.Test/methods/Run5"):
            self.assertIn(word, rendered)

    def test_bad_selection_does_not_generate_a_silent_partial_report(self):
        with closing(self.make_db()) as db:
            for selection in ({"app.Absent": {}}, {"app.Test": {"methods": ["Run", "Run"]}},
                              {"app.Test": {"methods": ["Ru*"]}}, {"app.Test": {"unknown": []}}):
                with self.assertRaises(ValueError):
                    report_symbols.select_rows(db, selection)
            with self.assertRaises(ValueError):
                json.loads('{"a":1,"a":2}', object_pairs_hook=report_symbols.unique)
