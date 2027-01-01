"""Run the packaged Lua against the local Wilds TDB and simulated visual events."""
from contextlib import closing
import json
from pathlib import Path
import sqlite3
import subprocess
import unittest

from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC


NAME = "MHWilds_ReduceElementalVFX"
ROOT = sd.ROOT / "mods" / NAME
MOD = ROOT / "reframework" / "autorun" / (NAME + ".lua")
MOCK = Path(__file__).parent / "vfx" / "run.lua"
LUA = DEFAULT_LUAC.with_name("lua.exe")
VIA = "via.effect.script."


def fixture(db):
    selection = json.loads((sd.ROOT / "docs/selection/vfx.json").read_text(encoding="utf8"))
    additional = {
        "app.cPlayerManageControl", "app.cHunterContext", "app.cHunterCreateInfo",
        "app.HunterCharacter.COMPONENT_HOLDER", "app.HunterPrepare", "app.mcHunterWeaponBuilder",
        "app.EPVExpertCommon.<getRequestInfo>d__21", "app.EffectID_Common.ELEMENT_ID",
        "app.IHunterContextHolder", VIA + "EPVSoundParam", "via.effect.script.EffectManager.RequestParam",
        "app.HitDef.ATTR", "app.FieldDef.STAGE", "app.cHunterAttackPower", "app.cHunterStatus",
    }
    for item in ("app.EPVExpertHitData.Element", "app.EPVExpertCommonData.Element", VIA + "EPVDataElement",
                 VIA + "ObjectEffectManagerBase.CreatedEffectData", VIA + "CreatedEffectContainer"):
        additional.add("System.Collections.Generic.List`1<" + item + ">")
    rows = []
    for owner in sorted(set(selection) | additional):
        found = False
        for item in sd.search(db, owner=owner, limit=0):
            details = item["details"]
            flags = set(details.get("flags", "").split(" | "))
            if item["section"] == "type":
                found = True
                record = ("T", owner, details.get("parent", ""))
            elif item["section"] == "fields":
                value = details.get("default")
                record = ("F", owner, item["name"], details.get("type"), int("Static" in flags),
                          int("Literal" in flags), value if type(value) is int else "")
            elif item["section"] == "methods" and item["prototype"]:
                params = details.get("params", [])
                record = ("M", owner, item["name"], item["prototype"], details["returns"]["type"],
                          int("Static" in flags), details.get("function", "0"),
                          int(any(p.get("modifier") for p in params)), *(p["type"] for p in params))
            else:
                continue
            assert all(not any(c in str(field) for c in "\t\r\n") for field in record)
            rows.append("\t".join(map(str, record)))
        assert found, owner
    return "\n".join(rows) + "\n"


class VfxPackageTests(unittest.TestCase):
    def test_package(self):
        metadata = dict(line.split("=", 1) for line in (ROOT / "modinfo.ini").read_text(encoding="utf8").splitlines())
        self.assertEqual(metadata["name"], NAME)
        self.assertEqual(metadata["version"], "0.1.3")
        self.assertEqual(metadata["category"], "!Other > RE Framework")
        self.assertEqual(metadata["author"], "MHWilds Mod Project")
        self.assertTrue(metadata["description"])
        self.assertTrue((ROOT / "README.md").is_file())
        self.assertEqual(list(MOD.parent.glob("*.lua")), [MOD])

    def test_no_global_kill_or_damage_override(self):
        code = MOD.read_text(encoding="utf8")
        self.assertIn('NAME .. "/NotoSansSC-Regular.otf"', code)
        self.assertIn('NAME .. ".json"', code)
        self.assertIn("return retval", code)
        for token in ("sdk.PreHookResult", "sdk.to_ptr", "write_", "add_ref", "release()", "io.open",
                      "killAll", "stopSound", "set_EmitMaskBit", "set_Action", "set_DrawSelf",
                      "set_DisableSub", "set_DisableMain", "set_Enabled", "set_Health", "require("):
            self.assertNotIn(token, code)
        self.assertNotRegex(code, r"args\[[^\]]+\]\s*=[^=]")


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要类型库和 Lua 5.4.3")
class VfxRuntimeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            cls.metadata = fixture(db)

    def scenario(self, *names):
        for name in names:
            with self.subTest(name=name):
                result = subprocess.run([LUA, "-E", MOCK, MOD, name], input=self.metadata,
                                        capture_output=True, cwd=sd.ROOT, encoding="utf-8",
                                        errors="replace", timeout=30)
                text = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, text)
                self.assertIn("PASS " + name, text)

    def test_scale_and_native_attributes(self):
        self.scenario("matrix", "ratio", "endpoints", "additive", "status", "wrappers", "bad_scale")

    def test_suppression_granularity_and_sound(self):
        self.scenario("rate", "sub", "particles", "mixed", "age")

    def test_interval_requires_a_real_local_target_and_the_same_weapon(self):
        self.scenario("throttle_empty", "throttle_unrelated", "throttle_restart", "throttle_main")

    def test_live_changes_while_copying_a_list_or_request(self):
        self.scenario("mid_get", "mid_list", "new_sound", "late_param", "late_request", "same_frame",
                      "stale_stack", "fresh_attack")

    def test_late_settings_recycled_loops_and_idle_cost(self):
        self.scenario("loop_disable", "loop_resize", "loop_rebind", "loop_idle", "loop_serial",
                      "loop_capacity", "loop_shared", "dead_container")

    def test_continuous_combat_and_scene_transitions(self):
        self.scenario("journey")

    def test_multilayer_effect_cost_and_ownership_per_layer(self):
        self.scenario("layer_handoff", "layer_cost")

    def test_common_attack_charge_and_enchantment(self):
        self.scenario("common", "charge", "enchant", "restore", "swap", "untracked", "phials")

    def test_source_and_lifetime(self):
        self.scenario("nonlocal", "blocked", "wrong_wp", "projectile", "nested", "threads", "disabled", "root")

    def test_never_substitute_a_serial_for_a_container(self):
        self.scenario("capture", "registry", "unrelated", "training", "limit", "controls", "conflict", "stop_log")

    def test_compatibility_and_error_paths(self):
        self.scenario("game", "tdb", "enum", "stub", "alias", "signature", "stale", "getter",
                      "no_storage", "no_context", "no_master", "copy_fail", "setter_fail", "registration")

    def test_settings_and_reload(self):
        self.scenario("settings", "malformed", "unreadable", "reload", "font", "missing_api", "probe_loaded")

    def test_protect_unreadable_settings_and_recover_after_one_failed_write(self):
        self.scenario("save_error", "wrong_switch", "array_config", "future_config")

    def test_conflicting_sources_inflight_toggles_and_idle_cost(self):
        self.scenario("source_conflict", "stale_request", "idle", "reject")

    def test_reversible_loop_scaling_and_silent_native_rejection(self):
        self.scenario("toggle_loop", "ignored_attach")

    def test_final_capture_merge_and_restart_mid_event(self):
        self.scenario("last_merge", "trace_reset", "trace_attribution")

    def test_unrelated_iterators_take_the_early_exit(self):
        self.scenario("orphan_iterator", "lost_expert_post", "lost_hit_post")

    def test_interval_endpoint_owner_read_failure_and_trace_feedback(self):
        self.scenario("boundary", "owner_error", "trace_result")

    def test_player_bootstrap_and_typed_manager_fallback(self):
        self.scenario("early_player", "manager_field", "manager_type", "no_manager_getter", "no_manager")

    def test_transient_hunter_and_weapon_data_are_checked_before_use(self):
        self.scenario("early_context", "early_weapon", "value_fields")

    def test_frame_boundary_keeps_only_same_call_and_local_identity(self):
        self.scenario("cross_move", "cross_post", "cross_shot", "cross_foreign", "cross_swap", "cross_old")

    def test_common_owner_differs_from_parent_and_nested_iterator_identity(self):
        self.scenario("common_owner", "target_parent", "foreign_iterator", "nested_iterator")

    def test_distinguish_queue_source_iterator_and_application_in_diagnostics(self):
        self.scenario("diagnostics", "ignored_attach", "no_container")
