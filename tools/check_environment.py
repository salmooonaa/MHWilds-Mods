"""Read only the local game, REF build and export metadata. No save or account access."""

import argparse
from datetime import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import sys
import zipfile

if __package__:
    from .search_dump import ROOT, DUMP, sha256
else:
    from search_dump import ROOT, DUMP, sha256


MANIFEST = "appmanifest_2246340.acf"
RELEASE = ROOT / "refs" / "official" / "REFramework.zip"
REVISION = "f9bd6498fe44658329ed1486b26f7941a872520a"
RELEASE_HASH = "bfdfc92e675bad0f8abae0e3d5491e86b08aa0a05368a95353d852c67b8fb757"


def locate_manifest():
    import winreg

    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\Valve\Steam") as key:
        client = Path(winreg.QueryValueEx(key, "SteamPath")[0])
    libraries = (client / "steamapps/libraryfolders.vdf").read_text(encoding="utf-8-sig")
    roots = {client, *(Path(x.replace("\\\\", "\\")) for x in re.findall(r'"path"\s+"([^"]+)"', libraries))}
    manifests = [root / "steamapps" / MANIFEST for root in roots if (root / "steamapps" / MANIFEST).is_file()]
    if len(manifests) != 1:
        raise ValueError(f"检测到 {len(manifests)} 个 Steam 清单，请用 --manifest 指定")
    return manifests[0]


def steam_info(manifest):
    text = manifest.read_text(encoding="utf-8-sig")
    data = {k.lower(): v for k, v in re.findall(r'^\s*"(\w+)"\s+"([^"]*)"', text, re.M)}
    if data.get("appid") != "2246340" or data.get("installdir") != "MonsterHunterWilds":
        raise ValueError("清单与 Monster Hunter Wilds 不匹配")
    root = manifest.parent / "common" / data["installdir"]
    exe = root / "MonsterHunterWilds.exe"
    build = int(data["buildid"])
    return {
        "root": str(root), "exe_present": exe.is_file(), "state_flags": int(data["stateflags"]),
        "buildid": build, "target_buildid": int(data.get("targetbuildid", 0)),
        "last_updated": int(data.get("lastupdated", 0)),
        "installed_build": build if exe.is_file() and build > 0 else None,
    }


def official_info(path):
    if sha256(path) != RELEASE_HASH:
        raise ValueError("本地 REF ZIP 未匹配 Nightly 01482 发布摘要")
    with zipfile.ZipFile(path) as archive:
        rev = archive.read("reframework_revision.txt").decode("ascii").strip()
        if rev != REVISION:
            raise ValueError("REF 包内 revision 不符")
        return {"revision": rev, "zip_sha256": RELEASE_HASH,
                "dll_sha256": hashlib.sha256(archive.read("dinput8.dll")).hexdigest()}


def file_info(path, include_hash):
    stat = path.stat()
    info = {"path": str(path), "size": stat.st_size,
            "mtime": datetime.fromtimestamp(stat.st_mtime).astimezone().isoformat()}
    if include_hash:
        info["sha256"] = sha256(path)
        after = path.stat()
        if (stat.st_mtime_ns, stat.st_size) != (after.st_mtime_ns, after.st_size):
            raise ValueError(f"{path.name} 仍在写入")
    return info


def session_info(directory, game, include_hash=False):
    log = directory / "re2_framework_log.txt"
    source = directory / DUMP.name
    result = {"directory": str(directory)}
    if log.is_file():
        result["log"] = file_info(log, False)
        with log.open(encoding="utf-8", errors="replace") as stream:
            header = stream.read(16384)
        rev = re.search(r"Commit hash: ([a-fA-F0-9]{40})\b", header)
        current = re.search(r"Current game path: (.+)", header)
        result["commit"] = rev[1].lower() if rev else None
        result["path_matches"] = Path(current[1].strip()) == Path(game["root"]) if current else None
    if source.is_file():
        result["export"] = file_info(source, include_hash)
        if game["last_updated"]:
            result["predates_game_update"] = source.stat().st_mtime < game["last_updated"]
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, help="Steam appmanifest_2246340.acf 路径")
    parser.add_argument("--hash-export", action="store_true", help="对各处导出计算 SHA-256")
    args = parser.parse_args()
    try:
        manifest = args.manifest or locate_manifest()
        game = steam_info(manifest)
        root = Path(game["root"])
        dll = root / "dinput8.dll"
        dirs = [root, Path(os.environ["APPDATA"]) / "REFramework/MonsterHunterWilds"]
        report = {
            "manifest": str(manifest), "steam": game,
            "official_01482": official_info(RELEASE) if RELEASE.is_file() else None,
            "game_dll": file_info(dll, True) if dll.is_file() else None,
            "sessions": [session_info(d, game, args.hash_export) for d in dirs],
            "local_export": file_info(DUMP, args.hash_export) if DUMP.is_file() else None,
        }
        print(json.dumps(report, indent=2, ensure_ascii=False))
    except (OSError, KeyError, ValueError, zipfile.BadZipFile) as exc:
        parser.exit(2, f"环境读取失败：{exc}\n")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    main()
