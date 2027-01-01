"""Run the read-only probe in the local Lua VM against indexed declarations and fake events."""

from contextlib import closing
import json
from pathlib import Path
import sqlite3
import subprocess
import unittest

from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC
from tools.read_hp_probe import summarize


PROBE = sd.ROOT / "probes/phase1/MHWilds_LowestLegalMonsterHP.lua"
LUA = DEFAULT_LUAC.with_name("lua.exe")
HARNESS = Path(__file__).with_name("hp_probe_mock.lua")


def fixture(db):
    selected = json.loads((sd.ROOT / "docs/selection/hp.json").read_text(encoding="utf8"))
    extra = {
        "System.Int32", "System.Int32[]", "app.cGameContextHolder", "app.cEmModuleBasic",
        "app.net_session_manager.SessionManager.SESSION_STATE",
        "app.net_session_manager.SessionManager.cSessionParam",
        "app.net_quest_session.cQuestSession.LEAVE_STATE", "via.rds.DahliaFloatBox",
        "app.user_data.EmParamDifficulty2.cRandomProbabilityTable[]",
        "app.user_data.EmParamDifficulty2.cRandomRateTable[]",
        "app.EnemyDef.CATEGORY", "app.cEnemyNetMemberInfo", "app.net_local_session.cLocalSession",
        "app.Net_UserInfoManager",
    }
    records = []
    for owner in sorted(selected.keys() | extra):
        rows = list(sd.search(db, owner=owner, limit=0))
        assert rows, owner
        for row in rows:
            name, details = row["name"], row["details"]
            flags = details.get("flags", "").split(" | ")
            if row["section"] == "type":
                record = ("T", owner, details.get("parent", ""))
            elif row["section"] == "fields":
                record = ("F", owner, name, details["type"], int("Static" in flags),
                          int("Literal" in flags), details.get("default", ""))
            elif row["section"] == "methods" and (name in selected.get(owner, {}).get("methods", [])
                    or (owner == "System.Int32[]" and name in {"Get", "Set"})
                    or owner in {"app.EnemyManager", "app.EnemyUtil", "app.cEnemyContext",
                                 "app.Net_SessionService", "app.user_data.EmParamDifficulty2.cRandomRateTable",
                                 "app.user_data.EmParamDifficulty2.cRandomProbabilityTable"}):
                has_ref = any(x.get("modifier") or x.get("flags") == "Out" for x in details.get("params", []))
                record = ("M", owner, name, row["prototype"], details["returns"]["type"],
                          int("Static" in flags), details["function"], int(has_ref))
            else:
                continue
            assert all(not any(c in str(v) for c in "\t\r\n") for v in record)
            records.append("\t".join(map(str, record)))
    return "\n".join(records) + "\n"


class ProbeSourceTests(unittest.TestCase):
    def test_selects_current_session_and_filters_exact_context(self):
        lines = [
            "unrelated",
            "[P1HP] BOOT previous", "[P1HP] BLOCKED previous",
            "[REF] [P1HP] BOOT current", "[P1HP] QUEUED queued=7/7",
            "[P1HP] SYNC#1 f=0 t=1 ctx=15 enter", "[P1HP] SYNC#1 f=0 t=1 ctx=15 exit roll=[-1,0]",
            "[P1HP] TABLE P[0] row=4 0,0,0,1,0,0,0",
            "[P1HP] RATE#2 f=2 t=3 ctx=1 kind=HEALTH(0)", "[P1HP] STATUS current",
        ]
        controls, tables, totals, recent = summarize(lines, tail=3, context=1)
        self.assertEqual(list(controls), ["BOOT current", "QUEUED queued=7/7", "STATUS current"])
        self.assertEqual(len(tables), 1)
        self.assertEqual(dict(totals), {"SYNC.enter": 1, "SYNC.exit": 1, "RATE": 1})
        self.assertEqual(list(recent), ["RATE#2 f=2 t=3 ctx=1 kind=HEALTH(0)"])

    def test_no_game_writes_or_dispatch_override(self):
        code = PROBE.read_text(encoding="utf8")
        for forbidden in ("SKIP_ORIGINAL", "set_field", "set_data", "set_element", "write_",
                          "add_ref", "release()", "json.dump", "float_to_ptr", "sdk.to_ptr", "io.open"):
            self.assertNotIn(forbidden, code)
        self.assertNotRegex(code, r"args\[[^]]+\]\s*=[^=]")
        self.assertIn("return retval", code)


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要本地类型索引和 Lua 5.4.3")
class ProbeRuntimeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            cls.metadata = fixture(db)

    def check_scenario(self, name):
        proc = subprocess.run([LUA, HARNESS, PROBE, name], input=self.metadata, cwd=sd.ROOT,
                              capture_output=True, encoding="utf-8", errors="replace", timeout=30)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertIn("PASS " + name, proc.stdout)

    def test_real_metadata_and_nested_observations(self):
        self.check_scenario("natural")

    def test_missing_destroyed_and_mistyped_objects(self):
        self.check_scenario("invalid")
        self.check_scenario("lifetime")

    def test_large_table_uses_only_the_observed_row(self):
        self.check_scenario("table")

    def test_replay_load_reset_and_limits(self):
        self.check_scenario("reload")

    def test_incompatible_build_metadata_blocks_hooks(self):
        for mode in ("game", "tdb", "signature", "alias", "stub", "enum", "field", "callback"):
            with self.subTest(mode=mode):
                self.check_scenario(mode)

    def test_partial_queue_and_callback_failures(self):
        for mode in ("queue", "throw", "thread", "no_storage"):
            with self.subTest(mode=mode):
                self.check_scenario(mode)
