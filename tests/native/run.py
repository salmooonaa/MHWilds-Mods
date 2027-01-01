"""Optional offline REF binding checks. Run with python -m tests.native.run from the root."""
from contextlib import closing
from pathlib import Path
import re
import sqlite3
import subprocess
import tarfile
import tempfile
import unittest

from tests import test_armor, test_hp_mod, test_meal, test_vfx
from tests.simulate import CASES
from tests.test_bundle_session import catalog
from tools import build_fmm_zips as fmm, search_dump as sd


HERE = Path(__file__).resolve().parent
LOCAL = sd.ROOT / ".local"
HEADERS = LOCAL / "ref-compat-01482"
LUA = LOCAL / "lua-5.4.3/src"
TARBALL = sd.ROOT / "refs/official/lua-5.4.3.tar.gz"
PINNED = {
    HEADERS / "sol/sol.hpp": "921ee76484e3f1e1e8b5c4dba617c3df979f6addd70d00ab2257a847df9f69ae",
    HEADERS / "sol/config.hpp": "0a9d360952d9c24ec81a8280d9c121438ed940abf8ffcb90245fc5f889a39554",
    HEADERS / "sol/forward.hpp": "af7edc671ba5fbab971ae01eda55cc390dfc32d44cbf09b1684f79dfc5c5db5a",
    HEADERS / "LICENSE.txt": "62010568a7bc46aeb0adfb09a30a5f65de108df5a57c717b5c8ecab06db36b7a",
    TARBALL: "f8612276169e3bfcbcfb8f226195bfc6e466fe13042f1076cbde92b7ec96bbfb",
}


def build(directory):
    for path, expected in PINNED.items():
        if sd.sha256(path) != expected:
            raise ValueError(f"离线编译输入摘要不匹配 {path}")
    sources = []
    with tarfile.open(TARBALL) as archive:
        for item in archive:
            path = LUA / Path(item.name).name
            if path.suffix not in {".c", ".h"} or not item.name.startswith("lua-5.4.3/src/"):
                continue
            if path.read_bytes() != archive.extractfile(item).read():
                raise ValueError(f"本地 Lua 源码与官方包不一致 {path}")
            if path.suffix == ".c" and path.name not in ("lua.c", "luac.c"):
                sources.append(path)
    subprocess.run(["gcc.exe", "-std=gnu99", "-O2", "-DLUA_COMPAT_5_3", "-c", *sources],
                   cwd=directory, check=True, timeout=120)
    exe = directory / "bridge.exe"
    subprocess.run(["g++.exe", "-std=c++20", "-O0", "-Wno-template-body", "-DNDEBUG", "-DLUA_COMPAT_5_3",
                    "-I", HEADERS, "-I", LUA, "-static", "-s", "-Wa,-mbig-obj", "-Wl,--no-insert-timestamp",
                    HERE / "host.cpp", *(directory / p.with_suffix(".o").name for p in sources), "-o", exe],
                   cwd=directory, check=True, timeout=180)
    return exe


def verify_faults(exe, db):
    total = 0
    for key, (name, runner, metadata) in CASES.items():
        script = fmm.MODS / name / fmm.members(name)[1]
        result = subprocess.run([exe, "-E", runner, script, "faults"], cwd=sd.ROOT,
                                input=metadata(db), capture_output=True, encoding="utf8",
                                errors="replace", timeout=60)
        trials = re.findall(r"^FAULT \w+ operations=\d+ trials=(\d+)$", result.stdout, re.M)
        if result.returncode or not trials or "PASS faults" not in result.stdout:
            raise RuntimeError(f"{key} 故障模拟失败\n{result.stdout}\n{result.stderr}")
        print(result.stdout, end="")
        total += sum(map(int, trials))
    print(f"PASS native fault trials={total}")


def verify(exe):
    with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
        sd.verify(db, sd.DUMP)
        data = "\n".join(catalog(db)) + "\n"
        verify_faults(exe, db)
    scripts = [fmm.MODS / name / fmm.members(name)[1] for name in fmm.NAMES]
    smoke = subprocess.run([exe, "--smoke", HERE / "smoke.lua", *scripts],
                           input=data, cwd=sd.ROOT, capture_output=True, encoding="utf8", timeout=30)
    print(smoke.stdout, end="")
    if smoke.returncode or "PASS native null callbacks=42" not in smoke.stdout:
        raise RuntimeError(smoke.stderr or "四包初始化或空指针回调测试失败")
    suite = unittest.TestSuite()
    for module, cls in ((test_hp_mod, test_hp_mod.HpModTests), (test_armor, test_armor.ArmorRuntimeTests),
                        (test_meal, test_meal.BindingTests), (test_vfx, test_vfx.VfxRuntimeTests)):
        module.LUA = exe
        suite.addTests(unittest.defaultTestLoader.loadTestsFromTestCase(cls))
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    return int(not result.wasSuccessful() or bool(result.skipped))


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(dir=LOCAL, prefix="native-") as tmp:
        raise SystemExit(verify(build(Path(tmp))))
