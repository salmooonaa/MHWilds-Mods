from contextlib import redirect_stderr
from io import StringIO
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

from tools import check_lua


SCRIPT = Path(check_lua.__file__).resolve()


class LuaCheckTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)

    def run_check(self, *args):
        return subprocess.run(
            [sys.executable, SCRIPT, *args],
            cwd=self.root,
            capture_output=True,
            encoding="utf-8",
            timeout=30,
        )

    def test_parses_lua54_without_execution_or_output_files(self):
        path = self.root / "语法 检查.lua"
        path.write_text(
            'local message <const> = "已执行"\n'
            'assert(io.open("side-effect", "w")):write(message):close()\n'
            'error("must never execute")\n',
            encoding="utf-8",
        )
        result = self.run_check(path)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(path.name, result.stdout)
        self.assertIn("1/1", result.stdout)
        self.assertEqual(list(self.root.iterdir()), [path])

    def test_reports_all_files_including_errors(self):
        (self.root / "broken.lua").write_bytes(b"local a = 1\nlocal = 2")
        (self.root / "good.lua").write_bytes(b"return 1")
        result = self.run_check("broken.lua", "absent.lua", "good.lua")
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("broken.lua", result.stderr)
        self.assertIn("stdin:2:", result.stderr)
        self.assertIn("absent.lua", result.stderr)
        self.assertIn("good.lua", result.stdout)
        self.assertIn("1/3", result.stdout)

    def test_rejects_truncated_text_and_bytecode(self):
        (self.root / "truncated.lua").write_bytes(b"return 1\x1alocal =")
        (self.root / "binary.lua").write_bytes(b"\x1bLua\x54")
        result = self.run_check("truncated.lua", "binary.lua")
        self.assertEqual(result.returncode, 1)
        self.assertIn("0/2", result.stdout)

    def test_version_mismatch_fails_before_parsing(self):
        with patch.object(check_lua, "parse", return_value="Lua 5.4.30") as parse:
            with redirect_stderr(StringIO()):
                self.assertEqual(check_lua.check_files([self.root / "sample.lua"]), 2)
            parse.assert_called_once_with(check_lua.DEFAULT_LUAC, b"", "-v")

    def test_missing_compiler_never_uses_path(self):
        result = self.run_check("--luac", "not-found.exe", "test.lua")
        self.assertEqual(result.returncode, 2)
        self.assertIn("not-found.exe", result.stderr)

    def test_empty_batch_cannot_pass(self):
        with redirect_stderr(StringIO()):
            self.assertEqual(check_lua.check_files([]), 2)


if __name__ == "__main__":
    unittest.main()
