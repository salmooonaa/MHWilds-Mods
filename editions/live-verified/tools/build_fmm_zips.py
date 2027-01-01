#!/usr/bin/env python3
"""Build & validate Fluffy Mod Manager (FMM) compatible .zip archives for editions/live-verified.

Each mod directory under `mods/<ModName>` is packaged so that `modinfo.ini`
and `reframework/` (and optional `natives/`) live directly at the archive root,
ensuring direct drag-and-drop installation into Fluffy Mod Manager.
"""

from __future__ import annotations

import argparse
import hashlib
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODS_DIR = ROOT / "mods"
DIST_DIR = ROOT / "dist"

ALLOWED_TOP_ENTRIES = {"modinfo.ini", "reframework", "natives", "screenshot.jpg", "screenshot.png"}
REQUIRED_MODINFO_KEYS = {"name", "version", "author", "description"}


def parse_modinfo(path: Path) -> dict[str, str]:
    info: dict[str, str] = {}
    for raw in path.read_text(encoding="utf-8").splitlines():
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


def build_mod_zip(mod_dir: Path, dist_dir: Path) -> Path:
    modinfo_path = mod_dir / "modinfo.ini"
    if not modinfo_path.is_file():
        raise FileNotFoundError(f"Missing modinfo.ini in {mod_dir}")

    info = parse_modinfo(modinfo_path)
    version = info.get("version", "1.0.0")
    out_zip = dist_dir / f"{mod_dir.name}_v{version}.zip"
    dist_dir.mkdir(parents=True, exist_ok=True)

    include_files: list[Path] = []
    for child in sorted(mod_dir.iterdir()):
        if child.name not in ALLOWED_TOP_ENTRIES:
            continue
        if child.is_file():
            include_files.append(child)
        elif child.is_dir():
            for f in sorted(child.rglob("*")):
                if f.is_file():
                    include_files.append(f)

    if not any(
        p.relative_to(mod_dir).parts[0] in {"reframework", "natives"}
        for p in include_files
    ):
        raise ValueError(f"{mod_dir.name}: no payload files found under reframework/ or natives/")

    with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for file_path in include_files:
            arcname = file_path.relative_to(mod_dir).as_posix()
            zf.write(file_path, arcname=arcname)

    validate_zip(out_zip)
    return out_zip


def validate_zip(zip_path: Path) -> None:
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
        bad = zf.testzip()
        if bad is not None:
            raise AssertionError(f"{zip_path.name}: corrupt entry {bad}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Build & validate Fluffy Mod Manager zip packages")
    parser.add_argument("mods", nargs="*", help="Specific mod folder names under mods/ (default: all)")
    args = parser.parse_args()

    if not MODS_DIR.is_dir():
        print(f"No mods directory yet: {MODS_DIR}", file=sys.stderr)
        sys.exit(1)

    targets = [MODS_DIR / m for m in args.mods] if args.mods else sorted(p for p in MODS_DIR.iterdir() if p.is_dir())
    if not targets:
        print("No mod directories found to package.", file=sys.stderr)
        sys.exit(1)

    built: list[Path] = []
    for mod_dir in targets:
        out = build_mod_zip(mod_dir, DIST_DIR)
        built.append(out)
        digest = hashlib.sha256(out.read_bytes()).hexdigest()[:16]
        with zipfile.ZipFile(out, "r") as zf:
            print(f"[OK] {out.name} ({out.stat().st_size} bytes, sha256={digest}..., {len(zf.namelist())} files)")
            for n in zf.namelist():
                print(f"     - {n}")

    print(f"\nBuilt and validated {len(built)} Fluffy Mod Manager archive(s) in {DIST_DIR}")


if __name__ == "__main__":
    main()
