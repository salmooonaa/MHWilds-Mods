"""Compare a local REF EnumList header with a separately sourced TDB index."""

from collections import Counter
from contextlib import closing
import csv
import json
from pathlib import Path
import re
import sqlite3

if __package__:
    from . import search_dump as dump
else:
    import search_dump as dump


HEADER = dump.ROOT / "refs" / "Enums_Internal.hpp"
WIDTHS = {"System.SByte": 8, "System.Byte": 8, "System.Int16": 16, "System.UInt16": 16,
          "System.Int32": 32, "System.UInt32": 32, "System.Int64": 64, "System.UInt64": 64}


def parse_header(path: Path):
    result = {}
    namespace = owner = None
    fields = {}
    with path.open(encoding="utf-8-sig") as source:
        for line, text in enumerate(source, 1):
            token = text.strip()
            if not token:
                continue
            if namespace is None and token.startswith("namespace ") and token.endswith(" {"):
                namespace = token[10:-2].replace("::", ".")
            elif namespace is not None and owner is None and token.startswith("enum ") and token.endswith(" {"):
                owner = namespace + "." + token[5:-2]
                if owner in result:
                    raise ValueError(f"重复枚举 {owner}")
                start = line
                fields = {}
            elif owner and token == "};":
                result[owner] = start, fields
                owner = None
            elif namespace is not None and not owner and token == "}":
                namespace = None
            elif owner and (match := re.fullmatch(r"(.+) = (-?\d+),", token)):
                key = match[1]
                if key in fields:
                    raise ValueError(f"重复枚举项 {owner}.{key}")
                fields[key] = int(match[2]), line
            else:
                raise ValueError(f"{path.name} 第 {line} 行结构不符")
    if namespace is not None or owner or not result:
        raise ValueError("枚举输出为空或未写完")
    return result


def classify(local, raw, underlying):
    if type(raw) is not int:
        return "no_integer"
    if local == raw:
        return "exact"
    width = WIDTHS.get(underlying)
    if width and -(1 << (width - 1)) <= local < 0 and raw == local + (1 << width):
        return "signed" if underlying in {"System.SByte", "System.Int16", "System.Int32",
                                         "System.Int64"} else "unsigned_bits"
    return "different"


def compare(db, local):
    for owner in sorted(local):
        start, labels = local[owner]
        t = db.execute("SELECT details FROM symbols WHERE owner=? AND section='type'", (owner,)).fetchone()
        parent = json.loads(t[0]).get("parent") if t else None
        if parent != "System.Enum":
            status = "missing_type" if t is None else "other_parent"
            yield (owner, start, status, "", "", "", "", len(labels))
            continue
        fields = {key: json.loads(data) for key, data in db.execute(
            "SELECT raw_key,details FROM symbols WHERE owner=? AND section='fields'", (owner,))}
        underlying = fields.pop("value__", {}).get("type", "")
        for key, (value, line) in labels.items():
            field = fields.pop(key, None)
            if not field:
                yield (owner, line, "missing_field", key, value, "", underlying, 1)
                continue
            raw = field.get("default")
            flags = set(field.get("flags", "").split(" | "))
            if field.get("type") != owner or not {"Static", "Literal"}.issubset(flags):
                status = "unverified_field"
            else:
                status = classify(value, raw, underlying)
            yield (owner, line, status, key, value, raw, underlying, 1)
        for key, field in fields.items():
            if "Literal" in field.get("flags", ""):
                yield (owner, start, "extra_field", key, "", field.get("default"), underlying, 0)


def main():
    local = parse_header(HEADER)
    totals = Counter()
    failures = set()
    missing = set()
    with closing(sqlite3.connect(dump.INDEX.as_uri() + "?mode=ro", uri=True)) as db:
        meta = dump.verify(db, dump.DUMP, full=True)
        with (dump.INDEX.parent / "enum-diff.tsv").open("w", encoding="utf-8-sig", newline="") as file:
            writer = csv.writer(file, delimiter="\t")
            writer.writerow(["类型", "本机行", "状态", "成员", "本机", "JSON 原值", "底层类型", "涉及本机项数"])
            for row in compare(db, local):
                owner, _, status, _, _, _, _, count = row
                totals[status] += count or 1
                if status not in {"exact", "signed"}:
                    writer.writerow(row)
                    failures.add(owner)
                    if status == "missing_type":
                        missing.add(owner)
    summary = dict(header_sha256=dump.sha256(HEADER), dump_sha256=meta["sha256"],
                   local_types=len(local), local_entries=sum(len(x[1]) for x in local.values()),
                   matching_types=len(local) - len(failures), missing_types=len(missing),
                   other_groups=len(failures - missing), entries=dict(totals))
    (dump.INDEX.parent / "enum-summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
