"""Build or independently verify the four standalone FMM Lua archives."""

import argparse
from dataclasses import dataclass
import hashlib
import os
from pathlib import Path
import re
import stat
import subprocess
import sys
import tempfile
from zipfile import BadZipFile, ZIP_DEFLATED, ZipFile, ZipInfo

if __package__:
    from . import check_lua
else:
    import check_lua


ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
MODS = ROOT / "mods"
NAMES = (
    "MHWilds_LowestLegalMonsterHP",
    "MHWilds_UnlockAllLayeredArmor",
    "MHWilds_CustomRandomMealSkills",
    "MHWilds_ReduceElementalVFX",
)
FONT = "NotoSansSC-Regular.otf"
FONT_DIGESTS = {
    FONT: "faa6c9df652116dde789d351359f3d7e5d2285a2b2a1f04a2d7244df706d5ea9",
    "LICENSE": "6a73f9541c2de74158c0e7cf6b0a58ef774f5a780bf191f2d7ec9cc53efe2bf2",
}


@dataclass(frozen=True)
class Package:
    name: str
    version: str
    files: dict[str, bytes]

    @property
    def filename(self):
        return self.name + ".zip"


def check(condition, message):
    if not condition:
        raise ValueError(message)


def members(name):
    return (
        "modinfo.ini",
        f"reframework/autorun/{name}.lua",
        *(f"reframework/fonts/{name}/{file}" for file in FONT_DIGESTS),
    )


def metadata(data, name):
    result = {}
    for line in data.decode("utf-8-sig").splitlines():
        if not line.strip() or line.lstrip().startswith(("#", ";")):
            continue
        key, eq, value = line.partition("=")
        key, value = key.strip().lower(), value.strip()
        check(eq and key and value and key not in result, f"{name} 的 modinfo.ini 存在空项或重复项")
        result[key] = value
    check({"name", "version", "author", "description", "category"} <= result.keys(), f"{name} 元数据不完整")
    check(result["name"] == name and result["category"] == "!Other > RE Framework", f"{name} 名称或分类错误")
    check(re.fullmatch(r"\d+\.\d+\.\d+(?:-[a-zA-Z0-9.-]+)?", result["version"]), f"{name} 版本错误")
    return result


def load_package(name, root=MODS):
    check(name in NAMES, f"未知包名 {name}")
    folder = root / name
    check((folder / "README.md").is_file() and (folder / "README.md").stat().st_size, f"{name} 缺少 README")
    payload = {}
    for item in members(name):
        path = folder / item
        check(path.is_file() and path.resolve().is_relative_to(folder.resolve()), f"缺少或越界 {path}")
        payload[item] = path.read_bytes()
        check(payload[item], f"{path} 为空")
    meta = metadata(payload["modinfo.ini"], name)
    for file, digest in FONT_DIGESTS.items():
        data = payload[f"reframework/fonts/{name}/{file}"]
        check(hashlib.sha256(data).hexdigest() == digest, f"{name} 字体或许可摘要不符")
    source = payload[f"reframework/autorun/{name}.lua"].decode("utf-8")
    check(name in source and "imgui.load_font" in source and ".json" in source, f"{name} 脚本身份或路径不完整")
    check(not any(term in source for term in ("[P1HP]", "[P2ARM]", "[P3MEAL]", "[P4VFX]",
                                              "il2cpp_dump.json", "D:\\Steam\\", "C:\\Users\\")),
          f"{name} 疑含本机路径或诊断脚本")
    return Package(name, meta["version"], payload)


def check_conflicts(packages):
    seen = {}
    for mod in packages:
        for filename in mod.files:
            if filename == "modinfo.ini":
                continue
            normalized = filename.replace("\\", "/").casefold()
            check(normalized not in seen, f"{mod.name} 与 {seen.get(normalized)} 冲突，{filename}")
            seen[normalized] = mod.name


def write_archive(pkg, target):
    with ZipFile(target, "x") as archive:
        for name, data in pkg.files.items():
            entry = ZipInfo(name, (2026, 12, 31, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(entry, data, compress_type=ZIP_DEFLATED, compresslevel=9)


def verify_archive(pkg, target, compiler=check_lua.DEFAULT_LUAC):
    check(target.name == pkg.filename, f"压缩包文件名不符 {target.name}")
    with ZipFile(target) as archive:
        names = archive.namelist()
        check(len(names) == len(set(names)) and set(names) == set(members(pkg.name)),
              f"{target.name} 根目录、清单或文件数量不符")
        for entry in archive.infolist():
            name = entry.filename
            check(entry.file_size == len(pkg.files[name]), f"{name} 长度不符")
            check(entry.compress_type == ZIP_DEFLATED and not entry.flag_bits & 1, f"{name} 压缩格式不符")
            check(not stat.S_ISLNK(entry.external_attr >> 16), f"{name} 禁止链接")
            raw = archive.read(entry)  # verifies ZIP CRC while reading
            check(raw == pkg.files[name], f"{target.name} 与源文件不同，{name}")
            if name.endswith(".lua"):
                check_lua.parse(compiler, raw)
            elif name == "modinfo.ini":
                check(metadata(raw, pkg.name)["version"] == pkg.version, f"{pkg.name} 版本不一致")
    return hashlib.sha256(target.read_bytes()).hexdigest()


def process(verify_only=False, *, root=MODS, dist=DIST, compiler=check_lua.DEFAULT_LUAC):
    packages = [load_package(name, root) for name in NAMES]
    check_conflicts(packages)
    scripts = [root / mod.name / f"reframework/autorun/{mod.name}.lua" for mod in packages]
    check(check_lua.check_files(scripts, compiler) == 0, "源码语法或检查器版本核验失败")
    if not verify_only:
        dist.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(prefix=".fmm-", dir=dist) as tmp:
            for mod in packages:
                target = Path(tmp) / mod.filename
                write_archive(mod, target)
                verify_archive(mod, target, compiler)
            # Only names owned by this builder may be replaced, after all four validate.
            for mod in packages:
                os.replace(Path(tmp) / mod.filename, dist / mod.filename)
    results = {}
    for mod in packages:
        zip_path = dist / mod.filename
        results[mod.filename] = verify_archive(mod, zip_path, compiler)
        print(f"{mod.filename}  v{mod.version}  {zip_path.stat().st_size:,} 字节  SHA-256 {results[mod.filename]}")
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="只核对 dist 已有的四个 ZIP")
    args = parser.parse_args()
    try:
        process(args.check)
    except (OSError, ValueError, BadZipFile, subprocess.SubprocessError) as exc:
        parser.exit(1, f"未能完成打包核对，{exc}\n")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    main()
