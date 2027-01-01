"""Compare the 0.1.2 baseline and the current ZIPs under identical fault scenarios."""
from argparse import ArgumentParser
from contextlib import closing
import json
from pathlib import Path
import sqlite3
import subprocess
import tempfile
from zipfile import ZipFile

from tests.simulate import CASES
from tools import build_fmm_zips as fmm
from tools import search_dump as sd

BASELINE = sd.ROOT / ".local/baseline-0.1.2"
# Only scenarios whose triggering operation exists on both branches.
SCENARIOS = {
    "hp": (
        "holder_swap recycled_id late_table late_get detached pre_toggle stale_telemetry "
        "detached_access"
    ).split(),
    "armor": (
        "build_again reload_series late_dlc late_disable late_slot late_map late_overview worker_dlc "
        "swap_warning stale_decide late_row partial_link late_permission preview_changed "
        "same_tick_ready late_reopen"
    ).split(),
    "meal": (
        "preview_updated preview_ready late_recipe late_pool late_stats stale_failure preset_changed "
        "nested_expiry cook_expiry late_readback lost_master broken_draft aborted_preview "
        "invalidated_preview confirmation_ui_error"
    ).split(),
    "vfx": (
        "loop_disable loop_resize loop_rebind loop_idle throttle_empty throttle_unrelated "
        "throttle_restart throttle_main mid_get mid_list new_sound late_param late_request "
        "same_frame stale_stack loop_serial lost_hit_post lost_expert_post dead_container "
        "loop_capacity loop_shared fresh_attack layer_handoff"
    ).split(),
}


def compare(lua, directory, db, key, manifest):
    name, fixture, metadata = CASES[key]
    data = metadata(db)
    member = fmm.members(name)[1]
    rows = []
    current = fmm.metadata((fmm.MODS / name / "modinfo.ini").read_bytes(), name)["version"]
    for root in (BASELINE, sd.ROOT):
        package = fmm.load_package(name, root / "mods")
        archive = root / "dist" / package.filename
        digest = fmm.verify_archive(package, archive)
        if root == BASELINE and (package.version != "0.1.2" or manifest["dist/" + package.filename] != digest):
            raise ValueError(f"旧版压缩包与备份记录不符 {archive}")
        path = directory / name / package.version
        path.mkdir(parents=True)
        script = path / (name + ".lua")
        with ZipFile(archive) as bundle:
            script.write_bytes(bundle.read(member))
        if script.read_bytes() != package.files[member]:
            raise ValueError(f"脚本内容与校验结果不符 {name}")
        # Only the fixture's expected menu/log version changes. Never edit the mod.
        mock = path / fixture.name
        text = fixture.read_text(encoding="utf8").replace(current, package.version)
        mock.write_text(text, encoding="utf8")
        for case in SCENARIOS[key]:
            result = subprocess.run([lua, "-E", mock, script, case], input=data, cwd=sd.ROOT,
                                    encoding="utf8", errors="replace", capture_output=True, timeout=30)
            passed = result.returncode == 0 and "PASS " + case in result.stdout
            detail = (result.stdout + result.stderr).split("stack traceback:")[0]
            rows.append(dict(key=key, version=package.version, digest=digest, case=case, passed=passed,
                             detail=detail.replace(str(mock), "fixture")[-300:].strip()))
        count = sum(row["passed"] for row in rows if row["version"] == package.version)
        print(f"{key} {package.version} {count}/{len(SCENARIOS[key])}", flush=True)
    return rows


def main():
    parser = ArgumentParser(description="对照本机 0.1.2 备份和当前安装包。仅供离线回归。")
    parser.add_argument("--native", action="store_true", help="编译并使用 C++ 指针及对象模拟器")
    args = parser.parse_args()
    index = BASELINE / "SHA256.json"
    if not index.is_file():
        parser.error("未找到 0.1.2 备份，请改用 python -m tests.simulate 复查当前版本。")
    manifest = json.loads(index.read_text(encoding="utf8"))
    results = []
    with tempfile.TemporaryDirectory(dir=sd.ROOT / ".local", prefix="paired-") as tmp:
        directory = Path(tmp)
        if args.native:
            from tests.native.run import build

            lua = build(directory)
        else:
            from tools.check_lua import DEFAULT_LUAC

            lua = DEFAULT_LUAC.with_name("lua.exe")
        with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            sd.verify(db, sd.DUMP)
            for key in CASES:
                results.extend(compare(lua, directory, db, key, manifest))
    label = "native" if args.native else "lua"
    report = sd.ROOT / ".local" / f"compare-0.1.2-{label}.json"
    report.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf8")
    failures = [row for row in results if not row["passed"] and row["version"] != "0.1.2"]
    print(f"结果保存在 {report}")
    if failures:
        raise SystemExit("\n".join(f"{row['key']} {row['case']} {row['detail']}" for row in failures))


if __name__ == "__main__":
    main()
