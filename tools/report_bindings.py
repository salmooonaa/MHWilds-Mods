"""Run via python -m tools.report_bindings from the repo root. Audit actual Lua startup lookups."""
import argparse
from collections import Counter, defaultdict
from contextlib import closing
import json
import sqlite3
from pathlib import Path

from tests.test_bundle_session import run_session
from tools import build_fmm_zips as fmm
from tools import compare_enums as enums
from tools import report_symbols as report
from tools import search_dump as sd

TARGET = sd.ROOT/"docs/evidence/release.md"


def evidence(db, paths):
    lookups = set()
    bound = run_session(db, paths, lookups)
    hooked = {(package, row["pointer"]) for package, row in bound}
    rows, enumerations = defaultdict(list), defaultdict(set)
    for package, kind, owner, key in sorted(lookups):
        if kind == "enum":
            enumerations[package].add(owner)
            continue
        matches = [r for r in sd.search(db, owner=owner, section=kind, name=key.split("(")[0], limit=0)
                   if kind != "methods" or r["prototype"] == key]
        if len(matches) != 1:
            raise ValueError(f"{package} 缺失或存在歧义 {owner}.{key}")
        row = matches[0]
        if kind == "methods" and (not report.address(row) or "!" in key):
            raise ValueError(f"{package} 无法绑定 {owner}.{key}")
        if kind == "fields":
            typ = next(sd.search(db, owner=owner, section="type", limit=1))
            if typ["details"].get("parent") == "System.Enum":
                enumerations[package].add(owner)
                if "Literal" in row["details"].get("flags", ""):
                    continue
        rows[package].append(row)

    checked = set.union(*enumerations.values())
    local = enums.parse_header(enums.HEADER)
    if checked - local.keys():
        raise ValueError(f"本机缺少 {checked - local.keys()}")
    matched = {name: local[name] for name in checked}
    tally = Counter(item[2] for item in enums.compare(db, matched))
    if set(tally) - {"exact", "signed"}:
        raise ValueError(f"有未核对的枚举 {tally}")
    counts = report.address_counts(db, {"all": rows})
    if len(hooked) != 42 or {r["pointer"] for _, r in bound} - {r["pointer"] for g in rows.values() for r in g}:
        raise ValueError("挂接清单与脚本不一致")
    for _, row in bound:
        if counts[report.address(row)] != 1 or any(p.get("modifier") or "Out" in p.get("flags","")
                                                   for p in row["details"].get("params", [])):
            raise ValueError(f"非独立入口或有引用参数 {row['pointer']}")
    return rows, hooked, counts, enumerations, matched, tally


def render(db, paths):
    rows, hooked, counts, enumerations, matched, tally = evidence(db, paths)
    totals = Counter(r["section"] for g in rows.values() for r in g)
    intro = (
        f"四个脚本共请求 {len(hooked)} 个独立挂接入口，含首次启用训练场日志时的 8 个。"
        f"对照 {totals['methods']} 项方法、{totals['fields']} 项非枚举常量的字段绑定，按包计数。"
        f"脚本取值或遍历的枚举共 {len(matched)} 组，去重后 {sum(tally.values())} 项，"
        f"其中 {tally['signed']} 项需按声明的有符号宽度还原。"
    )
    lines = ["# 发布脚本的签名与本机枚举核对", "", intro, "",
             "通过 [Lua 离线装载](../../tests/bundle_session.lua)记录发布脚本实际请求的声明，"
             "覆盖初始化与首次开启抓包。对照[指定类型库](../Phase0-来源.json)和本机枚举头文件。"
             "表中同址数包含该声明自身。每个 Hook 在第三方库中均有唯一非零入口。"
             "函数是否内联、游戏是否经过该分支及 REF 是否成功注册仍需运行时证据。", "",
             "本机行号指向 `refs/Enums_Internal.hpp`。表中 JSON Pointer 从 `refs/il2cpp_dump.json` 根开始。"
             "完整候选清单另见 [Phase 0](../Phase0-进度.md)。", ""]
    for pkg, path in zip(fmm.NAMES, paths):
        def is_hook(row):
            return (pkg, row["pointer"]) in hooked
        lines += ["## " + report.code(pkg), "", f"Lua SHA-256 为 {report.code(sd.sha256(Path(path)))}。"]
        for label, members in (
            ("挂接入口", [r for r in rows[pkg] if is_hook(r)]),
            ("调用方法", [r for r in rows[pkg] if r["section"] == "methods" and not is_hook(r)]),
            ("访问字段", [r for r in rows[pkg] if r["section"] == "fields"]),
        ):
            lines += ["", f"### {label}（{len(members)}）", "",
                      "| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |", "|---|---|---|---|"]
            lines.extend("| " + report.code(r["owner"]) + " " + report.describe(r, counts) for r in members)
        lines += ["", "### 本机枚举", "", "| 名称 | 起始行 | 核对项数 |", "|---|---:|---:|"]
        for owner in sorted(enumerations[pkg]):
            start, values = matched[owner]
            lines.append(f"| {report.code(owner)} | {start} | {len(values)} |")
        lines.append("")
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    paths = [fmm.MODS / n / fmm.members(n)[1] for n in fmm.NAMES]
    recorded = json.loads((sd.ROOT/"docs/Phase0-来源.json").read_text(encoding="utf8"))
    with closing(sqlite3.connect(sd.INDEX.as_uri()+"?mode=ro", uri=True)) as db:
        meta = sd.verify(db, sd.DUMP, full=True)
        if (meta["sha256"] != recorded["third_party"]["dump_sha256"]
                or sd.sha256(enums.HEADER) != recorded["local"]["header_sha256"]):
            raise ValueError("类型库或本机枚举与来源记录不一致")
        text = render(db, paths)
    if args.check:
        if text != TARGET.read_text(encoding="utf8"):
            raise ValueError("发布绑定报告已过期")
    else:
        TARGET.write_text(text, encoding="utf-8", newline="\n")
    print(text.splitlines()[2])


if __name__ == "__main__":
    main()
