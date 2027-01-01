"""Render reviewed Phase 0 selections, including every overload and the original JSON Pointers."""

from collections import Counter
from contextlib import closing
import json
import re
import sqlite3

if __package__:
    from . import search_dump as sd
else:
    import search_dump as sd


DOCS = sd.ROOT / "docs"
TOPICS = {"hp": "怪物血量", "armor": "外观幻化", "meal": "随机猫饭技能", "vfx": "属性特效"}
SECTIONS = {"methods": "方法", "fields": "字段", "properties": "属性"}


def unique(pairs):
    data = {}
    for key, value in pairs:
        if key in data:
            raise ValueError(f"清单重复键 {key}")
        data[key] = value
    return data


def select_rows(db, selection):
    result = {}
    for owner, choices in selection.items():
        available = list(sd.search(db, owner=owner, limit=0))
        info = next((row for row in available if row["section"] == "type"), None)
        if not info:
            raise ValueError(f"类型未找到 {owner}")
        rows = [info]
        for section, names in choices.items():
            if section not in SECTIONS or not isinstance(names, list) or len(set(names)) != len(names):
                raise ValueError(f"无效或重复的成员清单 {owner}/{section}")
            for name in names:
                matches = [row for row in available if row["section"] == section and row["name"] == name]
                if not matches:
                    raise ValueError(f"成员未找到 {owner}/{section}/{name}")
                rows.extend(matches)
        result[owner] = rows
    return result


def address(row):
    value = row["details"].get("function", "")
    return int(value, 16) if isinstance(value, str) and re.fullmatch(r"(?:0[xX])?[0-9a-fA-F]+", value) else 0


def address_counts(db, groups):
    chosen = {address(r) for group in groups.values() for rows in group.values()
              for r in rows if r["section"] == "methods"} - {0}
    counts = Counter()
    for raw, in db.execute("SELECT json_extract(details,'$.function') FROM symbols WHERE section='methods'"):
        if raw and isinstance(raw, str) and re.fullmatch(r"(?:0[xX])?[0-9a-fA-F]+", raw):
            n = int(raw, 16)
            if n in chosen:
                counts[n] += 1
    if chosen != set(counts):
        raise ValueError("地址计数与所选条目不符")
    return counts


def code(value):
    return "`` " + str(value).replace("|", "\\|") + " ``"


def parameter_data(params):
    parts = []
    for i, param in enumerate(params):
        bits = [param[k] for k in ("name", "modifier", "flags") if param and param.get(k)]
        if bits:
            parts.append(f"P{i+1} " + " · ".join(map(code, bits)))
    return "，".join(parts)


def describe(row, counts):
    data, kind = row["details"], row["section"]
    notes = []
    flags = data.get("flags", "")
    if kind == "methods":
        prototype = row["prototype"] or row["name"] + "(?)"
        returns = data.get("returns") or {}
        label = code(prototype) + " → " + code(returns.get("type") or "?")
        is_static = "Static" in flags.split(" | ")
        has_this = "HasThis" in data.get("impl_flags", "").split(" | ")
        notes.append("静态" if is_static else ("实例" if has_this else "静态性待核"))
        n = address(row)
        notes.append(f"同址 {counts[n]}" if n else "无有效入口")
        notes.append(parameter_data(data.get("params") or []))
        for key in ("modifier", "flags"):
            if returns.get(key):
                notes.append("返回 " + code(returns[key]))
        if row["notes"]:
            notes.append(row["notes"])
    elif kind == "fields":
        label = code(row["name"]) + " → " + code(data.get("type") or "?")
        if "default" in data:
            label += " = " + code(sd.compact(data["default"]))
    else:
        label = code(row["name"])
        for key in ("getter", "setter"):
            if data.get(key):
                notes.append(key + " " + code(data[key]))
    if flags:
        notes.append(code(flags))
    return "| " + label + " | " + " · ".join(n for n in notes if n) + " | " + code(row["pointer"]) + " |"


def render(topic, group, counts, meta):
    all_rows = [row for rows in group.values() for row in rows]
    stats = Counter(r["section"] for r in all_rows)
    methods = [r for r in all_rows if r["section"] == "methods"]
    shared = sum(counts[address(r)] > 1 for r in methods)
    nulls = sum(not address(r) for r in methods)
    if len({r["pointer"] for r in all_rows}) != len(all_rows):
        raise ValueError("重复指针")
    lines = [
        f"# {TOPICS[topic]} · 导出原型与成员",
        "",
        f"共 {len(group)} 个声明类型，{len(methods)} 条方法，{stats['fields']} 个字段，"
        f"{stats['properties']} 个属性。方法中 {shared} 条与其他声明共用地址，{nulls} 条没有有效入口。",
        "",
        f"从[候选清单](../selection/{topic}.json)逐个精确查找并展开同名重载。"
        "同址数统计整个第三方 JSON 的 methods，含自身。即使只有一条，也要在本机排查桩函数、内联及实际调用情况。"
        "不把同址、抽象、零地址、未实例化泛型或未核准的引用参数直接用作全局 Hook。",
        "",
        "所有原型按导出顺序列出参数类型。P1 起的补充信息只列原件非空的参数名、修饰和标志。"
        "无 params 键时按零参候选显示。字段默认值保留导出原数，枚举符号位见本机比对。"
        "属性读写器是裸名。各行末列均为相对 JSON 根的 RFC 6901 指针。",
        "",
        f"来源为第三方 build-data，解压后 SHA-256 为 {code(meta['sha256'])}。实际导出者的 Build ID、REF 修订未确认。",
    ]
    for owner, rows in group.items():
        desc = rows[0]["details"]
        lines += ["", "## " + code(owner), "", "类型 " + code(rows[0]["pointer"]) +
                  "　父类 " + code(desc.get("parent", "未列出")) +
                  "　标志 " + code(desc.get("flags", "未列出"))]
        for kind, title in SECTIONS.items():
            selected = [row for row in rows[1:] if row["section"] == kind]
            if selected:
                lines += ["", f"| {title} | 声明与核对信息 | JSON Pointer |", "|---|---|---|"]
                lines.extend(describe(row, counts) for row in selected)
    return "\n".join(lines) + "\n"


def main():
    groups = {}
    with closing(sqlite3.connect(sd.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
        meta = sd.verify(db, sd.DUMP, full=True)
        for topic in TOPICS:
            path = DOCS / "selection" / (topic + ".json")
            selection = json.loads(path.read_text(encoding="utf-8-sig"), object_pairs_hook=unique)
            groups[topic] = select_rows(db, selection)
        counts = address_counts(db, groups)
        reports = {k: render(k, rows, counts, meta) for k, rows in groups.items()}
    out = DOCS / "evidence"
    out.mkdir(exist_ok=True)
    for topic, text in reports.items():
        (out / (topic + ".md")).write_text(text, encoding="utf-8", newline="\n")
        print(topic, text.splitlines()[2])


if __name__ == "__main__":
    main()
