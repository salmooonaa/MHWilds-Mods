"""Replay continuous offline journeys against the four verified FMM scripts."""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
import os
from pathlib import Path
import sqlite3
import subprocess
import tempfile
from zipfile import ZipFile

from tests import test_armor, test_hp_mod, test_meal, test_vfx
from tools import build_fmm_zips as fmm
from tools import search_dump as sd

CASES = {
    "hp": (test_hp_mod.NAME, test_hp_mod.MOCK, test_hp_mod.fixture),
    "armor": (test_armor.NAME, test_armor.MOCK, test_armor.declarations),
    "meal": (test_meal.NAME, test_meal.HARNESS, test_meal.fixture),
    "vfx": (test_vfx.NAME, test_vfx.MOCK, test_vfx.fixture),
}


def script_path(name, directory, source):
    member = fmm.members(name)[1]
    if source:
        return fmm.MODS / name / member
    package = fmm.load_package(name)
    archive = fmm.DIST / package.filename
    digest = fmm.verify_archive(package, archive)
    print(f"ZIP {name} v{package.version} sha256={digest}", flush=True)
    path = directory / member
    path.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(archive) as bundle:
        path.write_bytes(bundle.read(member))
    if path.read_bytes() != package.files[member]:
        raise ValueError(f"{name} 解包后的脚本与源码不一致")
    return path


def replay(lua, key, script, metadata, seed, steps, reloads):
    env = dict(os.environ, MHW_SIM_SEED=str(seed), MHW_SIM_STEPS=str(steps), MHW_SIM_RELOADS=str(int(reloads)))
    command = [lua, "-E", CASES[key][1], script, "journey"]
    try:
        result = subprocess.run(command, env=env, cwd=sd.ROOT, input=metadata, encoding="utf8",
                                errors="replace", capture_output=True, timeout=max(30, steps // 40))
    except subprocess.TimeoutExpired as exc:
        raise RuntimeError(f"{key} seed={seed} steps={steps} 超时") from exc
    header = f"SESSION {key} seed={seed} steps={steps} "
    lines = result.stdout.splitlines()
    reports = [line for line in lines if line.startswith(header)]
    if result.returncode or len(reports) != 1 or not any(s.startswith("PASS journey") for s in lines):
        raise RuntimeError(f"{key} seed={seed} steps={steps}\n{(result.stdout + result.stderr)[-2000:]}")
    counts = Counter()
    for entry in reports[0][len(header):].split():
        label, value = entry.split("=")
        counts[label] += int(value)
    if not reloads and counts["reload"]:
        raise RuntimeError(f"{key} seed={seed} 长会话中发生了意外重载")
    return key, counts


def main():
    parser = argparse.ArgumentParser(description="从已校验的四个安装包离线模拟连续操作。")
    parser.add_argument("--mod", choices=CASES, help="只复跑一个模组")
    parser.add_argument("--first-seed", type=int, default=8023)
    parser.add_argument("--seeds", type=int, default=4)
    parser.add_argument("--steps", type=int, default=600, help="每个模组每轮的操作步数")
    parser.add_argument("--jobs", type=int, choices=range(1, 5), default=2)
    parser.add_argument("--source", action="store_true", help="开发中直接测源码，跳过压缩包")
    parser.add_argument("--native", action="store_true", help="使用项目的 C++ 指针参数模拟器")
    parser.add_argument("--no-reload", action="store_true", help="整轮保留脚本状态，跳过模拟重载")
    opts = parser.parse_args()
    if min(opts.first_seed, opts.seeds, opts.steps) < 1 or opts.first_seed + opts.seeds > 2147483647:
        parser.error("种子及轮数必须为正数，最后一个种子须小于 2147483647")
    if opts.steps > 10000:
        parser.error("单轮最多 10000 步，请增加种子数以限制合成对象的内存用量")
    keys = [opts.mod] if opts.mod else list(CASES)
    seeds = range(opts.first_seed, opts.first_seed + opts.seeds)
    with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
        sd.verify(db, sd.DUMP)
        metadata = {key: CASES[key][2](db) for key in keys}
    with tempfile.TemporaryDirectory(dir=sd.ROOT / ".local", prefix="play-") as folder:
        directory = Path(folder)
        scripts = {key: script_path(CASES[key][0], directory, opts.source) for key in keys}
        lua = test_hp_mod.LUA
        if opts.native:
            from tests.native.run import build

            lua = build(directory)
        print(f"SIM {lua.name} seeds={seeds.start}..{seeds.stop-1} steps={opts.steps} "
              f"input={'source' if opts.source else 'zip'} reloads={not opts.no_reload}", flush=True)
        totals = {key: Counter() for key in keys}
        jobs = ((lua, key, scripts[key], metadata[key], seed, opts.steps, not opts.no_reload)
                for seed in seeds for key in keys)
        with ThreadPoolExecutor(max_workers=opts.jobs) as pool:
            for key, counts in pool.map(lambda job: replay(*job), jobs):
                totals[key].update(counts)
        for key, counts in totals.items():
            print(f"{key} " + " ".join(f"{label}={counts[label]}" for label in sorted(counts)))
        sessions = len(keys) * opts.seeds
        print(f"PASS sessions={sessions} total_steps={sessions * opts.steps}")


if __name__ == "__main__":
    main()
