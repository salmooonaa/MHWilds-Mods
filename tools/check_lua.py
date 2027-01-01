"""Check Lua source against the interpreter version bundled by REF Nightly 01482."""

import argparse
from pathlib import Path
import subprocess
import sys


VERSION = "5.4.3"
DEFAULT_LUAC = Path(__file__).resolve().parents[1] / ".local" / f"lua-{VERSION}" / "luac.exe"


def parse(luac: Path, source: bytes, *flags: str) -> str:
    # stdin avoids lossy conversion of Windows file names by luac's narrow fopen.
    result = subprocess.run(
        [luac, *flags, "-p", "-"],
        input=source,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=20,
    )
    output = result.stdout.decode("utf-8", errors="replace").strip()
    if result.returncode:
        raise ValueError(output or f"luac 退出码 {result.returncode}")
    return output


def check_files(files: list[Path], luac: Path = DEFAULT_LUAC) -> int:
    if not files:
        print("没有要检查的 Lua 文件", file=sys.stderr)
        return 2
    try:
        # Check the version and parse-only flag together before sending any code.
        version = parse(luac, b"", "-v")
        if version.split()[:2] != ["Lua", VERSION]:
            raise ValueError(f"需要 Lua {VERSION}，实际输出为 {version!r}")
    except (OSError, subprocess.TimeoutExpired, ValueError) as error:
        print(f"检查器不可用 {luac} — {error}", file=sys.stderr)
        return 2

    failed = 0
    for path in files:
        try:
            source = path.read_bytes()
            # UCRT text input treats Ctrl-Z as EOF and could hide a syntax error.
            if b"\x1a" in source or b"\x1bLua" in source:
                raise ValueError("需要 Lua 源码，检测到 Ctrl-Z 或预编译字节码")
            parse(luac, source)
        except (OSError, subprocess.TimeoutExpired, ValueError) as error:
            failed += 1
            print(f"失败 {path} — {error}", file=sys.stderr)
        else:
            print(f"通过 {path}")
    print(f"Lua {VERSION} 语法检查通过 {len(files) - failed}/{len(files)}")
    return int(bool(failed))


def main() -> int:
    parser = argparse.ArgumentParser(description="逐个检查 Lua 源码语法，不执行脚本。")
    parser.add_argument("--luac", type=Path, default=DEFAULT_LUAC, help="luac.exe 路径")
    parser.add_argument("files", type=Path, nargs="+", help="一个或多个脚本路径")
    args = parser.parse_args()
    return check_files(args.files, args.luac.resolve())


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    raise SystemExit(main())
