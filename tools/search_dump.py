"""Index a local REFramework ObjectExplorer JSON dump and trace results to JSON Pointers."""

import argparse
from collections import Counter
from contextlib import closing
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
import sys
import tempfile

import ijson


ROOT = Path(__file__).resolve().parents[1]
DUMP = ROOT / "refs" / "il2cpp_dump.json"
INDEX = ROOT / ".local" / "il2cpp.sqlite3"
SCHEMA = 1
SECTIONS = ("methods", "fields", "properties", "reflection_methods", "reflection_properties")
# Search vocabulary only. These expressions do not assert the existence of any API.
PRESETS = {
    "host": ("quest|mission|session|network", "host|master|leader|solo|single|owner"),
    "hp": ("enemy|monster|quest|emparam|spawn", "hp|vital|life|health"),
    "tier": ("enemy|monster|quest|emparam", "rate|rank|weight|lottery|random|scale|support"),
    "armor": ("layer|overwear|appearance|transmog|costume|outer", "equip|armor|list|unlock|make|valid|save|load"),
    "ownership": ("equip|armor|layer|outfit|costume", "dlc|license|entitlement|purchase|privilege"),
    "meal": ("cook|meal|food|grill|recipe|kitchen", "skill|slot|random|lottery|table|ingredient|buff"),
    "pool": ("skill|ingredient|food|meal", "weight|rate|lottery|group|exclude|overlap|conflict"),
    "effect": ("effect|vfx|efx", "request|play|container|emit|scale|size|loop|stop|kill"),
    "hit": ("weapon|hunter|player|attack|hit", "element|attribute|effect|particle|vfx|efx"),
}


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def fingerprint(path):
    stat = path.stat()
    return {"path": str(path.resolve()), "bytes": stat.st_size, "mtime_ns": stat.st_mtime_ns}


def entries(stream):
    # Keep only one type at a time. Never accept silently overwritten member keys.
    duplicate = []

    class UniqueMap(dict):
        def __setitem__(self, key, value):
            if key in self and not duplicate:
                duplicate.append(key)
            super().__setitem__(key, value)

    if stream.read(3) != b"\xef\xbb\xbf":
        stream.seek(0)
    for owner, item in ijson.kvitems(stream, "", map_type=UniqueMap):
        if duplicate:
            raise ValueError(f"导出含重复键 {duplicate[0]!r}")
        if not isinstance(item, dict):
            raise ValueError(f"{owner!r} 不是类型对象")
        yield owner, item


def typed(value):
    return isinstance(value, dict) and isinstance(value.get("type"), str) and bool(value["type"].strip())


def method_info(key, data):
    number = data.get("id")
    if type(number) is not int or number < 0 or not key.endswith(str(number)):
        return key, None, ["方法键与 id 不符"]
    name = key.removesuffix(str(number))
    args = data.get("params", [])
    if not name or not isinstance(args, list) or not all(map(typed, args)) or not typed(data.get("returns")):
        return name, None, ["名称、参数或返回类型不完整"]
    signature = name + "(" + ", ".join(arg["type"] for arg in args) + ")"
    notes = []
    if "params" not in data:
        notes.append("未导出 params，需核对零参")
    if "!" in signature or "!" in data["returns"]["type"]:
        notes.append("未实例化泛型，SDK 查找会跳过")
    address = data.get("function")
    if (not isinstance(address, str) or not re.fullmatch(r"(?:0[xX])?[A-Fa-f0-9]+", address)
            or not int(address, 16)):
        notes.append("缺少有效函数地址")
    return name, signature, notes


def pointer(owner, section, key):
    parts = [owner] if section == "type" else [owner, section, key]
    return "".join("/" + part.replace("~", "~0").replace("/", "~1") for part in parts)


def compact(value):
    # ijson keeps integers (including uint64) exact and produces Decimal for JSON reals.
    return json.dumps(value, ensure_ascii=False, separators=(",", ":"), default=float, allow_nan=False)


def symbols(owner, item):
    attrs = {k: v for k, v in item.items()
             if k not in SECTIONS and (not isinstance(v, (list, dict)) or k == "generic_arg_types")}
    yield owner, "type", "", owner, None, compact(attrs), ""
    for section in SECTIONS:
        members = item.get(section, {})
        if not isinstance(members, dict):
            raise ValueError(f"{owner}/{section} 应为对象")
        methods = {}
        if section == "methods":
            methods = {k: method_info(k, d) for k, d in members.items() if isinstance(d, dict)}
            counts = Counter(info[1] for info in methods.values())
        for key, data in members.items():
            if not isinstance(data, dict):
                raise ValueError(f"{pointer(owner, section, key)} 成员结构不符")
            name, signature, notes = key, None, []
            if section == "methods":
                name, signature, notes = methods[key]
                if signature and counts[signature] > 1:
                    notes.append("同一声明类型存在重复原型")
            elif section.startswith("reflection_"):
                notes.append("仅反射线索，不作重载证据")
            elif section == "fields":
                if not typed(data):
                    notes.append("缺少字段类型")
                if item.get("parent") == "System.Enum" and key != "value__":
                    notes.append("枚举字段，须核对 Static、Literal 及底层符号位")
                    if type(data.get("default")) is not int:
                        notes.append("无整数原值")
            yield owner, section, key, name, signature, compact(data), "；".join(notes)


def build(dump, index):
    before = fingerprint(dump)
    if index.resolve() == dump.resolve():
        raise ValueError("索引路径与导出相同")
    index.parent.mkdir(exist_ok=True, parents=True)
    counts = Counter()
    with tempfile.TemporaryDirectory(dir=index.parent) as directory:
        temp = Path(directory) / "index.sqlite3"
        with closing(sqlite3.connect(temp)) as db, dump.open("rb") as stream:
            db.executescript("""
                CREATE TABLE symbols (
                    owner TEXT, section TEXT, raw_key TEXT, name TEXT,
                    prototype TEXT, details TEXT, notes TEXT,
                    PRIMARY KEY (owner, section, raw_key)
                ) WITHOUT ROWID;
                CREATE TABLE metadata (data TEXT);
            """)
            for owner, item in entries(stream):
                if not owner:
                    counts["empty_type"] += 1
                    if counts["empty_type"] > 1:
                        raise ValueError("重复空类型键")
                    continue
                prefix, _, typename = owner.partition(".")
                is_tdb = bool(typename) and type(item.get("id")) is int
                if prefix in ("app", "via") and is_tdb:
                    counts[prefix] += 1
                rows = list(symbols(owner, item))
                for _, section, _, _, signature, _, notes in rows:
                    counts[section] += 1
                    if section == "methods" and not signature:
                        counts["incomplete_methods"] += 1
                    if signature and is_tdb and prefix in ("app", "via"):
                        counts[prefix + "_prototypes"] += 1
                    if notes:
                        counts["with_notes"] += 1
                try:
                    db.executemany("INSERT INTO symbols VALUES (?,?,?,?,?,?,?)", rows)
                except sqlite3.IntegrityError as exc:
                    raise ValueError(f"重复类型或成员 {owner!r}") from exc
            if not counts["app_prototypes"] or not counts["via"]:
                raise ValueError("未找到可检索的 app.* 方法原型及 via.* 类型，核对文件及构建")
            meta = dict(schema=SCHEMA, source=before, sha256=sha256(dump), counts=dict(counts))
            db.execute("INSERT INTO metadata VALUES (?)", (compact(meta),))
            db.commit()
            if db.execute("PRAGMA quick_check").fetchone() != ("ok",):
                raise ValueError("索引完整性检查失败")
        if fingerprint(dump) != before:
            raise ValueError("导出在检索期间变化，请待写完后重试")
        os.replace(temp, index)
    return meta


def verify(db, dump, full=False):
    row = db.execute("SELECT data FROM metadata").fetchone()
    meta = json.loads(row[0]) if row and isinstance(row[0], str) else None
    if (not isinstance(meta, dict) or meta.get("schema") != SCHEMA
            or meta.get("source") != fingerprint(dump) or not meta.get("sha256")):
        raise ValueError("导出或索引版本变化，需重新 build")
    if full and (sha256(dump) != meta["sha256"] or meta["source"] != fingerprint(dump)):
        raise ValueError("导出内容变化，需重新 build")
    return meta


def search(db, terms=(), *, owner=None, name=None, section=None, include_system=False, limit=50):
    clauses, params = [], []
    if not owner and not include_system:
        clauses.append("(owner GLOB 'app.*' OR owner GLOB 'via.*')")
    for column, value in (("owner", owner), ("name", name), ("section", section)):
        if value is not None:
            clauses.append(column + " = ?")
            params.append(value)
    for term in terms:
        options = [word.strip().lower() for word in term.split("|") if word.strip()]
        if not options:
            raise ValueError("检索词不可为空")
        # Literal substrings. Do not treat underscores or '%' in game symbols as wildcards.
        text = "lower(owner || ' ' || raw_key || ' ' || coalesce(prototype, name) || ' ' || details)"
        clauses.append("(" + " OR ".join([f"instr({text}, ?)>0"] * len(options)) + ")")
        params.extend(options)
    where = " AND ".join(clauses) or "1"
    query = f"SELECT * FROM symbols WHERE {where} ORDER BY owner, section, raw_key LIMIT ?"
    for cls, kind, key, symbol, prototype, data, notes in db.execute(query, [*params, limit or -1]):
        yield dict(pointer=pointer(cls, kind, key), owner=cls, section=kind, name=symbol,
                   prototype=prototype, details=json.loads(data), notes=notes)


def main():
    if os.name == "nt":
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dump", type=Path, default=DUMP)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("build", help="完整解析并原子替换本地索引")
    commands.add_parser("verify", help="重新计算导出 SHA-256 并核对索引来源")
    query = commands.add_parser("search", help="逐行输出带 JSON Pointer 的 JSON")
    query.add_argument("terms", nargs="*", help="各词同时匹配，词内用 | 表示任选")
    query.add_argument("--preset", choices=PRESETS)
    query.add_argument("--owner", help="精确声明类型")
    query.add_argument("--name", help="精确成员名，保留全部重载")
    query.add_argument("--section", choices=("type", *SECTIONS))
    query.add_argument("--include-system", action="store_true")
    query.add_argument("--limit", type=int, default=50, help="默认 50，0 表示不截断")
    args = parser.parse_args()
    try:
        if args.command == "build":
            print(compact(build(args.dump, INDEX)))
            return
        if not INDEX.is_file():
            raise ValueError("缺少索引，请先 build")
        with closing(sqlite3.connect(INDEX.as_uri() + "?mode=ro", uri=True)) as db:
            meta = verify(db, args.dump, full=args.command == "verify")
            if args.command == "verify":
                print(compact(meta))
                return
            if args.limit < 0:
                parser.error("limit 必须为非负整数")
            terms = [*PRESETS.get(args.preset, ()), *args.terms]
            rows = search(db, terms, owner=args.owner, name=args.name, section=args.section,
                          include_system=args.include_system, limit=args.limit + 1 if args.limit else 0)
            for number, row in enumerate(rows):
                if args.limit and number == args.limit:
                    print("结果已截断，可用 --limit 0 查看全部", file=sys.stderr)
                    break
                print(compact(row))
    except (ValueError, OSError, sqlite3.Error, ijson.JSONError) as exc:
        parser.exit(2, f"检索未通过：{exc}\n")


if __name__ == "__main__":
    main()
