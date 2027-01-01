"""Show the last P1HP run from the current REF log without printing unrelated game data."""

import argparse
from collections import Counter, deque
from pathlib import Path
import re
import sys

if __package__:
    from .check_environment import locate_manifest, steam_info
else:
    from check_environment import locate_manifest, steam_info


MARKER = "[P1HP] "
EVENT = re.compile(r"^(SYNC|RATE|APPLY|MAX|HOST|DRAW|VALUE)#([0-9]+)\b")


def summarize(lines, tail=18, context=None):
    controls, tables, recent = deque(maxlen=30), deque(maxlen=32), deque(maxlen=tail)
    totals = Counter()
    for line in lines:
        _, marker, message = line.rstrip().partition(MARKER)
        if not marker:
            continue
        if message.startswith("BOOT "):
            controls.clear()
            tables.clear()
            recent.clear()
            totals.clear()
        event = EVENT.match(message)
        if event:
            name = event[1]
            if name in ("SYNC", "APPLY"):
                name += ".exit" if " exit " in message else ".enter"
            totals[name] += 1
            if context is None or f" ctx={context} " in message:
                recent.append(message)
        elif message.startswith("TABLE "):
            tables.append(message)
        elif message.startswith(("BOOT ", "QUEUED ", "RESET ", "GAP ", "BLOCKED ", "STATUS ", "ALREADY_LOADED ")):
            controls.append(message)
    return controls, tables, totals, recent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--log", type=Path, help="指定 REF 日志。默认使用当前游戏目录")
    parser.add_argument("--tail", type=int, default=18, choices=range(0, 501), metavar="0..500")
    parser.add_argument("--ctx", type=int, help="仅筛选对应的临时 ctx 编号")
    parser.add_argument("--tables", action="store_true", help="显示最近的原始表行")
    args = parser.parse_args()
    try:
        path = args.log or Path(steam_info(locate_manifest())["root"]) / "re2_framework_log.txt"
        with path.open(encoding="utf-8", errors="replace") as f:
            controls, tables, totals, recent = summarize(f, args.tail, args.ctx)
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(2, f"未能读取 REF 日志，{exc}\n")
    if not controls and not totals:
        parser.exit(1, "本次日志还未见 [P1HP] 标记。\n")
    print(*controls, sep="\n")
    print("已输出事件", dict(totals), "近期表行", len(tables))
    if args.tables:
        print(*tables, sep="\n")
    print(*recent, sep="\n")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    main()
