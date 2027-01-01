# 本机构建与检索

在工作区根目录用 PowerShell 执行。导出、索引、依赖及外部工具都不随 Mod 分发。本项目已按用户指示改用第三方导出，停止在本机重提。它只提供候选，实机加载时还要逐条校验。

## 核对与建库

1. 运行 `uv sync --locked`，再运行 `uv run python tools/check_environment.py`。指定其他库时可加 `--manifest "…\steamapps\appmanifest_2246340.acf"`。只记录当前构建、目标构建、游戏主程序是否存在、DLL 摘要、当前 REF 日志头中的修订与路径匹配情况、两个持久目录的导出时间。脚本不操作 Steam 或存档。
2. 独立核对游戏标题版本和已安装的非零 `buildid`。等 Steam 完成更新，核对主程序及当前会话的 REF 日志。确认日志中的游戏目录、修订号和 DLL 来源。旧日志、包内版本和目标构建不能单独证明游戏实际加载的版本。
3. 当前 `refs/il2cpp_dump.json` 由[指定的 build-data 发布包](https://github.com/dzxrly/MHWS-NS2-Graphics-Preset-for-PC/releases/tag/build-data)解压而来。本机文件为 `refs/Enums_Internal.hpp`。二者记录见[来源清单](../docs/Phase0-来源.json)。`tools/check_environment.py` 的 `local_export` 仅表示项目内路径。不要将本地保存时间当作作者导出时间，也不要以同名文件代替校验。
4. 先执行 `verify`。仅在缺少索引或输入变动时使用 `build`。建库完整读取根对象和每个类型，成功后替换项目内唯一的 `.local/il2cpp.sqlite3`。失败时保留原索引。查询检查来源路径、大小和修改时间，`verify` 另做全量 SHA-256 比对。更换构建后重新核对来源和本机运行时签名，未确认前不沿用旧 Hook。

```powershell
uv --cache-dir .local/uv-cache run --locked python tools/search_dump.py verify
uv --cache-dir .local/uv-cache run --locked python tools/search_dump.py search --preset host --section methods
uv --cache-dir .local/uv-cache run --locked python tools/search_dump.py search --preset hp --section fields
uv --cache-dir .local/uv-cache run --locked python tools/search_dump.py search 'quest|mission' 'weight|rate' --limit 20
uv --cache-dir .local/uv-cache run --locked python tools/search_dump.py search --owner app.EnemyUtil --name getDifficultyRateRandom --section methods --limit 0
uv --cache-dir .local/uv-cache run --locked python tools/compare_enums.py
uv --cache-dir .local/uv-cache run --locked python tools/report_symbols.py
```

预设按阶段分为 `host / hp / tier`、`armor / ownership`、`meal / pool`、`effect / hit`。词组内任选，词组间取交集。词表用于初筛，零命中时放宽词组，并逐一反查字段类型、属性访问器、声明类型和父类。检索默认限于 `app.*` 与 `via.*`，指定 `--owner` 或 `--include-system` 可查看其他命名空间。结果逐行输出 JSON，默认最多 50 条，列举重载时用 `--limit 0`。相同函数地址还需单独查共享实现。

枚举比较逐个检查本机完整类型名、枚举成员和底层整数表示。结果在 `.local/enum-summary.json` 和 `.local/enum-diff.tsv`。原型报告按 `docs/selection/` 精确选择成员，查找同一声明下的所有重载，检查全库同址数量。输出覆盖 `docs/evidence/` 中的四份生成文档，手写分析放在上一级目录。

## 如何读证据

- `pointer` 是原件的 JSON Pointer。类型行保留标量元数据和泛型实参，成员行的 `details` 保留该成员信息。序列化描述和 RSZ 推测名不作实际字段证据，查原件时再单独核对。
- [REF 方法导出](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/tools/ObjectExplorer.cpp#L1466-L1590)将方法名与十进制 ID 拼接。仅去除匹配 ID 的末尾数字。`prototype` 按 [SDK 查找实现](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/shared/sdk/RETypeDefinition.cpp#L493-L582)生成，保留参数顺序，返回与修饰信息在 `details` 中。导出无 `params` 时记录零参候选，因导出可能提前中断，需和[运行时计数、有序类型、声明类、返回值、静态性](https://refdocs.praydog.com/api/types/REMethodDefinition.html)再次核对。排除空函数、桩、泛型定义、歧义及未隔离的共享入口。
- [枚举的导出逻辑](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/tools/ObjectExplorer.cpp#L1989-L2064)可能按无符号宽度读取。结合父类、底层类型、字段类型和 Static、Literal 标记核对，保留原值。缺失值不补零。反射成员只作线索。单例需在 [Object Explorer 的两类单例列表](https://refdocs.praydog.com/api/sdk.html)及实际生命周期中核实。

## 本地工具

- [REF Nightly 01482](https://github.com/praydog/REFramework-nightly/releases/tag/nightly-01482-f9bd6498fe44658329ed1486b26f7941a872520a) 来自[官方构建](https://github.com/praydog/REFramework/actions/runs/52807111407)的 artifact `18286456933`。外层 SHA-256 为 `03f209c80994fdd9b20177bf22fe47b09be0802b2f8827d456cfd1f53d3b9aa0`。内层 `official/REFramework.zip` 的发布摘要与修订号由 `check_environment.py` 校验。非 VR Lua 环境仅用包内的 `dinput8.dll`，不覆盖已有文件。
- [FMM 作者页](https://www.patreon.com/FluffyQuack/posts/fluffy-mod-36745578)指向的 `official/modmanager.zip` 内部版本为 v3.086，已校验 ZIP 各项 CRC。本地 SHA-256 为 `b2ac6bdb58f3726cbcc6730d2000b205d4c8c6adab3b769f2500060adf769fdf`，仅用于后续比对。验收前重新核对实际版本、游戏路径和部署行为。
- `official/NotoSansSC/` 中的[简体中文字体](https://github.com/notofonts/noto-cjk/blob/f8d157532fbfaeda587e826d4cd5b21a49186f7c/Sans/SubsetOTF/SC/NotoSansSC-Regular.otf)及[许可](https://github.com/notofonts/noto-cjk/blob/f8d157532fbfaeda587e826d4cd5b21a49186f7c/Sans/LICENSE)已按上游 Git 对象 ID 逐件核对，分别为 `fc0fda9394367c16c1af7555a2ae4d5e2e6a6f02` 和 `d952d62c065f3f35fb83a173496e90b21525aef3`。各包独立携带，菜单加载和字形显示要逐包实测。
- [REF 内置 Lua 头文件](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/dependencies/lua/src/lua.h#L19-L27)标示 5.4.3。检查器使用 [Lua 官方源码](https://www.lua.org/ftp/) `lua-5.4.3.tar.gz`，SHA-256 为 `f8612276169e3bfcbcfb8f226195bfc6e466fe13042f1076cbde92b7ec96bbfb`。词法、解析和代码生成源文件与 REF 对应版本一致，调试和虚拟机部分有差异。用 `uv run python tools/check_lua.py <脚本路径> …` 逐个检查语法，用 `uv run python -X utf8 -m unittest discover -s tests -v` 回归测试。

如需在空目录重建项目内的 Lua 工具，核对上述源码摘要后使用本机 UCRT GCC。运行前确认目标目录没有需要保留的文件。

```powershell
New-Item -ItemType Directory -Path .local -Force | Out-Null
tar.exe -xzf refs/official/lua-5.4.3.tar.gz -C .local lua-5.4.3/src lua-5.4.3/README
Push-Location .local/lua-5.4.3/src
try {
    $common = Get-ChildItem -File -Filter '*.c' | Where-Object Name -NotIn 'lua.c','luac.c' | Sort-Object Name | Select-Object -ExpandProperty Name
    foreach ($target in 'luac','lua') {
        gcc.exe -std=gnu99 -O2 -DLUA_COMPAT_5_3 -static -s '-Wl,--no-insert-timestamp' @common "$target.c" -lm -o "..\$target.exe"
        if ($LASTEXITCODE -ne 0) { throw "$target 编译失败" }
    }
} finally {
    Pop-Location
}
```

## 复查 Lua 参数和 REF 绑定

这是可选的开发检查。游戏只需相应的发布包与可用的 REFramework。项目里的[检查模组.cmd](../检查模组.cmd)直接调用 [check_runtime.py](../tools/check_runtime.py)，无须编译下列测试程序。

[绑定测试](../tests/native/run.py)沿用上述 Lua 5.4.3 官方源码、本机 UCRT GCC 和 G++。本项目缓存了 [REF 对应版本的 sol2 头文件](https://github.com/praydog/REFramework/tree/f9bd6498fe44658329ed1486b26f7941a872520a/dependencies/sol2/single/include/sol)和[许可](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/dependencies/sol2/LICENSE.txt)。如需重建，把该目录的 `sol.hpp`、`config.hpp`、`forward.hpp` 原样放在 `.local/ref-compat-01482/sol/`，把 `LICENSE.txt` 放在上一级。测试先检查 SHA-256 和 Lua 源文件字节，再在项目临时目录编译。GCC 16 用 `-Wno-template-body` 处理单头文件中未实例化的模板，未修改第三方头文件。

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.native.run
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/check_runtime.py
```

第一条命令将 [C++ 测试程序](../tests/native/host.cpp)暴露的类型、字段和方法向量交给真实 Lua 脚本，模拟启动、空对象回调、界面和重置。还会做[单项故障与恢复测试](../tests/native/faults.lua)。使用[参数转换器](../tests/native/pointers.lua)复跑四包业务测试，模拟 REF 的 [指针参数与返回值](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/ScriptRunner.cpp#L853-L926)及[额外参数槽](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/HookManager.cpp#L242-L275)。包括在 Lua 条件判断中为真的零地址指针、窄整数的无关高位以及回调返回后清空参数表。还会将模拟的托管对象、方法、字段和向量封装成 userdata，脚本不能直接读取测试表的内部状态。游戏对象、读写和图形界面均由测试夹具提供，未执行游戏代码或加载真实挂钩。

第二条命令按上次加载位置检查本机安装。可用 `--manifest` 手动指定 Steam 清单，或用 `--log` 指定一份日志。输出含本机路径，外发前请先检查个人信息。[排查说明](../docs/0.1.2-实机生效排查.md)

## 复跑连续操作

[连续模拟器](../tests/simulate.py)默认校验并读取 `dist/` 中实际的 ZIP，逐包提取 Lua 到项目临时目录。每个模组、每个种子对应一个独立 Lua 进程。进程内连续执行事件并检查每一步，遇到异常会报告模组、随机种子和失败步号。开发中使用 `--source` 可跳过安装包改测源码。无需连接游戏、打开 FMM 或部署测试脚本。

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate --mod vfx --first-seed 2 --seeds 1 --steps 207
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate --native --first-seed 1 --seeds 24 --steps 1500
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate --no-reload --first-seed 5801 --seeds 4 --steps 10000
```

`--mod` 可选 `hp`、`armor`、`meal`、`vfx`。`--no-reload` 保留整轮状态并跳过中途重载。缩短步数可以复跑同一段操作。默认最多同时运行两个测试进程，`--jobs 1` 可改为串行。动作输入与猫饭抽选分开取随机数，修改抽选实现不会改变后续模拟的按键顺序。详见[本轮覆盖范围与限制](../docs/0.1.3-连续模拟复查.md)。

需要与 0.1.2 对照时，保留 `.local/baseline-0.1.2/`，运行 `uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.compare_sessions --native`。对照工具检查两版 ZIP，写入 `.local/compare-0.1.2-native.json`。省略 `--native` 时使用 Lua 并写入单独的 `-lua.json` 文件。
