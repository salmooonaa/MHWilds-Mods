"""Passive armor observer: test with real signatures, simulated calls and immutable event inputs."""

from contextlib import closing
from pathlib import Path
import sqlite3
import subprocess
import unittest

from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC

if __package__:
    from .test_armor import declarations
else:
    from test_armor import declarations


PROBE = sd.ROOT / "probes/phase2/MHWilds_UnlockAllLayeredArmor.lua"
MOCK = Path(__file__).parent / "armor/probe.lua"
LUA = DEFAULT_LUAC.with_name("lua.exe")


class PassiveProbeSource(unittest.TestCase):
    def test_no_game_invocations_or_return_overrides(self):
        body = PROBE.read_text(encoding="utf8")
        for token in ("SKIP_ORIGINAL", "set_field", "set_data", "set_element", "write_", "sdk.to_ptr",
                      "float_to_ptr", "add_ref", "release()", "json.", "fs.", "io.", '"call"', ":call("):
            self.assertNotIn(token, body)
        self.assertNotRegex(body, r"args\[[^]]+\]\s*=[^=]")
        self.assertIn("return retval", body)
        self.assertNotIn("mods", PROBE.parts)


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需本地索引与 Lua")
class PassiveProbeRuntime(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            cls.rows = declarations(db)

    def scenarios(self, *names):
        for name in names:
            with self.subTest(name=name):
                result = subprocess.run([LUA, "-E", MOCK, PROBE, name], input=self.rows, cwd=sd.ROOT,
                                        capture_output=True, encoding="utf-8", errors="replace", timeout=20)
                self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
                self.assertIn("PASS " + name, result.stdout)

    def test_nested_calls_filter_and_native_check(self):
        self.scenarios("normal", "nested", "load", "threads")

    def test_sampling_bounds_and_return_bits(self):
        self.scenarios("limits", "lost", "queue", "expired", "invalid", "bad_storage", "thread")

    def test_guard_registration_and_lifecycle(self):
        self.scenarios("product", "product_late", "duplicate", "reset", "version", "game",
                       "signature", "enum", "wrong_field", "alias", "stub", "partial")
