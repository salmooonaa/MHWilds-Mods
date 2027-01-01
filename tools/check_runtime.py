"""Read-only Wilds installation and last REF script-session check. Never loads a Lua file."""
import argparse
from dataclasses import dataclass, field
from datetime import datetime
import json
import os
from pathlib import Path, PureWindowsPath
import re

if __package__:
    from . import build_fmm_zips as fmm, check_environment as env
else:
    import build_fmm_zips as fmm
    import check_environment as env


LOG = "re2_framework_log.txt"
AUTORUN = Path("reframework/autorun")
HP, ARMOR, MEAL, VFX = fmm.NAMES
LABELS = dict(zip(fmm.NAMES, ("怪物血量", "防具幻化", "随机猫饭", "属性特效")))
PROBES = dict(zip(fmm.NAMES, (b"[P1HP]", b"[P2ARM]", b"[P3MEAL]", b"[P4VFX]")))
WAIT = {
    HP: "以单人或任务房主身份进入新任务，等待怪物生成。",
    ARMOR: "重新进入猎人外观装备菜单，打开一个部位列表。",
    MEAL: "在帐篷或烤肉架选齐三种食材，再查看预设。",
    VFX: "使用五属性武器命中目标，建议先在训练场对照。",
}
STAGES = {
    HP: dict(context="生成上下文不可用", network="网络管理器未就绪", role="未确认单人或本机任务房主",
             received="已有同步数据或来源不明", storage="生成回调未配对", authority="本机无此次生成权",
             range="无随机范围", array="无法读取血量档", table="未取到有效难度表", race="生成对象或原档变化",
             verify="写入核对失败，请检查同类模组", fixed="固定档，无需调整", minimum="原档已最低",
             changed="血量档写入后已回读，最终最大血量看游戏结算"),
    ARMOR: dict(context="等待有效外观界面", data="数据未就绪，点刷新后重新进入", service="DLC 判定不可用，保留原版",
                catalog="已读取目录，请检查逐件判定次数", pointer="返回判定失败，检查 REF", extended="已补全外观判定",
                worn="确认结束时已回读补穿", native="原版已应用穿搭", verify="穿戴未核实，请检查穿搭后再保存"),
    MEAL: dict(preview="已收到选材回调，检查面板配方", confirm="已确认，等待结算", no_execute="确认后未收到结算回调",
               pending="等待结算返回", expired="确认超时，未匹配到同次结算", random="两槽原版随机",
               native="原版已符合选择", fallback="保留原版，原因见面板", outside="收到用餐回调，未匹配自炊确认",
               submitted="已提交餐效副本，吃完后点「核对当前餐效」"),
    VFX: dict(context="无法读取游戏状态", category="未识别可处理的属性效果", player="未确认本机猎人",
              source="未确认本机来源", filter="分类或模式保留原样", iterator="匹配后未收到分层回调",
              target="未找到独立目标层", apply="未确认尺寸写入", no_instance="已提交缩放，未核实返回实例",
              reduced="已处理特效请求，请对照画面"),
}
APPLY = dict(session="所属任务或身份已变化", before="结算前档位已改变", during="结算时档位有变", stable="结算前后均为目标档",
             missing="结算接口不可用", timeout="结算观测超时", waiting="等待结算", unverified="无法核实结算档位")
VERIFY = dict(match="四项相符且两随机槽启用", different="当前餐效不同", inactive_slot="技能未全部启用",
              inactive="当前无餐效", unavailable="暂时无法核对")
COUNTS = {
    HP: {"calls": "生成", "checked": "核对", "changed": "调整", "boss": "大型核对", "bossChanged": "大型调整", "faults": "异常"},
    ARMOR: {"calls": "回调", "choices": "候选", "queries": "判定", "extended": "补全",
            "wear": "穿戴", "native": "原版应用", "confirmed": "补穿核实"},
    MEAL: {"previews": "选材", "confirms": "确认", "dining": "用餐回调", "executions": "匹配结算", "submitted": "提交副本"},
    VFX: {"experts": "回调", "matched": "目标", "iterators": "分层", "targets": "目标层", "reduced": "处理",
          "omitted": "省略层", "unconfirmed": "实例未核实", "issues": "异常"},
}
STATE = dict(config="配置异常，原文件受保护", off="开关关闭", idle="当前设置保留原效果",
             incompatible="接口不匹配，保留原版")
MARKER = re.compile(r"\[(" + "|".join(fmm.NAMES) + r")\] (.+)")
TIMESTAMP = re.compile(r"^\[(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)")


@dataclass
class Session:
    game: str = ""
    autorun: str = ""
    revision: str = ""
    loaded: bool = False
    started: float = 0
    failed_hooks: int = 0
    attempted: set = field(default_factory=set)
    boot: dict = field(default_factory=dict)
    checks: dict = field(default_factory=dict)
    errors: set = field(default_factory=set)
    script_errors: set = field(default_factory=set)


def read_log(path):
    """Discard previous Reset scripts runs. Never access a path named in a log."""
    s = Session()
    with path.open("rb") as stream:
        for raw in stream:
            if not any(key in raw for key in (b"[ScriptRunner]", b"MHWilds_", b"Commit hash:",
                                             b"Current game path:", b"[HookManager]")):
                continue
            try:
                line = raw.decode("utf-8").strip()
            except UnicodeDecodeError:
                # REF also logs paths obtained from Windows path::string().
                line = raw.decode("mbcs" if os.name == "nt" else "utf-8", "replace").strip()
            if "Commit hash: " in line:
                s = Session(revision=line.split("Commit hash: ", 1)[1].lower())
            elif "Current game path: " in line:
                s.game = line.split("Current game path: ", 1)[1]
            elif "[ScriptRunner] Module path " in line:
                # Reset can stop before Loading scripts, e.g. on a directory error.
                s = Session(game=s.game, revision=s.revision)
            elif "[ScriptRunner] Creating directories " in line:
                folder = line.split("[ScriptRunner] Creating directories ", 1)[1]
                s = Session(game=s.game, autorun=folder, revision=s.revision)
            elif "[ScriptRunner] Loading scripts..." in line:
                s = Session(s.game, s.autorun, s.revision, loaded=True)
                stamp = TIMESTAMP.match(line)
                if stamp:
                    try:
                        s.started = datetime.fromisoformat(stamp[1]).timestamp()
                    except (ValueError, OSError, OverflowError):
                        pass
            elif s.loaded:
                if "[HookManager] Failed to hook function" in line:
                    s.failed_hooks += 1
                if "[ScriptState] Running script " in line:
                    for name in fmm.NAMES:
                        if line.endswith(name + ".lua..."):
                            s.attempted.add(name)
                if "[error]" in line:
                    for name in fmm.NAMES:
                        if re.search(r"(?<![\w.-])" + name + r"\.lua:\d+:", line):
                            s.script_errors.add(name)
                m = MARKER.search(line)
                if not m:
                    continue
                name, body = m.groups()
                if body.startswith(("Disabled:", "Inactive:", "未启用", "disabled at startup",
                                    "blocked by diagnostic", "pass-through: game/TDB/API mismatch")):
                    s.errors.add(name)
                elif body.startswith(("BOOT ", "CHECK ")):
                    fields = dict(re.findall(r"\b([A-Za-z]+)=([a-z0-9._/-]+)(?=\s|$)", body))
                    if body.startswith("BOOT "):
                        s.boot[name] = fields
                        s.checks.pop(name, None)
                    else:
                        s.checks[name] = fields
    return s


def describe(s, name, version):
    if name in s.script_errors:
        return "本次加载记录中有该脚本的 Lua 报错，请先查看 ScriptRunner 的错误提示。"
    if name in s.errors:
        return "初始化失败或探针占用。查看本包 REF 日志。"
    boot = s.boot.get(name)
    if not boot:
        if name in s.attempted:
            return "REF 尝试运行，未见新版启动记录。检查脚本报错、旧版或探针。"
        return "未见本包启动记录。检查 REF 的 Known scripts 勾选、目录和日志级别。"
    check = s.checks.get(name)
    if boot.get("v") != version or (check is not None and check.get("v") != version):
        return "日志版本与工作区不同，忽略旧结果。"
    data = check or boot
    state = data.get("state")
    code = data.get("code")
    if state in STATE:
        detail = STATE[state]
    elif state == "queued":
        detail = "只确认脚本已请求挂接。" + WAIT[name]
    elif check and state == "observed":
        detail = STAGES[name].get(code, "收到回调，阶段未知")
        if name == HP and data.get("apply") in APPLY:
            detail += "。最近大型怪物" + APPLY[data["apply"]]
        if name == MEAL and data.get("verify") in VERIFY:
            detail = "上次主动核对显示" + VERIFY[data["verify"]]
    else:
        detail = "记录不完整，不能确认回调。"
    counts = [label + " " + data[key] for key, label in COUNTS[name].items()
              if re.fullmatch(r"\d{1,12}", data.get(key, ""))]
    if boot.get("reader") == "false":
        counts.append("餐效核对不可用")
    if boot.get("issues", "0") != "0":
        counts.append("启动时有接口未通过检查")
    return ("上次诊断 · " if check else "启动时 · ") + "  ".join([detail] + counts)


@dataclass
class Scan:
    files: dict = field(default_factory=lambda: {name: [] for name in fmm.NAMES})
    unreadable: set = field(default_factory=set)


def find_scripts(root):
    """Match by filename or the mod's own declaration, including renamed probes and old copies."""
    found = Scan()
    folder = root / AUTORUN
    if not folder.is_dir():
        return found
    for p in folder.iterdir():
        if not p.is_file() or p.suffix.lower() != ".lua":
            continue
        try:
            with p.open("rb") as stream:
                header = stream.read(2048)
        except OSError:
            # Do not hide a partial scan or disclose unrelated script names.
            found.unreadable.add(p.stem.casefold())
            continue
        for name in fmm.NAMES:
            match = re.search(rb'(?m)^local [^\n=]+=\s*"(?:__)?' + name.encode() + rb'(?:_probe)?"', header)
            if p.stem.casefold() == name.casefold() or match:
                found.files[name].append((p, PROBES[name] in header))
    return found


def inspect(root, name, scripts, started=0):
    path = root / fmm.members(name)[1]
    present = [p for p, probe in scripts if not probe and p.suffix == ".lua"]
    notes = []
    if any(probe and p.suffix == ".lua" for p, probe in scripts):
        notes.append("有同名只读探针，不能与成品同时加载")
    if len(present) > 1:
        notes.append("多份成品可能抢先加载")
    if any(p.suffix != ".lua" for p, _ in scripts):
        notes.append("REF 只自动识别小写 .lua 后缀")
    if not present:
        misplaced = (root / "reframework" / AUTORUN, root / "autorun", root / name / AUTORUN,
                     root / AUTORUN / name, root / AUTORUN / "reframework/autorun")
        if any((folder / path.name).is_file() for folder in misplaced) or path.with_suffix(".lua.txt").is_file():
            notes.append("目录层级或扩展名错误，脚本应直接位于 reframework/autorun")
        return None, "  ·  ".join(notes or ["未找到成品脚本"])
    actual = next((p for p in present if p.name == path.name), present[0])
    if actual.name != path.name:
        notes.append("脚本已改名")
    source = fmm.MODS / name / fmm.members(name)[1]
    try:
        same = actual.stat().st_size == source.stat().st_size and env.sha256(actual) == env.sha256(source)
        notes.insert(0, "脚本一致" if same else "脚本与工作区不同，可能为旧版或已修改")
    except OSError:
        same = False
        notes.insert(0, "无法核对脚本，请检查文件权限或稍后再试")
    font = root / "reframework/fonts" / name / fmm.FONT
    try:
        if not font.is_file():
            notes.append("缺少中文字体，补齐同包字体后请重启游戏")
        elif env.sha256(font) != fmm.FONT_DIGESTS[fmm.FONT]:
            notes.append("字体与发布包不同，若显示异常请恢复同包字体并重启游戏")
        elif started and font.stat().st_mtime > started + 1:
            notes.append("字体较上次加载更新，若中文显示异常请完全退出并重启游戏")
    except OSError:
        notes.append("字体无法读取，请检查文件权限")
    conflict = len(present) > 1 or any(probe and p.suffix == ".lua" for p, probe in scripts)
    return (actual if same and not conflict else None), "  ·  ".join(notes)


def report(game, roots, path=None):
    baseline = json.loads((fmm.ROOT / "docs/Phase0-来源.json").read_text(encoding="utf8"))["local"]
    dll = roots[0] / "dinput8.dll"
    build = game["installed_build"]
    build_ok = build == baseline["steam_buildid"]
    ref_ok = dll.is_file() and env.sha256(dll) == baseline["ref_dll_sha256"]
    yield "《怪物猎人：荒野》模组检查  ·  仅查看文件和日志"
    yield "Steam 游戏目录 " + str(roots[0])
    yield "Build " + str(build or "未检测到") + (" 与基准一致" if build_ok else " 与基准不符或游戏缺失")
    yield "REF " + ("DLL 与基准一致" if ref_ok else "DLL 版本不同" if dll.exists() else "未找到 dinput8.dll")
    if path is None:
        logs = [d / LOG for d in roots if (d / LOG).is_file()]
        path = max(logs, key=lambda p: p.stat().st_mtime, default=None)
    try:
        s = read_log(path) if path is not None else Session()
    except OSError:
        yield "日志无法读取，以下仅检查安装文件。"
        s = Session()
    active = next((d for d in roots if PureWindowsPath(s.autorun) == PureWindowsPath(d / AUTORUN)), None)
    if path is not None:
        yield "读取日志 " + str(path)
    if s.game and PureWindowsPath(s.game) != PureWindowsPath(roots[0]):
        yield "日志属于另一个游戏目录，忽略运行结果。"
        s, active = Session(), None
    elif not s.loaded:
        yield "尚无可用的 REF 脚本加载记录。"
    elif active is None:
        yield "日志中的脚本目录无法核实，忽略运行结果。"
    else:
        yield "上次加载目录 " + str(active / AUTORUN)
        if s.started:
            yield datetime.fromtimestamp(s.started).strftime("加载时间 %Y-%m-%d %H:%M:%S")
        if s.revision and s.revision != baseline["ref_revision"]:
            yield "日志中的 REF 版本与开发基准不同。"
        if s.failed_hooks:
            yield f"REF 有 {s.failed_hooks} 条挂接失败记录，仅凭方法名无法归属到具体模组。"
    if not s.loaded or (game["last_updated"] and s.started and s.started < game["last_updated"]):
        if s.loaded:
            yield "日志早于本次游戏更新，忽略运行结果。"
        active = None
    scans = {d: find_scripts(d) for d in roots}
    if any(scan.unreadable for scan in scans.values()):
        yield "有 Lua 文件无法读取，无法排除重复加载，请检查文件权限。"
    matched = 0
    for name in fmm.NAMES:
        version = fmm.metadata((fmm.MODS / name / "modinfo.ini").read_bytes(), name)["version"]
        yield f"\n{LABELS[name]}  {version}  ·  {name}"
        for d in roots:
            if d != roots[0] and d != active and not (d / AUTORUN).exists():
                continue
            if name.casefold() in scans[d].unreadable:
                script, status = None, "同名脚本无法读取"
            else:
                script, status = inspect(d, name, scans[d].files[name], s.started if d == active else 0)
            location = "游戏目录" if d == roots[0] else "AppData"
            if active and d != active:
                location += "（上次未从此目录自动加载）"
            yield f"  {location}  {status}"
            if script and (not active or d == active):
                matched += 1
            if d == active and script:
                try:
                    updated = s.started and script.stat().st_mtime > s.started + 1
                except OSError:
                    yield "  检查期间脚本不可用，忽略运行记录。"
                    continue
                if updated:
                    yield "  脚本较上次加载更新，忽略旧记录。"
                else:
                    yield "  " + describe(s, name, version)
    yield "\n只需检查已启用的包。文件一致和请求挂接都不能证明游戏效果。"
    if matched:
        yield "在游戏中触发目标操作后，点对应菜单的「写入诊断日志」，再运行本检查。"
    else:
        yield "未在可用位置确认本版成品。退出游戏，核对 FMM 游戏目录并从 dist 导入需要的 ZIP，再启用。"


def main():
    parser = argparse.ArgumentParser(description="只读检查四个独立模组和最近一次 REF 脚本加载，按需安装即可。")
    parser.add_argument("--manifest", type=Path, help="Steam 的 appmanifest_2246340.acf")
    parser.add_argument("--log", type=Path, help="手动指定 REF 日志，默认查看两个候选目录中最近的当前日志")
    args = parser.parse_args()
    try:
        manifest = args.manifest
        if not manifest:
            try:
                manifest = env.locate_manifest()
            except OSError:
                manifest = Path("D:/Steam/steamapps") / env.MANIFEST
                if not manifest.is_file():
                    raise
        game = env.steam_info(manifest.resolve())
        roots = [Path(game["root"])]
        if os.environ.get("APPDATA"):
            roots.append(Path(os.environ["APPDATA"]) / "REFramework/MonsterHunterWilds")
        for line in report(game, roots, args.log):
            print(line)
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(2, f"检查未完成，请核对指定的清单、日志路径和读取权限。\n{exc}\n")


if __name__ == "__main__":
    main()
