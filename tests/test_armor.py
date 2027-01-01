"""Offline contract and Lua integration checks for the standalone hunter armor package."""

from contextlib import closing
import json
from pathlib import Path
import re
import sqlite3
import subprocess
import unittest

from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC


NAME = "MHWilds_UnlockAllLayeredArmor"
MOD = sd.ROOT / "mods" / NAME
SOURCE = MOD / "reframework" / "autorun" / (NAME + ".lua")
LUA = DEFAULT_LUAC.with_name("lua.exe")
MOCK = Path(__file__).parent / "armor" / "run.lua"


def declarations(db):
    """Supply original declarations, not the answers expected by the mod."""
    selected = json.loads((sd.ROOT / "docs/selection/armor.json").read_text(encoding="utf8"))
    extra = {
        "app.ArmorDef.ARMOR_PARTS_Fixed", "app.ArmorDef.MODEL_VARIETY_Fixed",
        "app.ArmorDef.MODEL_VARIETY_Serializable", "app.user_data.ArmorSeriesData",
        "app.savedata.cUserSaveData", "ace.user_data.ExcelUserData",
        "ace.user_data.ExcelUserData.cData", "ace.user_data.ExcelUserData.cData[]",
        "app.savedata.cOuterArmorParam[]", "app.savedata.cUserSaveParam[]",
        "System.Int32", "System.Int32[]", "System.Int32[][]", "System.Guid",
    }
    records = []
    for owner in sorted(set(selected) | extra):
        rows = list(sd.search(db, owner=owner, limit=0))
        assert rows, owner
        for row in rows:
            name, d = row["name"], row["details"]
            flags = d.get("flags", "").split(" | ")
            if row["section"] == "type":
                record = ("T", owner, d.get("parent", ""))
            elif row["section"] == "fields":
                value = d.get("default", "")
                if not isinstance(value, int):
                    value = ""
                record = ("F", owner, name, d["type"], int("Static" in flags),
                          int("Literal" in flags), value)
            elif row["section"] == "methods" and row["prototype"]:
                params = d.get("params", [])
                record = ("M", owner, name, row["prototype"], d["returns"]["type"],
                          int("Static" in flags), d.get("function", "0"),
                          int(any(arg.get("modifier") for arg in params)), *(arg["type"] for arg in params))
            else:
                continue
            assert all(not any(c in str(value) for c in "\t\r\n") for value in record)
            records.append("\t".join(map(str, record)))
    return "\n".join(records) + "\n"


class ArmorSourceTests(unittest.TestCase):
    def test_only_user_confirmed_appearance_changes(self):
        src = SOURCE.read_text(encoding="utf8")
        for fragment in (
            "SKIP_ORIGINAL", "set_field", "set_data", "set_element", "write_", "add_ref",
            "release()", "setOuterArmorFlag", "unlockOuterArmor", "updateOuterArmorSameSeriesFlag",
            "canUnlockOuterArmor", "setIsCreatedArmor", "_OuterArmorFlags", "io.open", "require(",
        ):
            self.assertNotIn(fragment, src)
        self.assertNotRegex(src, r"args\[[^]]+\]\s*=[^=]")
        self.assertIn('ctx.kind == "decide"', src)
        self.assertEqual(src.count('method(piece, "dress"'), 1)
        self.assertIn('NAME .. "/NotoSansSC-Regular.otf"', src)
        self.assertIn('NAME .. ".json"', src)
        self.assertEqual(len(re.findall(r"^\s*local NAME\s*=\s*\"" + NAME + r"\"", src, re.M)), 1)

    def test_package_identity(self):
        info = dict(line.split("=", 1) for line in (MOD / "modinfo.ini").read_text(encoding="utf8").splitlines()
                    if "=" in line)
        self.assertEqual(info["name"], NAME)
        self.assertEqual(info["version"], "0.1.3")
        self.assertEqual(info["author"], "MHWilds Mod Project")
        self.assertTrue(info["description"].strip())
        self.assertEqual(info["category"], "!Other > RE Framework")
        self.assertTrue((MOD / "README.md").is_file())
        self.assertEqual(list((MOD / "reframework/autorun").glob("*.lua")), [SOURCE])


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需本地类型库及 Lua 5.4.3")
class ArmorRuntimeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            cls.rows = declarations(db)

    def scenarios(self, *names):
        for scenario in names:
            with self.subTest(scenario=scenario):
                proc = subprocess.run([LUA, "-E", MOCK, SOURCE, scenario], cwd=sd.ROOT,
                                      input=self.rows, encoding="utf-8", errors="replace",
                                      capture_output=True, timeout=30)
                diagnostic = proc.stdout + proc.stderr
                self.assertEqual(proc.returncode, 0, diagnostic)
                self.assertIn("PASS " + scenario, proc.stdout, diagnostic)

    def test_native_call_paths_and_current_outfit(self):
        self.scenarios("list", "wear", "full_set", "count", "original", "catalog", "sample_shape")

    def test_load_mysets_and_disabled_or_uninstalled_game(self):
        self.scenarios("reload", "save_slot", "myset", "disabled", "uninstall")

    def test_continuous_outfits_on_three_characters(self):
        self.scenarios("journey")

    def test_dlc_format_and_model_checks(self):
        self.scenarios("dlc", "dlc_not_ready", "roles", "malformed", "missing", "wrong_item", "index")

    def test_dlc_module_can_exist_before_its_outer_armor_index_is_ready(self):
        self.scenarios("dlc_startup", "same_tick_ready")

    def test_nested_and_interleaved_callbacks(self):
        self.scenarios("nested", "threads", "transition", "user_switch", "orphan", "late_check", "render")

    def test_live_character_and_in_place_table_changes(self):
        self.scenarios("ownership_switch", "changed_row", "changed_set", "changed_dlc", "load_changed", "load_linked")

    def test_full_list_refresh_and_eligibility_during_native_predicates(self):
        self.scenarios("build_again", "reload_series", "late_dlc", "late_disable", "late_slot", "late_map",
                       "late_overview", "worker_dlc", "swap_warning", "stale_decide", "late_row",
                       "partial_link", "late_permission", "preview_changed", "late_reopen")

    def test_clean_settings_do_not_overwrite_changes_on_disk(self):
        self.scenarios("idle_save", "missing_option")

    def test_metadata_guards_and_partial_registration(self):
        self.scenarios("game", "tdb", "bad_field", "bad_enum", "bad_method", "alias", "stub",
                       "registration", "zero", "missing_api")

    def test_runtime_failure_preserves_original_results(self):
        self.scenarios("throw", "storage", "context", "setter_fail", "stale", "singleton",
                       "invalid_receiver", "ui", "config", "font", "fallback")

    def test_live_catalog_check_and_confirmed_wear_are_distinguishable(self):
        self.scenarios("progress", "no_ptr", "static_slot", "no_manager_getter")

    def test_confirm_after_native_decision_finishes_and_do_not_reapply(self):
        self.scenarios("overwritten", "partial_set", "native_wear")

    def test_fresh_corrupt_and_unreadable_settings_and_font_handles(self):
        self.scenarios("first_run", "corrupt", "non_object", "bad_option", "unreadable",
                       "font_negative", "font_zero")
