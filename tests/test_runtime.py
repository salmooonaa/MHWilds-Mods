"""Exercise the end-user checker without executing scripts or opening a game installation."""
from pathlib import Path
import os
import tempfile
import unittest
from unittest.mock import patch

from tools import check_runtime as runtime
from tools.check_runtime import HP, ARMOR, MEAL, VFX, fmm


class RuntimeTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.game = Path(tmp.name) / "common/MonsterHunterWilds"
        self.fallback = Path(tmp.name) / "AppData/REFramework/MonsterHunterWilds"
        self.game.mkdir(parents=True)
        self.info = dict(installed_build=26623353, last_updated=0)
        self.log = self.game / runtime.LOG
        self.version = fmm.metadata((fmm.MODS / HP / "modinfo.ini").read_bytes(), HP)["version"]

    def install(self, name=HP, root=None, other=None, probe=False):
        member = fmm.members(name)[1]
        src = fmm.MODS / name / member
        if probe:
            phase = fmm.NAMES.index(name) + 1
            src = fmm.ROOT / "probes" / f"phase{phase}" / (name + ".lua")
        p = (root or self.game) / member
        if other:
            p = p.parent / other
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(src.read_bytes())
        os.utime(p, (1_600_000_000,) * 2)
        return p

    def head(self, root=None):
        return [f"Current game path: {self.game}",
                f"[ScriptRunner] Creating directories {(root or self.game) / runtime.AUTORUN}",
                "[ScriptRunner] Loading scripts..."]

    def write(self, *lines, path=None):
        (path or self.log).write_text("".join(
            f"[2026-12-31 18:10:23.942] [REFramework] [info] {line}\n" for line in lines), encoding="utf8")

    def boot(self, name=HP, state="queued"):
        return f"[Lua] [{name}] BOOT v={self.version} state={state} hooks=2"

    def observed(self, name=HP, detail="changed calls=2 checked=1 changed=1"):
        return f"[Lua] [{name}] CHECK v={self.version} state=observed code={detail}"

    def output(self, path=None):
        return "\n".join(runtime.report(self.info, [self.game, self.fallback], path))

    def test_absence_is_not_a_pass_and_only_current_log_is_automatic(self):
        self.assertIn("从 dist 导入", self.output())
        self.install()
        old = self.game / "re2_framework_log.prev.txt"
        self.write(*self.head(), self.boot(), self.observed(), path=old)
        report = self.output()
        self.assertIn("尚无可用", report)
        self.assertIn("缺少中文字体", report)
        self.assertNotIn("写入后已回读", report)
        self.assertIn("写入后已回读", self.output(old))

    def test_lua_error_or_unreadable_neighbors_do_not_hide_other_mods(self):
        self.install(HP)
        self.install(ARMOR)
        self.write(*self.head(), self.boot(), self.observed(), self.boot(ARMOR),
                   f"[error] ...\\autorun\\{HP}.lua:72: private-error",
                   f"[error] ...\\autorun\\other_{ARMOR}.lua:12: unrelated")
        out = self.output()
        self.assertEqual(out.count("Lua 报错"), 1)
        self.assertNotIn("private-error", out)
        self.assertNotIn("写入后已回读", out)
        self.assertIn(runtime.WAIT[ARMOR], out)
        path = self.game / runtime.AUTORUN / "private-script.lua"
        path.touch()
        read = Path.open

        def restricted(p, *args, **kwargs):
            if p == path or p.name == ARMOR + ".lua":
                raise PermissionError()
            return read(p, *args, **kwargs)

        with patch.object(Path, "open", restricted):
            out = self.output()
        self.assertIn("无法排除重复加载", out)
        self.assertIn("同名脚本无法读取", out)
        self.assertNotIn(path.name, out)
        self.assertIn("Lua 报错", out)

    def test_session_reset_and_multiple_scripts(self):
        for name in fmm.NAMES:
            self.install(name)
        self.write(*self.head(), self.boot(), self.observed(), "[HookManager] Failed to hook function for 'old'",
                   *self.head(), self.boot(), self.boot(ARMOR), self.boot(MEAL), self.boot(VFX),
                   self.observed(ARMOR, "extended queries=4 extended=2"),
                   self.observed(MEAL, "submitted submitted=1 verify=match"),
                   self.observed(VFX, "iterator matched=3 reduced=0"))
        out = self.output()
        for text in ("只确认脚本已请求挂接", "判定 4", "补全 2", "四项相符", "未收到分层回调"):
            self.assertIn(text, out)
        self.assertNotIn("写入后已回读", out)
        self.assertNotIn("条挂接失败", out)

    def test_multiple_versions_disabled_and_unrelated_hook_failures(self):
        for name in fmm.NAMES:
            self.install(name)
        self.write(*self.head(), self.boot(), self.observed().replace(self.version, "0.0.1"),
                   self.boot(ARMOR, "off"), self.boot(MEAL, "config"), self.boot(VFX),
                   f"[{VFX}] disabled at startup: not shown",
                   "[HookManager] Failed to hook function for 'MoveNext'")
        report = self.output()
        self.assertIn("日志版本与工作区不同", report)
        self.assertIn("开关关闭", report)
        self.assertIn("配置异常", report)
        self.assertIn("初始化失败", report)
        self.assertIn("1 条挂接失败", report)
        self.assertNotIn("写入后已回读", report)
        self.assertNotIn("not shown", report)

    def test_late_observations_qualify_a_successful_write(self):
        for name in fmm.NAMES:
            self.install(name)
        self.write(*self.head(), *(self.boot(name) for name in fmm.NAMES),
                   self.observed(HP, "changed boss=3 bossChanged=2 apply=before"),
                   self.observed(ARMOR, "verify confirmed=4 wear=5"),
                   self.observed(MEAL, "expired submitted=0"),
                   self.observed(VFX, "no_instance unconfirmed=1 reduced=0"))
        out = self.output()
        for phrase in ("结算前档位已改变", "大型调整 2", "检查穿搭后再保存", "确认超时", "未核实返回实例"):
            self.assertIn(phrase, out)

    def test_interrupted_reset_discards_the_previous_session(self):
        self.install()
        self.install(root=self.fallback)
        for line in ("[ScriptRunner] Module path MonsterHunterWilds.exe",
                     f"[ScriptRunner] Creating directories {self.fallback / runtime.AUTORUN}"):
            with self.subTest(line=line):
                self.write(*self.head(), self.boot(), self.observed(), line)
                self.assertNotIn("写入后已回读", self.output())

    def test_locked_log_still_checks_packages(self):
        self.install()
        self.write(*self.head(), self.boot(), self.observed())
        with patch.object(runtime, "read_log", side_effect=PermissionError("synthetic lock")):
            out = self.output()
        self.assertIn("日志无法读取", out)
        self.assertIn("脚本一致", out)
        self.assertNotIn("写入后已回读", out)

    def test_unreadable_font_or_script_does_not_hide_other_diagnostics(self):
        for name in (HP, ARMOR, MEAL):
            self.install(name)
        self.write(*self.head(), *(self.boot(name) for name in (HP, ARMOR, MEAL)),
                   self.observed(HP, "changed apply=session"), self.observed(ARMOR, "worn confirmed=1"),
                   self.observed(MEAL, "submitted verify=match"))
        font = self.game / fmm.members(HP)[2]
        font.parent.mkdir(parents=True)
        font.touch()
        digest = runtime.env.sha256

        def locked(path):
            if path == font or path == self.game / fmm.members(ARMOR)[1]:
                raise PermissionError()
            return digest(path)

        with patch.object(runtime.env, "sha256", locked):
            out = self.output()
        for text in ("字体无法读取", "所属任务或身份已变化", "无法核对脚本", "两随机槽启用"):
            self.assertIn(text, out)
        self.assertNotIn("确认结束时已回读补穿", out)

    def test_font_installed_after_load_needs_a_cold_restart(self):
        self.install()
        self.write(*self.head(), self.boot())
        member = fmm.members(HP)[2]
        font = self.game / member
        font.parent.mkdir(parents=True)
        font.write_bytes((fmm.MODS / HP / member).read_bytes())
        os.utime(font, (1_900_000_000,) * 2)
        self.assertIn("字体较上次加载更新", self.output())
        os.utime(font, (1_600_000_000,) * 2)
        self.assertNotIn("字体较上次加载更新", self.output())

    def test_real_probe_and_renamed_duplicate_detection(self):
        for name in fmm.NAMES:
            self.install(name)
            self.install(name, other=f"old_{name}.lua")
            self.install(name, other=f"probe_{name}.lua", probe=True)
        self.write(*self.head(), self.boot(), self.observed())
        report = self.output()
        self.assertEqual(report.count("多份成品"), 4)
        self.assertEqual(report.count("同名只读探针"), 4)
        self.assertNotIn("写入后已回读", report)

    def test_uppercase_extension_nested_text_and_old_code(self):
        self.install(HP, other="copy.LUA")
        self.install(ARMOR, other=ARMOR + ".lua.txt")
        self.install(MEAL, other=MEAL + "/" + MEAL + ".lua")
        self.install(VFX).write_bytes(b"modified")
        out = self.output()
        self.assertIn("小写 .lua", out)
        self.assertEqual(out.count("层级或扩展名错误"), 2)
        self.assertIn("旧版或已修改", out)

    def test_log_fallback_and_wrong_game_path(self):
        self.install()
        self.fallback.mkdir(parents=True)
        other = self.fallback / runtime.LOG
        self.write(*self.head(), self.boot(), self.observed())
        os.utime(self.log, (1_600_000_000,) * 2)
        self.write(*self.head(self.fallback), self.boot(), self.observed(), path=other)
        self.assertIn("上次未从此目录自动加载", self.output())
        self.assertNotIn("写入后已回读", self.output())
        self.install(root=self.fallback)
        self.assertIn("写入后已回读", self.output())
        self.write(*self.head(), "Current game path: E:/Another", self.boot(), self.observed(), path=other)
        self.assertIn("另一个游戏目录", self.output(other))
        self.assertNotIn("写入后已回读", self.output(other))

    def test_stale_log_after_upgrade_or_game_update(self):
        target = self.install()
        self.write(*self.head(), self.boot(), self.observed())
        os.utime(target, (1_900_000_000,) * 2)
        self.assertIn("脚本较上次加载更新", self.output())
        self.assertNotIn("写入后已回读", self.output())
        self.info["last_updated"] = 1_900_000_000
        self.assertIn("日志早于本次游戏更新", self.output())
        self.assertNotIn("写入后已回读", self.output())

    def test_no_mutation_execution_or_unrelated_log_output(self):
        self.install()
        marker = self.game / "secret"
        (self.game / runtime.AUTORUN / "unrelated.lua").write_text(f'io.open("{marker.as_posix()}","w")', encoding="ascii")
        self.write(*self.head(), f"[ScriptState] Running script {self.game / fmm.members(HP)[1]}...",
                   "secret-message", f"[{HP}] secret-message", "[Other] unrelated")
        snapshot = lambda: [(p, p.stat().st_mtime_ns, p.read_bytes()) for p in self.game.rglob("*") if p.is_file()]
        before = snapshot()
        report = self.output()
        self.assertEqual(before, snapshot())
        self.assertFalse(marker.exists())
        self.assertNotIn("secret-message", report)
        self.assertIn("尝试运行", report)

    def test_missing_script_header_and_indeterminate_status(self):
        self.install()
        self.write(*self.head(), self.observed())
        self.assertIn("未见本包启动", self.output())
        self.write("[ScriptRunner] Loading scripts...", self.boot(), self.observed())
        self.assertIn("目录无法核实", self.output())
        self.assertNotIn("写入后已回读", self.output())
