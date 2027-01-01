"""Exercise the deployable meal script with local REF metadata, never a running game."""

from collections import Counter
from contextlib import closing
from fractions import Fraction
from pathlib import Path
import sqlite3
import subprocess
import unittest

from tools import search_dump as sd
from tools.check_lua import DEFAULT_LUAC


NAME = "MHWilds_CustomRandomMealSkills"
MOD = sd.ROOT / "mods" / NAME / "reframework" / "autorun" / (NAME + ".lua")
HARNESS = Path(__file__).parent / "meal" / "meal_mock.lua"
LUA = DEFAULT_LUAC.with_name("lua.exe")
U = 2**32

# Keep same-class aliases visible to the Lua metadata checks. Include inherited
# owners and boxed array elements instead of synthesizing the game's declarations.
OWNERS = (
    "app.GUI090200", "app.GUI090200PartsMainList", "app.GUI090203PartsMainList",
    "app.GUI090200PartsMysetList", "app.GUI090200PartsMysetContents",
    "app.GUI090200.<>c__DisplayClass79_0", "app.VariousDataManager",
    "ace.GAElement`1<app.VariousDataManager>", "app.user_data.VariousDataManagerSetting",
    "app.user_data.FacilitySetting", "app.user_data.FacilityDiningSetting",
    "ace.user_data.ExcelUserData", "app.user_data.MealData", "app.user_data.FoodData",
    "app.user_data.MealSkillRandomTable", "app.user_data.MealSkillData",
    "app.user_data.MealData.cData", "app.user_data.FoodData.cData",
    "app.user_data.MealSkillRandomTable.cData", "app.user_data.MealSkillData.cData",
    "app.FacilityDining", "app.cMealEffect", "app.cMealMySetUse", "app.MealUtil",
    "app.MealDef", "app.MealDef.SKILL", "app.MealDef.SKILL_Fixed", "app.MealDef.PORTABLE_FOOD",
    "app.MealDef.RANDOM_SKILL_TBL_Fixed", "app.ItemDef", "app.ItemDef.ID",
    "via.Language", "via.gui.message", "System.Int32", "System.UInt32", "System.Single",
    "ace.Bitset", "ace.Bitset`1<app.MealDef.SKILL>",
    "app.PlayerManager", "ace.GAElement`1<app.PlayerManager>", "app.cPlayerManageControl",
    "app.cPlayerManageInfo", "app.HunterCharacter", "app.cHunterStatus", "app.cHunterMealEffect", "app.cHunterContext",
)


def fixture(db):
    records = []
    for owner in OWNERS:
        rows = list(sd.search(db, owner=owner, limit=0))
        if not rows:
            raise ValueError(f"索引缺少 {owner}")
        for row in rows:
            d, name = row["details"], row["name"]
            flags = d.get("flags", "").split(" | ")
            if row["section"] == "type":
                record = ("T", owner, d.get("parent", ""))
            elif row["section"] == "fields":
                record = ("F", owner, name, d["type"], int("Static" in flags),
                          int("Literal" in flags), d.get("default", ""))
            elif row["section"] == "methods" and row["prototype"]:
                args = d.get("params", [])
                ref = any(p.get("modifier") or "Out" in p.get("flags", "") for p in args)
                record = ("M", owner, name, row["prototype"], d["returns"]["type"],
                          int("Static" in flags), d["function"], int(ref),
                          ";".join(p["type"] for p in args))
            else:
                continue
            if any(c in str(value) for c in "\r\n\t" for value in record):
                raise ValueError(f"夹具内容不符 {row['pointer']}")
            records.append("\t".join(map(str, record)))
    return "\n".join(records) + "\n"


def counts(rows, exclude):
    """Independent reference, counting the residue classes of each weight interval."""
    accepted = [(k, w) for k, w in rows if k not in exclude and w > 0]
    total = sum(w for _, w in accepted)
    n = Counter()
    offset = 0
    for key, weight in accepted:
        n[key] += sum(len(range(i, U, total)) for i in range(offset, offset + weight))
        offset += weight
    return n


def expected():
    a = [(3, 3), (1, 23), (4, 5), (3, 3), (5, 0), (6, 7), (9, 2), (99, 4)]
    b = [(3, 17), (4, 3), (2, 99), (5, 5), (3, 7), (7, 1), (8, 2), (99, 6)]
    return {
        (x, y): cx * cy
        for x, cx in counts(a, {1}).items() if x in (3, 4, 6)
        for y, cy in counts(b, {1, x, 2}).items() if y != 99 and (x, y) != (6, 7)
    }


class SourceTests(unittest.TestCase):
    def test_only_one_meal_argument_can_be_replaced(self):
        source = MOD.read_text(encoding="utf8")
        self.assertEqual(source.count("args[3] = ptr"), 1)
        for forbidden in ("SKIP_ORIGINAL", "write_", "set_field", "set_element", "set_data",
                          "useItem(", "setMealEffect(", "math.randomseed", "io.open"):
            self.assertNotIn(forbidden, source)
        self.assertIn("return retval", source)
        self.assertIn(NAME, source)


@unittest.skipUnless(LUA.exists(), "需要 Lua 5.4.3")
class LuaTests(unittest.TestCase):
    def scenario(self, name, metadata=""):
        proc = subprocess.run([LUA, HARNESS, MOD, name], cwd=sd.ROOT, input=metadata,
                              capture_output=True, encoding="utf-8", errors="replace", timeout=20)
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        self.assertIn("PASS " + name, proc.stdout)
        return proc.stdout.splitlines()

    def test_joint_mass_and_both_conditionals(self):
        rows = self.scenario("math")
        masses, draws = {}, {}
        for row in rows:
            if row.startswith("PAIR\t"):
                x, y, h, l = map(int, row.split()[1:])
                masses[x, y] = h * U + l
            if row.startswith("FREQ\t"):
                a, b, free, n = map(int, row.split()[1:])
                draws.setdefault((a, b), {})[free] = n
        self.assertEqual(masses, expected())
        self.assertEqual(set(draws), {(3, 0), (0, 5)})
        for (first, second), samples in draws.items():
            matching = {
                (y if first else x): w for (x, y), w in masses.items()
                if (not first or x == first) and (not second or y == second)
            }
            self.assertEqual(sum(samples.values()), 50000)
            self.assertEqual(set(matching), set(samples))
            for skill, mass in matching.items():
                probability = Fraction(mass, sum(matching.values()))
                self.assertAlmostEqual(samples[skill] / 50000, float(probability), delta=0.012)

    def test_menu_and_submission_agree_with_exhaustive_ordered_pairs(self):
        self.scenario("combinations")


@unittest.skipUnless(sd.INDEX.exists() and sd.DUMP.exists() and LUA.exists(), "需要索引和 Lua 5.4.3")
class BindingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            cls.data = fixture(db)

    def check(self, *modes):
        for name in modes:
            with self.subTest(name=name):
                LuaTests.scenario(self, name, self.data)

    def test_both_menus_and_native_favorites(self):
        self.check("all_modes")

    def test_continuous_cooking_across_routes_and_presets(self):
        self.check("journey")

    def test_three_bases_and_sixty_pairs_match_on_each_submission_path(self):
        self.check("matrix")

    def test_cancel_missing_food_non_cooking_thread_nesting_and_expiry(self):
        self.check("gate")

    def test_transaction_failures_leave_original_intact(self):
        self.check("fallbacks")

    def test_preset_switch_reload_disable_config_error(self):
        self.check("presets", "corrupt", "names")

    def test_closed_recipes_nested_cancellation_and_interrupted_confirmation(self):
        self.check("closed", "interrupted")

    def test_disjoint_draft_fields_and_flags(self):
        self.check("isolation")

    def test_explicit_swapping_conflict_hints_and_debounced_names(self):
        self.check("ux", "editing")

    def test_incomplete_preset_arrays_and_explicit_hook_rejection(self):
        self.check("sparse", "extra", "rejected")

    def test_manual_readback_and_confirmation_are_independent(self):
        self.check("readback", "reader_slot", "missing_reader", "missing_execution")

    def test_expiry_and_delayed_execution_must_not_publish_stale_results(self):
        self.check("expired", "late_toggle", "late_confirmation")

    def test_final_preview_and_late_changes_during_preparation(self):
        self.check("preview_updated", "preview_ready", "late_recipe", "late_pool", "late_stats", "broken_draft")
        self.check("aborted_preview", "invalidated_preview", "confirmation_ui_error")

    def test_interrupted_confirmation_and_readback_are_tied_to_one_meal(self):
        self.check("stale_failure", "preset_changed", "nested_expiry", "cook_expiry", "late_readback", "lost_master")

    def test_shuffled_source_rows_and_unavailable_instance_method(self):
        self.check("shuffled", "manager_slot", "no_manager_getter", "no_manager")

    def test_stale_illegal_same_slot_reversed_and_conflict(self):
        self.check("conflicts")

    def test_mismatched_bindings_and_partial_queue(self):
        self.check("game", "tdb", "alias", "stub", "signature", "queue")


if __name__ == "__main__":
    unittest.main()
