from contextlib import closing
import json
from pathlib import Path
import sqlite3
import subprocess
import unittest

from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC
if __package__:
    from .test_hp_probe import fixture
else:
    from test_hp_probe import fixture


NAME = "MHWilds_LowestLegalMonsterHP"
SCRIPT = sd.ROOT / "mods" / NAME / "reframework" / "autorun" / (NAME + ".lua")
LUA = DEFAULT_LUAC.with_name("lua.exe")
MOCK = Path(__file__).with_name("hp_mod_mock.lua")


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要类型索引和项目内 Lua")
class HpModTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            meta = sd.verify(db, sd.DUMP)
            source = json.loads((sd.ROOT / "docs/Phase0-来源.json").read_text(encoding="utf8"))
            if source["third_party"]["dump_sha256"] != meta["sha256"]:
                raise ValueError("索引来源不符")
            cls.catalog = fixture(db)

    def run_scenario(self, scenario):
        proc = subprocess.run([LUA, MOCK, SCRIPT, scenario], input=self.catalog, cwd=sd.ROOT,
                              capture_output=True, encoding="utf8", errors="replace", timeout=30)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertIn("PASS " + scenario, proc.stdout)

    def test_four_ranges_positive_weight_fixed_and_non_monotonic(self):
        self.run_scenario("ranges")

    def test_all_rolls_and_unequal_custom_weights(self):
        self.run_scenario("property")

    def test_all_seven_grades_against_the_native_remainder_for_irregular_totals(self):
        self.run_scenario("reachability")

    def test_quest_host_solo_guest_local_and_handoff(self):
        self.run_scenario("role")

    def test_session_value_type_is_copied_on_every_read(self):
        self.run_scenario("value_copy")

    def test_last_host_lookup_cannot_hide_a_late_session_change(self):
        self.run_scenario("late_role")

    def test_coexisting_monsters_and_per_actor_ownership(self):
        self.run_scenario("multiple")

    def test_invalid_table_and_destroyed_objects_never_write(self):
        self.run_scenario("invalid")

    def test_config_reload_font_debug_and_ui_failure(self):
        self.run_scenario("ui")

    def test_broken_config_preserved_and_fails_closed(self):
        for scenario in ("broken", "bad_option", "bad_debug", "array"):
            with self.subTest(scenario=scenario):
                self.run_scenario(scenario)

    def test_session_replacement_consumed_network_array_and_reenable_during_creation(self):
        self.run_scenario("handoff")

    def test_health_observation_requires_exact_receiver_and_shows_timeout(self):
        self.run_scenario("telemetry")

    def test_grade_can_change_again_before_or_during_application(self):
        self.run_scenario("settlement")

    def test_recheck_before_commit_and_preserve_interleaved_writes(self):
        self.run_scenario("concurrent_change")

    def test_recycled_holder_and_live_difficulty_changes(self):
        for case in ("holder_swap", "recycled_id", "late_table", "late_get", "detached", "pre_toggle",
                     "stale_telemetry", "detached_access", "last_singleton", "last_grade"):
            with self.subTest(scenario=case):
                self.run_scenario(case)

    def test_continuous_spawn_and_session_changes(self):
        self.run_scenario("journey")

    def test_runtime_singleton_field_and_boxed_array_fallback_are_typed(self):
        for scenario in ("manager_fallback", "wrong_fallback", "boxed", "wrong_box",
                         "no_manager_getter", "no_manager", "no_array_getter", "no_array_read", "no_set"):
            with self.subTest(scenario=scenario):
                self.run_scenario(scenario)

    def test_runtime_progress_is_not_inferred_from_hook_registration(self):
        self.run_scenario("live_status")

    def test_disabled_mismatched_tdb_duplicate_and_unavailable_hooks(self):
        for scenario in ("off", "wrong", "shared", "race", "noapi", "rejected_hook"):
            with self.subTest(scenario=scenario):
                self.run_scenario(scenario)

    def test_no_other_game_writes_or_hidden_rolls(self):
        source = SCRIPT.read_text(encoding="utf8")
        for key in ("set_field", "set_data", "set_Health", "set_MaxHealth", "sdk.to_ptr",
                    "SKIP_ORIGINAL", "lotteryDifficultyRateRandom", "math.random", "write_float",
                    "sendPacket", "isPrivateLobbyHost", "System.IO", "os.execute", "io.open"):
            self.assertNotIn(key, source)
        self.assertNotRegex(source, r"args\[[^]]+\]\s*=[^=]")
