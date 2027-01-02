#!/usr/bin/env python3
"""Build & validate Fluffy Mod Manager (FMM) compatible .zip archives for editions/live-verified.

Each mod directory under `mods/<ModName>` is packaged so that `modinfo.ini`
and `reframework/` (and optional `natives/`) live directly at the archive root,
ensuring direct drag-and-drop installation into Fluffy Mod Manager.

Security & hygiene guarantees:
- Strict allowlist of publishable paths & file extensions (excludes `reframework/data/`,
  personal configs `.json`, saves `.sav`, logs `.log`, dumps `.dmp`, backups `.bak`).
- Validates every `.lua` file's syntax before packaging (uses `luac` when available,
  falling back to a strict built-in Lua 5.4 lexer/block/expression checker).
"""

from __future__ import annotations

import argparse
import hashlib
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = ROOT.parent.parent
MODS_DIR = ROOT / "mods"
DIST_DIR = ROOT / "dist"

ALLOWED_TOP_ENTRIES = {"modinfo.ini", "reframework", "natives", "screenshot.jpg", "screenshot.png"}
REQUIRED_MODINFO_KEYS = {"name", "version", "author", "description"}

FORBIDDEN_SUBDIRS = {"data", "logs", "dumps", "saves", "backup", "backups", "__pycache__"}
FORBIDDEN_EXTENSIONS = {".json", ".sav", ".log", ".dmp", ".bak", ".tmp", ".ini", ".exe", ".dll", ".pyc"}
ALLOWED_FONT_FILES = {".otf", ".ttf"}
ALLOWED_FONT_NAMES = {"license", "license.txt"}

DEFAULT_LUAC_CANDIDATES = (
    REPO_ROOT / ".local" / "lua-5.4.3" / "luac.exe",
    REPO_ROOT / ".local" / "lua-5.4.3" / "luac",
)


def is_publishable_relpath(rel: Path) -> tuple[bool, str]:
    """Return (allowed, reason) for a file path relative to a mod root directory."""
    parts = rel.parts
    if not parts:
        return False, "empty path"

    top = parts[0]
    if top not in ALLOWED_TOP_ENTRIES:
        return False, f"top-level entry {top!r} not in allowlist"

    if len(parts) == 1:
        if top in {"modinfo.ini", "screenshot.jpg", "screenshot.png"}:
            return True, "ok"
        return False, f"unexpected root file {top!r}"

    lower_parts = [p.lower() for p in parts]
    ext = rel.suffix.lower()
    name_lower = rel.name.lower()

    if top == "reframework":
        if len(parts) < 3:
            return False, "direct files under reframework/ are not allowed"
        sub = lower_parts[1]
        if sub in FORBIDDEN_SUBDIRS:
            return False, f"personal/runtime subdir reframework/{sub}/ is forbidden"
        if sub == "autorun":
            if ext != ".lua":
                return False, f"only .lua files allowed under reframework/autorun/ (got {rel.as_posix()})"
            return True, "ok"
        if sub == "fonts":
            if ext in ALLOWED_FONT_FILES or name_lower in ALLOWED_FONT_NAMES:
                return True, "ok"
            return False, f"disallowed file under reframework/fonts/: {rel.as_posix()}"
        return False, f"unsupported reframework/ subdir: {sub!r}"

    if top == "natives":
        if any(p in FORBIDDEN_SUBDIRS for p in lower_parts[1:-1]):
            return False, f"forbidden subdir in natives/: {rel.as_posix()}"
        if ext in FORBIDDEN_EXTENSIONS:
            return False, f"forbidden extension in natives/: {rel.as_posix()}"
        return True, "ok"

    return False, f"unhandled path: {rel.as_posix()}"


def resolve_luac(explicit_luac: Path | None = None) -> Path | None:
    if explicit_luac is not None:
        if not explicit_luac.is_file():
            raise FileNotFoundError(f"Specified luac not found: {explicit_luac}")
        return explicit_luac
    for cand in DEFAULT_LUAC_CANDIDATES:
        if cand.is_file():
            return cand
    for name in ("luac", "luac54", "luac5.4"):
        found = shutil.which(name)
        if found:
            return Path(found)
    return None


def _builtin_lua54_syntax_check(source: bytes, label: str) -> None:
    """Strict standalone Lua 5.4 lexer & structural parser used when luac is unavailable."""
    if b"\x1a" in source or source.startswith(b"\x1bLua"):
        raise ValueError(f"{label}: binary bytecode or Ctrl-Z detected; Lua source required")
    try:
        text = source.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise ValueError(f"{label}: invalid UTF-8: {exc}") from exc

    # Tokenize Lua 5.4: handles long strings/comments [=[...]=], short strings, numbers, identifiers, operators
    tokens: list[tuple[str, str, int]] = []
    i = 0
    n = len(text)
    line = 1

    def match_long_bracket(pos: int) -> int:
        if pos >= n or text[pos] != "[":
            return -1
        j = pos + 1
        while j < n and text[j] == "=":
            j += 1
        if j < n and text[j] == "[":
            return j - pos - 1
        return -1

    while i < n:
        ch = text[i]
        if ch in " \t\r\f\v":
            i += 1
            continue
        if ch == "\n":
            line += 1
            i += 1
            continue
        # Comments
        if ch == "-" and i + 1 < n and text[i + 1] == "-":
            i += 2
            eqs = match_long_bracket(i)
            if eqs >= 0:
                i += eqs + 2
                closer = "]" + ("=" * eqs) + "]"
                end = text.find(closer, i)
                if end < 0:
                    raise ValueError(f"{label}:{line}: unterminated long comment")
                line += text[i:end].count("\n")
                i = end + len(closer)
            else:
                end = text.find("\n", i)
                if end < 0:
                    break
                i = end
            continue
        # Long string
        if ch == "[":
            eqs = match_long_bracket(i)
            if eqs >= 0:
                start_line = line
                i += eqs + 2
                closer = "]" + ("=" * eqs) + "]"
                end = text.find(closer, i)
                if end < 0:
                    raise ValueError(f"{label}:{start_line}: unterminated long string")
                line += text[i:end].count("\n")
                i = end + len(closer)
                tokens.append(("STR", "[[...]]", start_line))
                continue
        # Short string
        if ch in ("'", '"'):
            quote = ch
            start_line = line
            i += 1
            closed = False
            while i < n:
                c = text[i]
                if c == "\\":
                    if i + 1 < n:
                        if text[i + 1] == "\n":
                            line += 1
                        elif text[i + 1] == "z":
                            i += 2
                            while i < n and text[i] in " \t\r\n\f\v":
                                if text[i] == "\n":
                                    line += 1
                                i += 1
                            continue
                        i += 2
                        continue
                    break
                if c == "\n":
                    raise ValueError(f"{label}:{start_line}: unfinished string near newline")
                if c == quote:
                    i += 1
                    closed = True
                    break
                i += 1
            if not closed:
                raise ValueError(f"{label}:{start_line}: unfinished string")
            tokens.append(("STR", quote, start_line))
            continue
        # Numbers (hex or decimal)
        if ch.isdigit() or (ch == "." and i + 1 < n and text[i + 1].isdigit()):
            start_line = line
            m = re.match(
                r"0[xX][0-9a-fA-F]+(?:\.[0-9a-fA-F]*)?(?:[pP][+-]?\d+)?|"
                r"(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?",
                text[i:],
            )
            if not m:
                raise ValueError(f"{label}:{start_line}: malformed number")
            i += m.end()
            if i < n and (text[i].isalpha() or text[i] == "_"):
                raise ValueError(f"{label}:{start_line}: malformed number followed by identifier char {text[i]!r}")
            tokens.append(("NUM", m.group(0), start_line))
            continue
        # Identifier / keyword
        if ch.isalpha() or ch == "_":
            m = re.match(r"[A-Za-z_][A-Za-z0-9_]*", text[i:])
            assert m is not None
            word = m.group(0)
            i += m.end()
            tokens.append(("WORD", word, line))
            continue
        # Multi-char operators
        three = text[i : i + 3]
        if three == "...":
            tokens.append(("OP", three, line))
            i += 3
            continue
        two = text[i : i + 2]
        if two in ("==", "~=", "<=", ">=", "<<", ">>", "//", "..", "::"):
            tokens.append(("OP", two, line))
            i += 2
            continue
        if ch in "+-*/%^#&~|<>()[]{};:,=.":
            tokens.append(("OP", ch, line))
            i += 1
            continue
        raise ValueError(f"{label}:{line}: unexpected character {ch!r}")

    # Structural balance & basic statement/expression checks
    KEYWORDS = {
        "and", "break", "do", "else", "elseif", "end", "false", "for", "function",
        "goto", "if", "in", "local", "nil", "not", "or", "repeat", "return",
        "then", "true", "until", "while",
    }
    BIN_OPS = {"+", "*", "/", "//", "%", "^", "&", "|", "<<", ">>", "..", "<", "<=", ">", ">=", "==", "~=", "and", "or"}
    pairs = {"(": ")", "[": "]", "{": "}"}
    closers = {")", "]", "}"}
    delim_stack: list[tuple[str, int]] = []
    block_stack: list[tuple[str, int]] = []

    tlen = len(tokens)
    for idx, (kind, val, ln) in enumerate(tokens):
        nxt = tokens[idx + 1] if idx + 1 < tlen else None
        prv = tokens[idx - 1] if idx > 0 else None

        if kind == "OP" and val in pairs:
            delim_stack.append((val, ln))
        elif kind == "OP" and val in closers:
            if not delim_stack or pairs[delim_stack[-1][0]] != val:
                raise ValueError(f"{label}:{ln}: unmatched {val!r}")
            delim_stack.pop()

        if kind == "WORD":
            if val in ("if", "while", "for", "function", "repeat"):
                block_stack.append((val, ln))
            elif val == "do":
                # `for ... do` and `while ... do` close the header rather than opening a new nested block
                if not block_stack or block_stack[-1][0] not in ("for", "while"):
                    block_stack.append(("do", ln))
                else:
                    top_kw, top_ln = block_stack[-1]
                    block_stack[-1] = (top_kw + "_do", top_ln)
            elif val == "then":
                if not block_stack or block_stack[-1][0] not in ("if", "elseif"):
                    raise ValueError(f"{label}:{ln}: unexpected 'then'")
                top_kw, top_ln = block_stack[-1]
                block_stack[-1] = (top_kw + "_then", top_ln)
            elif val == "elseif":
                if not block_stack or block_stack[-1][0] not in ("if_then", "elseif_then"):
                    raise ValueError(f"{label}:{ln}: unexpected 'elseif'")
                block_stack[-1] = ("elseif", ln)
            elif val == "else":
                if not block_stack or block_stack[-1][0] not in ("if_then", "elseif_then"):
                    raise ValueError(f"{label}:{ln}: unexpected 'else'")
                block_stack[-1] = ("else", ln)
            elif val == "until":
                if not block_stack or block_stack[-1][0] != "repeat":
                    raise ValueError(f"{label}:{ln}: unexpected 'until'")
                block_stack.pop()
                if nxt is None:
                    raise ValueError(f"{label}:{ln}: expected expression after 'until'")
            elif val == "end":
                if not block_stack or block_stack[-1][0] == "repeat":
                    raise ValueError(f"{label}:{ln}: unexpected 'end'")
                top_kw, top_ln = block_stack[-1]
                if top_kw in ("if", "elseif", "for", "while"):
                    raise ValueError(f"{label}:{ln}: '{top_kw}' from line {top_ln} missing 'then'/'do' before 'end'")
                block_stack.pop()
            elif val == "local":
                if nxt is None or not (
                    (nxt[0] == "WORD" and nxt[1] == "function")
                    or (nxt[0] == "WORD" and nxt[1] not in KEYWORDS)
                ):
                    raise ValueError(f"{label}:{ln}: expected identifier or 'function' after 'local'")

        # Assignment `=` must have an expression after it (not EOF, `end`, `)`, `,`, `;`)
        if kind == "OP" and val == "=":
            if nxt is None or (nxt[0] == "WORD" and nxt[1] in ("end", "else", "elseif", "until", "then", "do")) or (
                nxt[0] == "OP" and nxt[1] in (")", "]", "}", ",", ";", "=")
            ):
                raise ValueError(f"{label}:{ln}: expected expression after '='")
        # Binary operator cannot dangle at EOF or before closing tokens
        if (kind == "OP" and val in BIN_OPS) or (kind == "WORD" and val in ("and", "or")):
            if prv is None or nxt is None:
                raise ValueError(f"{label}:{ln}: dangling operator {val!r}")
            if nxt[0] == "OP" and nxt[1] in (")", "]", "}", ",", ";"):
                raise ValueError(f"{label}:{ln}: unexpected {nxt[1]!r} after operator {val!r}")

    if delim_stack:
        op, ln = delim_stack[-1]
        raise ValueError(f"{label}:{ln}: unclosed {op!r}")
    if block_stack:
        kw, ln = block_stack[-1]
        raise ValueError(f"{label}:{ln}: unclosed block '{kw}'")


def check_lua_syntax(path: Path, luac: Path | None = None) -> None:
    source = path.read_bytes()
    if b"\x1a" in source or source.startswith(b"\x1bLua"):
        raise ValueError(f"{path.name}: binary bytecode or Ctrl-Z detected; Lua source required")
    if luac is not None:
        proc = subprocess.run(
            [str(luac), "-p", "-"],
            input=source,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=20,
        )
        if proc.returncode != 0:
            msg = proc.stdout.decode("utf-8", errors="replace").strip()
            raise ValueError(f"{path.name}: luac syntax error: {msg}")
    else:
        _builtin_lua54_syntax_check(source, path.name)


def parse_modinfo(path: Path) -> dict[str, str]:
    info: dict[str, str] = {}
    for raw in path.read_text(encoding="utf-8-sig").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or line.startswith(";"):
            continue
        if line.startswith("[") and line.endswith("]"):
            raise ValueError(f"modinfo.ini must NOT contain INI section header: {line}")
        if "=" not in line:
            continue
        k, v = line.split("=", 1)
        info[k.strip().lower()] = v.strip()
    missing = REQUIRED_MODINFO_KEYS - set(info.keys())
    if missing:
        raise ValueError(f"modinfo.ini missing required keys: {sorted(missing)}")
    return info


def build_mod_zip(
    mod_dir: Path,
    dist_dir: Path,
    *,
    luac: Path | None = None,
    strict: bool = True,
) -> Path:
    modinfo_path = mod_dir / "modinfo.ini"
    if not modinfo_path.is_file():
        raise FileNotFoundError(f"Missing modinfo.ini in {mod_dir}")

    info = parse_modinfo(modinfo_path)
    version = info.get("version", "1.0.0")
    out_zip = dist_dir / f"{mod_dir.name}_v{version}.zip"
    dist_dir.mkdir(parents=True, exist_ok=True)

    include_files: list[Path] = []
    disallowed_found: list[tuple[Path, str]] = []
    for child in sorted(mod_dir.iterdir()):
        if child.name not in ALLOWED_TOP_ENTRIES:
            continue
        if child.is_file():
            rel = child.relative_to(mod_dir)
            ok, reason = is_publishable_relpath(rel)
            if ok:
                include_files.append(child)
            else:
                disallowed_found.append((rel, reason))
        elif child.is_dir():
            for f in sorted(child.rglob("*")):
                if not f.is_file():
                    continue
                rel = f.relative_to(mod_dir)
                ok, reason = is_publishable_relpath(rel)
                if ok:
                    include_files.append(f)
                else:
                    disallowed_found.append((rel, reason))

    if disallowed_found and strict:
        details = "; ".join(f"{p.as_posix()} ({r})" for p, r in disallowed_found)
        raise ValueError(f"{mod_dir.name}: non-publishable file(s) found under payload dirs: {details}")

    if not any(
        p.relative_to(mod_dir).parts[0] in {"reframework", "natives"}
        for p in include_files
    ):
        raise ValueError(f"{mod_dir.name}: no publishable payload files found under reframework/ or natives/")

    # Validate syntax of every Lua script before creating the archive
    lua_files = [p for p in include_files if p.suffix.lower() == ".lua"]
    for lf in lua_files:
        check_lua_syntax(lf, luac=luac)

    with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for file_path in include_files:
            arcname = file_path.relative_to(mod_dir).as_posix()
            zf.write(file_path, arcname=arcname)

    validate_zip(out_zip, luac=luac)
    return out_zip


def validate_zip(zip_path: Path, *, luac: Path | None = None) -> None:
    with zipfile.ZipFile(zip_path, "r") as zf:
        names = zf.namelist()
        if "modinfo.ini" not in names:
            raise AssertionError(f"{zip_path.name}: modinfo.ini not at archive root!")
        top_levels = {n.split("/", 1)[0] for n in names}
        if not (top_levels & {"reframework", "natives"}):
            raise AssertionError(f"{zip_path.name}: missing reframework/ or natives/ at archive root!")
        unexpected = top_levels - ALLOWED_TOP_ENTRIES
        if unexpected:
            raise AssertionError(f"{zip_path.name}: unexpected root entries: {unexpected}")
        for name in names:
            if name.endswith("/"):
                continue
            ok, reason = is_publishable_relpath(Path(name))
            if not ok:
                raise AssertionError(f"{zip_path.name}: disallowed archive entry {name!r}: {reason}")
            if name.lower().endswith(".lua"):
                data = zf.read(name)
                if luac is not None:
                    proc = subprocess.run(
                        [str(luac), "-p", "-"],
                        input=data,
                        stdout=subprocess.PIPE,
                        stderr=subprocess.STDOUT,
                        timeout=20,
                    )
                    if proc.returncode != 0:
                        msg = proc.stdout.decode("utf-8", errors="replace").strip()
                        raise AssertionError(f"{zip_path.name}:{name}: luac syntax error: {msg}")
                else:
                    _builtin_lua54_syntax_check(data, f"{zip_path.name}:{name}")
        bad = zf.testzip()
        if bad is not None:
            raise AssertionError(f"{zip_path.name}: corrupt entry {bad}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Build & validate Fluffy Mod Manager zip packages")
    parser.add_argument("mods", nargs="*", help="Specific mod folder names under mods/ (default: all)")
    parser.add_argument("--luac", type=Path, default=None, help="Optional path to luac.exe")
    parser.add_argument("--skip-disallowed", action="store_true", help="Exclude disallowed files instead of failing")
    args = parser.parse_args()

    luac_path = resolve_luac(args.luac)
    if not MODS_DIR.is_dir():
        print(f"No mods directory yet: {MODS_DIR}", file=sys.stderr)
        sys.exit(1)

    targets = [MODS_DIR / m for m in args.mods] if args.mods else sorted(p for p in MODS_DIR.iterdir() if p.is_dir())
    if not targets:
        print("No mod directories found to package.", file=sys.stderr)
        sys.exit(1)

    built: list[Path] = []
    for mod_dir in targets:
        out = build_mod_zip(mod_dir, DIST_DIR, luac=luac_path, strict=not args.skip_disallowed)
        built.append(out)
        digest = hashlib.sha256(out.read_bytes()).hexdigest()[:16]
        with zipfile.ZipFile(out, "r") as zf:
            print(f"[OK] {out.name} ({out.stat().st_size} bytes, sha256={digest}..., {len(zf.namelist())} files)")
            for n in zf.namelist():
                print(f"     - {n}")

    checker_desc = f"luac ({luac_path})" if luac_path else "built-in Lua 5.4 syntax checker"
    print(f"\nBuilt and validated {len(built)} Fluffy Mod Manager archive(s) in {DIST_DIR} using {checker_desc}")


if __name__ == "__main__":
    main()
