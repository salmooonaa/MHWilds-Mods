"""Isolated, read-only checks for the optional visual observer."""
from contextlib import closing
import sqlite3
import subprocess
import unittest

from tests.test_vfx import LUA, MOCK, NAME, fixture, sd


PROBE = sd.ROOT / "probes/phase4" / (NAME + ".lua")


class VfxProbeTests(unittest.TestCase):
    def test_read_only(self):
        code = PROBE.read_text(encoding="utf8")
        for token in ("set_field", "write_", "add_ref", "release()", "json.", "io.", "require(",
                      "sdk.PreHookResult", "sdk.to_ptr", "setUniformScale", "set_RequestParam", "RemoveAt"):
            self.assertNotIn(token, code)
        self.assertNotRegex(code, r"args\[[^\]]+\]\s*=[^=]")
        self.assertIn("return retval", code)

    @unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要类型库和 Lua 5.4.3")
    def test_observer(self):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            symbols = fixture(db)
        for case in ("hit", "common", "guard", "limit", "reload", "product", "no_tdb", "alias"):
            with self.subTest(case=case):
                name = "observe_" + case
                result = subprocess.run([LUA, "-E", MOCK, PROBE, name], input=symbols, capture_output=True,
                                        cwd=sd.ROOT, encoding="utf-8", errors="replace", timeout=30)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertIn("PASS " + name, result.stdout)
