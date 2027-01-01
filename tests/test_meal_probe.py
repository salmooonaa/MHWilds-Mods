"""Probe-only checks. Use the production tests' reflection fixture, never load the game."""

from contextlib import closing
import sqlite3
import subprocess
import unittest

if __package__:
    from .test_meal import HARNESS, LUA, NAME, fixture, sd
else:
    from test_meal import HARNESS, LUA, NAME, fixture, sd


PROBE = sd.ROOT / "probes" / "phase3" / (NAME + ".lua")
CHECKS = HARNESS.with_name("probe.lua")


class ProbeSourceTests(unittest.TestCase):
    def test_only_reads(self):
        source = PROBE.read_text(encoding="utf8")
        self.assertNotRegex(source, r"args\[\d+\]\s*=(?!=)")
        for forbidden in ("SKIP_ORIGINAL", "set_field", "set_element", "set_data", "write_",
                          "json.", "fs.", ":call(", ":create_instance(", "sdk.to_ptr", "io.open"):
            self.assertNotIn(forbidden, source)
        self.assertIn("return retval", source)


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要索引和 Lua 5.4.3")
class MealProbeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            cls.data = fixture(db)

    def check(self, *scenarios):
        for mode in scenarios:
            with self.subTest(mode=mode):
                p = subprocess.run([LUA, HARNESS, PROBE, mode, CHECKS], cwd=sd.ROOT,
                                   input=self.data, capture_output=True, encoding="utf-8",
                                   errors="replace", timeout=20)
                self.assertEqual(p.returncode, 0, p.stdout + p.stderr)
                self.assertIn("PASS " + mode, p.stdout)

    def test_three_paths_cancel_nesting_thread_and_expiry(self):
        self.check("paths")

    def test_callback_errors_and_expired_receiver(self):
        self.check("bad")

    def test_rate_limit_window_and_reset(self):
        self.check("limits")

    def test_incompatible_or_partial_startup(self):
        self.check("duplicate", "game", "tdb", "queue", "alias", "stub", "signature")


if __name__ == "__main__":
    unittest.main()
