"""Offline regression test suite for editions/live-verified (P1 + P2 + Packager)."""

from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

TESTS_DIR = Path(__file__).resolve().parent
EDITION_ROOT = TESTS_DIR.parent
REPO_ROOT = EDITION_ROOT.parent.parent
TOOLS_DIR = EDITION_ROOT / "tools"
MODS_DIR = EDITION_ROOT / "mods"
DIST_DIR = EDITION_ROOT / "dist"

sys.path.insert(0, str(TOOLS_DIR))
import build_fmm_zips as packager  # noqa: E402


def find_lua_binary(name: str) -> Path | None:
    candidates = [
        REPO_ROOT / ".local" / "lua-5.4.3" / f"{name}.exe",
        REPO_ROOT / ".local" / "lua-5.4.3" / name,
    ]
    for c in candidates:
        if c.is_file():
            return c
    found = shutil.which(name)
    return Path(found) if found else None


LUA_BIN = find_lua_binary("lua")
LUAC_BIN = find_lua_binary("luac")


class LiveVerifiedLuaRegressions(unittest.TestCase):
    @unittest.skipUnless(LUA_BIN is not None, "Requires Lua 5.4 interpreter (.local/lua-5.4.3/lua.exe or lua in PATH)")
    def test_all_lua_behavioral_regressions(self) -> None:
        proc = subprocess.run(
            [str(LUA_BIN), str(TESTS_DIR / "run_lua_regressions.lua")],
            cwd=str(EDITION_ROOT),
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=30,
        )
        self.assertEqual(proc.returncode, 0, proc.stdout + "\n" + proc.stderr)
        for expected in (
            "PASS hp_address_reuse_and_zero_weights",
            "PASS hp_roles_and_host_migration",
            "PASS hp_reload_and_join_wait",
            "PASS layered_dlc_scope_and_zero_bitset_writes",
            "PASS layered_bitset_restore_failures",
            "PASS meal_nesting_and_sources",
            "PASS meal_legality_and_presets",
            "PASS vfx_overwrite_params_reuse",
            "PASS vfx_partial_write_fault_rollback",
            "PASS sfx_no_global_poison",
            "PASS font_fallback_all_six",
            "ALL LUA REGRESSION TESTS PASSED",
        ):
            self.assertIn(expected, proc.stdout)

    def test_all_six_scripts_pass_syntax_check(self) -> None:
        lua_files = sorted(MODS_DIR.glob("*/reframework/autorun/*.lua"))
        self.assertEqual(len(lua_files), 6)
        for lf in lua_files:
            # Always test built-in checker
            packager.check_lua_syntax(lf, luac=None)
            # Also test real luac if available
            if LUAC_BIN is not None:
                packager.check_lua_syntax(lf, luac=LUAC_BIN)


class LiveVerifiedPackagerTests(unittest.TestCase):
    def _create_valid_mod(self, base: Path, name: str = "DemoMod") -> Path:
        mod_dir = base / name
        (mod_dir / "reframework" / "autorun").mkdir(parents=True)
        (mod_dir / "modinfo.ini").write_text(
            "name=Demo Mod\nversion=1.0.0\nauthor=tester\ndescription=Demo\n",
            encoding="utf-8",
        )
        (mod_dir / "reframework" / "autorun" / "demo.lua").write_text(
            "local x = 1 + 2\nreturn x\n",
            encoding="utf-8",
        )
        return mod_dir

    def test_clean_mod_builds_and_validates(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            mod_dir = self._create_valid_mod(base)
            out_zip = packager.build_mod_zip(mod_dir, base / "dist", luac=LUAC_BIN)
            self.assertTrue(out_zip.is_file())
            with zipfile.ZipFile(out_zip) as zf:
                self.assertEqual(sorted(zf.namelist()), ["modinfo.ini", "reframework/autorun/demo.lua"])

    def test_rejects_personal_config_json_in_reframework_data(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            mod_dir = self._create_valid_mod(base)
            data_dir = mod_dir / "reframework" / "data"
            data_dir.mkdir(parents=True)
            (data_dir / "demo.json").write_text('{"enabled": true}\n', encoding="utf-8")

            # Strict mode (default) must reject personal config
            with self.assertRaises(ValueError):
                packager.build_mod_zip(mod_dir, base / "dist", luac=LUAC_BIN, strict=True)

            # Non-strict mode must exclude demo.json from ZIP
            out_zip = packager.build_mod_zip(mod_dir, base / "dist", luac=LUAC_BIN, strict=False)
            with zipfile.ZipFile(out_zip) as zf:
                self.assertNotIn("reframework/data/demo.json", zf.namelist())

    def test_rejects_broken_lua_syntax(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            mod_dir = self._create_valid_mod(base)
            (mod_dir / "reframework" / "autorun" / "demo.lua").write_text(
                "local x = \nif true then\n",
                encoding="utf-8",
            )
            # Built-in checker must reject
            with self.assertRaises(ValueError):
                packager.build_mod_zip(mod_dir, base / "dist", luac=None)
            # Real luac must also reject when present
            if LUAC_BIN is not None:
                with self.assertRaises(ValueError):
                    packager.build_mod_zip(mod_dir, base / "dist", luac=LUAC_BIN)

    def test_validate_zip_rejects_archive_with_personal_json(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            bad_zip = Path(tmp) / "bad.zip"
            with zipfile.ZipFile(bad_zip, "w") as zf:
                zf.writestr("modinfo.ini", "name=X\nversion=1.0.0\nauthor=a\ndescription=d\n")
                zf.writestr("reframework/autorun/ok.lua", "local a = 1\n")
                zf.writestr("reframework/data/user.json", "{}")
            with self.assertRaises(AssertionError):
                packager.validate_zip(bad_zip, luac=LUAC_BIN)

    def test_dist_zips_match_source_byte_for_byte(self) -> None:
        mod_dirs = sorted(p for p in MODS_DIR.iterdir() if p.is_dir())
        self.assertEqual(len(mod_dirs), 6)
        zips = sorted(DIST_DIR.glob("*.zip"))
        self.assertEqual(len(zips), 6, f"Expected exactly 6 ZIPs in dist/, got {[z.name for z in zips]}")
        for mod_dir in mod_dirs:
            info = packager.parse_modinfo(mod_dir / "modinfo.ini")
            zp = DIST_DIR / f"{mod_dir.name}_v{info['version']}.zip"
            self.assertTrue(zp.is_file(), f"Missing expected ZIP: {zp.name}")
            packager.validate_zip(zp, luac=LUAC_BIN)
            with zipfile.ZipFile(zp) as zf:
                for member in zf.namelist():
                    self.assertEqual(zf.read(member), (mod_dir / member).read_bytes(), f"Byte mismatch in {zp.name}:{member}")


if __name__ == "__main__":
    unittest.main(verbosity=2)
