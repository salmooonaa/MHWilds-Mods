"""All records below are synthetic and must never be used as game symbols."""

from contextlib import closing
import json
import os
from pathlib import Path
import sqlite3
import tempfile
import unittest
from unittest.mock import patch

import ijson

from tools import search_dump as dump


def fixture():
    return {
        "": {"id": 0},
        "via.Mock": {"id": 1},
        "app.测试/Mock~": {
            "id": 2, "parent": "via.Mock",
            "methods": {
                "Read201": {"id": 1, "returns": {"type": "System.Void"}, "function": "12a"},
                "Read202": {
                    "id": 2, "returns": {"type": "System.Int32"}, "function": "14b",
                    "params": [{"type": "via.Mock", "name": "obj", "modifier": "ByRef"},
                               {"type": "System.String", "name": "text", "flags": "In"}],
                },
                "Read203": {"id": 3, "params": [None], "returns": {"type": "via.Mock"}},
                "Read204": {"id": 4, "returns": {"type": "System.Void"}, "params": []},
                "BadKey": {"id": 5, "returns": {"type": "System.Int32"}},
            },
            "reflection_methods": {"Read20": {"params": None, "returns": "via.Mock"}},
            "properties": {"Hello": {"getter": "Read20", "setter": ""}},
            "fields": {"A_%": {"type": "System.Single", "default": 0.25}},
        },
        "app.MockEnum": {
            "id": 3, "parent": "System.Enum",
            "fields": {name: {"type": "app.MockEnum", "default": value, "flags": "Static | Literal"}
                       for name, value in (("A", 0), ("B", 2**64 - 1),
                                           ("C", "REFRAMEWORK_UNIMPLEMENTED_INIT_TYPE"))},
        },
        "Other.Mock": {"crc": "abc"},
    }


class SearchDumpTests(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.source = Path(work.name) / "临时.json"
        self.index = Path(work.name) / "test.sqlite3"
        self.source.write_text(json.dumps(fixture(), ensure_ascii=False), encoding="utf-8-sig")

    def test_signatures_and_provenance(self):
        meta = dump.build(self.source, self.index)
        self.assertEqual(meta["counts"]["empty_type"], 1)
        self.assertEqual(meta["counts"]["incomplete_methods"], 2)
        with closing(sqlite3.connect(self.index)) as db:
            self.assertEqual(dump.verify(db, self.source, full=True), meta)
            rows = list(dump.search(db, owner="app.测试/Mock~", name="Read20", section="methods"))
            self.assertEqual(len(rows), 4)
            self.assertEqual(rows[0]["prototype"], "Read20()")
            self.assertIn("重复原型", rows[0]["notes"])
            self.assertEqual(rows[1]["prototype"], "Read20(via.Mock, System.String)")
            self.assertEqual(rows[1]["details"]["params"][0]["modifier"], "ByRef")
            self.assertEqual(rows[1]["pointer"], "/app.测试~1Mock~0/methods/Read202")
            self.assertIsNone(rows[2]["prototype"])
            self.assertIsNone(next(dump.search(db, name="BadKey"))["prototype"])
            self.assertIsNone(next(dump.search(db, section="reflection_methods"))["prototype"])

    def test_enums_and_filters(self):
        dump.build(self.source, self.index)
        with closing(sqlite3.connect(self.index)) as db:
            rows = list(dump.search(db, section="fields", owner="app.MockEnum"))
            self.assertEqual([r["details"]["default"] for r in rows[:2]], [0, 2**64 - 1])
            self.assertIn("无整数原值", rows[2]["notes"])
            self.assertEqual(len(list(dump.search(db, ["MOCK|unknown", "_%"]))), 1)
            self.assertEqual(len(list(dump.search(db, ["text", "via.mock"]))), 1)
            self.assertEqual(len(list(dump.search(db, ["Read202"]))), 1)
            self.assertEqual(len(list(dump.search(db, ["Read20(via.Mock, System.String)"]))), 1)
            self.assertEqual(len(list(dump.search(db, section="type"))), 3)
            self.assertEqual(len(list(dump.search(db, section="type", include_system=True))), 4)
            self.assertEqual(len(list(dump.search(db, ["mock"], limit=2))), 2)
            # 3 types, 5 TDB methods, 1 reflection method, 1 property, 4 fields.
            self.assertEqual(len(list(dump.search(db, ["mock"], limit=0))), 14)

    def test_reject_malformed_and_preserve_previous_index(self):
        dump.build(self.source, self.index)
        saved = dump.sha256(self.index)
        valid = self.source.read_bytes()
        for data in (b"", b"[]", b"{}", b'{"only":3}', valid[:-3], valid + b" garbage",
                     valid[:-1] + b',"via.Mock":{}}',
                     valid.replace(b'"id": 1', b'"id": 1,"id": 1'),
                     valid.replace(b'"via.Mock"', b'"other.Mock"'),
                     valid.replace(b'"methods": {', b'"methods": [],"wrong": {')):
            with self.subTest(data=data[-45:]):
                self.source.write_bytes(data)
                with self.assertRaises((ValueError, ijson.JSONError)):
                    dump.build(self.source, self.index)
                self.assertEqual(dump.sha256(self.index), saved)

    def test_stale_and_changed_while_parsing(self):
        original = dump.fingerprint(self.source)
        with patch.object(dump, "fingerprint", side_effect=[original, {}]):
            with self.assertRaisesRegex(ValueError, "期间变化"):
                dump.build(self.source, self.index)
        self.assertFalse(self.index.exists())
        dump.build(self.source, self.index)
        with closing(sqlite3.connect(self.index)) as db:
            stat = self.source.stat()
            self.source.write_bytes(self.source.read_bytes().replace(b"Read201", b"Read211"))
            os.utime(self.source, ns=(stat.st_atime_ns, stat.st_mtime_ns))
            with self.assertRaisesRegex(ValueError, "内容变化"):
                dump.verify(db, self.source, full=True)
            self.source.write_bytes(b"{}")
            with self.assertRaisesRegex(ValueError, "重新 build"):
                dump.verify(db, self.source)

    def test_bad_param_shapes_never_become_complete_signatures(self):
        for params in (None, [None], [{}], [{"type": ""}], {}, "bad"):
            with self.subTest(params=params):
                data = {"id": 1, "returns": {"type": "System.Void"}, "params": params}
                self.assertIsNone(dump.method_info("Test1", data)[1])

    def test_generic_return_and_malformed_address(self):
        data = {"id": 1, "returns": {"type": "!!0"}, "params": [], "function": "NO_ADDRESS"}
        notes = " ".join(dump.method_info("Test1", data)[2])
        self.assertIn("泛型", notes)
        self.assertIn("地址", notes)

    def test_only_unrelated_methods(self):
        data = fixture()
        data["Other.Mock"]["methods"] = data["app.测试/Mock~"].pop("methods")
        self.source.write_text(json.dumps(data), encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "方法原型"):
            dump.build(self.source, self.index)

    def test_empty_or_damaged_index_metadata(self):
        dump.build(self.source, self.index)
        with closing(sqlite3.connect(self.index)) as db:
            for statement in ("UPDATE metadata SET data='{}'", "DELETE FROM metadata"):
                db.execute(statement)
                with self.assertRaisesRegex(ValueError, "重新 build"):
                    dump.verify(db, self.source)


if __name__ == "__main__":
    unittest.main()
