import tempfile
from pathlib import Path
import unittest

from tools import check_environment as env


class EnvironmentTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.folder = Path(tmp.name)
        self.manifest = self.folder / env.MANIFEST
        self.root = self.folder / "common" / "MonsterHunterWilds"
        self.root.mkdir(parents=True)

    def make_manifest(self, build):
        self.manifest.write_text(
            '"AppState"\n{\n"appid" "2246340"\n"installdir" "MonsterHunterWilds"\n'
            f'"buildid" "{build}"\n"StateFlags" "1026"\n"TargetBuildID" "777"\n'
            '"LastUpdated" "9999999999"\n"LastOwner" "OMIT_ME"\n}', encoding="utf-8")
        return env.steam_info(self.manifest)

    def test_download_and_target_do_not_prove_an_installed_build(self):
        self.assertIsNone(self.make_manifest(123)["installed_build"])
        (self.root / "MonsterHunterWilds.exe").touch()
        self.assertIsNone(self.make_manifest(0)["installed_build"])
        info = self.make_manifest(123)
        self.assertEqual(info["installed_build"], 123)
        self.assertNotIn("OMIT_ME", str(info))

    def test_previous_log_and_old_export(self):
        (self.root / "re2_framework_log.prev.txt").write_text(
            f"Commit hash: {env.REVISION}\n", encoding="utf-8")
        (self.root / env.DUMP.name).write_bytes(b"{}")
        info = env.session_info(self.root, self.make_manifest(123), True)
        self.assertNotIn("commit", info)
        self.assertTrue(info["predates_game_update"])
        self.assertIn("sha256", info["export"])

    def test_current_log_matches_game_path(self):
        log = self.root / "re2_framework_log.txt"
        log.write_text(f"[info] Commit hash: {env.REVISION}\n[info] Current game path: {self.root}\n"
                       "[info] Unrelated value OMIT_ME\n", encoding="utf-8")
        info = env.session_info(self.root, self.make_manifest(123))
        self.assertTrue(info["path_matches"])
        self.assertEqual(info["commit"], env.REVISION)
        self.assertNotIn("OMIT_ME", str(info))

    def test_incorrect_release_is_rejected(self):
        invalid = self.folder / "not-release.zip"
        invalid.write_bytes(b"{}")
        with self.assertRaisesRegex(ValueError, "未匹配"):
            env.official_info(invalid)
