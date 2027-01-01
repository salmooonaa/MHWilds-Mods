# Phase 5 · 四个独立 FMM 包

2027-01-01　0.1.3 目标为 Steam 版 1.043.00.0，Build 26623353，REFramework Nightly 01482（f9bd6498，TDB 81）。沿用先前取消实机测试的范围。四项功能均按 Lua 路线实现，成品交付到项目内 [dist](../dist)。没有替换游戏资源、部署成品或操作存档。[本次修复与复测](0.1.3-连续模拟复查.md)

## 发布清单

| ZIP | 版本 | 字节数 | SHA-256 |
|---|---|---:|---|
| [MHWilds_LowestLegalMonsterHP.zip](../dist/MHWilds_LowestLegalMonsterHP.zip) | 0.1.3 | 7,215,320 | `201cebdbd501a8fd10d99ff41137908592ae011129eb3b0ff499587cac86aa26` |
| [MHWilds_UnlockAllLayeredArmor.zip](../dist/MHWilds_UnlockAllLayeredArmor.zip) | 0.1.3 | 7,216,708 | `c4e91aaca05f8d1841eb630459d416080f0b4d464b3d98adf5a0935c76a27783` |
| [MHWilds_CustomRandomMealSkills.zip](../dist/MHWilds_CustomRandomMealSkills.zip) | 0.1.3 | 7,221,555 | `ee4f6747c8cd6820c5b452666c746e8886aec57162d74650826cac3b0a541311` |
| [MHWilds_ReduceElementalVFX.zip](../dist/MHWilds_ReduceElementalVFX.zip) | 0.1.3 | 7,225,127 | `2dccdfa230e27f204bfdc8bbcfa5c9af718b90004f2c61b51f2c5be57d10d8c9` |

采用中性署名 `MHWilds Mod Project` 和 `category=!Other > RE Framework`。说明保存在各包源码目录，避免 FMM 部署重名的根目录文档。每个 ZIP 都是独立的 Deflate 压缩包。脚本、字体和授权各自有独立路径，四包共 12 个不同的部署文件。每包自己的 `modinfo.ini` 由管理器读取。无个人 JSON、存档、探针、导出、DLL、第三方游戏资产或开发依赖。

## 安装与移除

- 本机已装 REFramework，另有作者的 [FMM v3.086 压缩包](https://www.patreon.com/FluffyQuack/posts/fluffy-mod-36745578)。仅核过压缩包版本和完整性，未运行管理器。REF 加载脚本，FMM 管理包文件。没有 `natives/STM` 资产，**无需 Loose File Loader**。
- 退出游戏，在 FMM 选择 Monster Hunter Wilds，导入需要的 ZIP 并启用。启动后在 `Insert → Script Generated UI` 展开各自菜单。已有同名手工脚本时先核对来源，勿同时加载。版本变化后重查对应签名。
- 升级时关闭游戏并禁用对应旧版，导入同名新包后再启用。卸载时先换回原生已解锁的穿搭并检查个人组合，再退出游戏、禁用和移除目标包，重新启动。保留其他包和共享的 REF。个人配置为 `reframework/data/<ModName>.json`，清除时只移走对应文件。
- 详见[安装及风险说明](../README.md)、部署与清理记录（本地文件 `安装与清理.md`）和 FMM 作者的[打包说明](https://www.patreon.com/FluffyQuack/posts/how-to-package-113314784)、[元数据说明](https://www.patreon.com/posts/61589372)及[手动分类说明](https://www.patreon.com/FluffyQuack/posts/manually-for-mod-77627854)。

## 离线验证

| 检查 | 实际结果 |
|---|---|
| 构建和元数据 | 四个明确文件名与五个必填键通过。源码和 ZIP 内 Lua 分别检查。四包的顶层、文件名、CRC、原始字节、版本、目录隔离、路径和字体许可均通过。发布包由 Python 和 Windows .NET 分别解压校对，16 项文件与源码逐件一致。重复构建摘要一致，`--check` 不改 ZIP |
| 类型和枚举 | [成品签名清单](evidence/release.md)独立复核 118 项方法、219 项字段和 28 组 3,616 个枚举值。常规 34 个入口，特效日志首次启用再注册 8 个。全库查重均为非零且唯一。第三方导出者的实际 Build ID 和 REF revision 未确认 |
| 项目测试 | [测试目录](../tests)中 147 个 unittest 全部通过，未跳过。含数据核验、四个只读探针、四个正式脚本、打包、安装检查与失效对象。Lua 5.4.3 对 4 个成品、4 个探针和 12 个测试脚本进行语法检查，20/20 通过 |
| 绑定模拟 | [独立测试程序](../tests/native/run.py)用 REF 此修订的 sol2 头文件和官方 Lua 5.4.3 编译。四包按真实声明请求注册后，42 个空对象回调检查通过。使用指针参数、带高位杂值的窄整数和限制字段访问的 userdata 对象复跑上述测试中的 74 项，全部通过。另有 [2,154 次故障注入](../tests/native/faults.lua)检查本次操作与下一次恢复。未加载游戏引擎或 REF DLL |
| 新旧版本对照 | 选取 [62 个可比场景](0.1.3-连续模拟复查.md)，从两个版本的 ZIP 读取原脚本交给同一模拟器。0.1.2 通过 5 项，0.1.3 通过 62 项。这组场景针对已发现的问题，不能据此估计玩家遇到问题的概率 |
| 连续操作 | [模拟入口](../tests/simulate.py)从四个最终 ZIP 读取脚本。随机重载 256 个会话、512,000 步，全程不重载 16 个会话、160,000 步，共 672,000 步通过。C++ 模拟器复跑其中 184,000 步，通过且不重复计数 |
| 跨包运行 | 首装和从 0.1.0、0.1.1、0.1.2 升级共四组，每组 26 轮，合计 104 轮。含单装、同载、独立开关、逐包移除、反序恢复、重复加载、配置异常、字体延迟、面板诊断和重置。保留非默认设置与第五套中文预设。两种顺序均验证成品与同名探针互斥 |
| 诊断记录 | 从四个成品 ZIP 读取脚本，用 C++ 和 Lua 模拟启动、空参数及针对性回调。将脚本实际输出的 BOOT 和 CHECK 放入带模拟 REF 加载标记的临时日志，再运行命令行检查。四条诊断均能区分，重置中断及重置完成后不再引用上次结果。检查前后 14 个临时文件的内容和修改时间一致 |
| 文件部署模型 | 从各 ZIP 读取三个脚本或字体相关文件，模拟替换旧脚本、卸载一包及重装。四个用户 JSON、一个无关脚本和其余包均保持字节一致。拒绝多套外层、重复、软链接、越界路径、额外 JSON、语法损坏、修改过的内容及 Windows 大小写冲突 |
| 中文字体 | 用 Windows WPF 分别打开四份 Noto Sans SC Regular，验证最终脚本全部 544 种非空白字符，含 444 个汉字。每个字符均有有效字形、正字宽和非空轮廓。游戏动态文字和 REF 最终绘制未测 |

## 尚无实机结论的部分

- **血量**　现已覆盖值类型副本、同一持有者换怪、唯一编号变化、数组更换与后续档位被改写等模拟。调试记录可以对照结算前后档位与首次最大血量。未实测任务同步、身份切换、支援人数和最终最大血量。
- **幻化**　确认穿戴可由游戏保存。脚本不改永久解锁位。卸载后原生校验可能移除未制作的款式，个人组合中相关槽位可能变成未设置。无法承诺重进和卸载后原穿搭、个人组合完全不变。
- **猫饭**　按两个独立均匀 32 位输出推导条件概率，已独立重算并作双向单锁共十万次抽样。已增加用餐后按需核对两槽启用状态的入口。未实测引擎随机相关性、库存扣除、猎人状态或各菜单实际时序。
- **特效**　只处理已归属本机的可分离请求，未知的旧循环不写入，无法对应标准 Container ID 时显示 `-`。未实测所有武器及材质、闪光效果、声音、帧时间或战斗可读性。
- **FMM**　未实测拖放、分类显示、真实开关、升级或卸载后的游戏冷启动。此次也没有实测游戏内脚本热重载。离线通过不构成这些操作的验收。

本轮复核了 Steam 清单、主程序文件版本与 SHA-256、已部署的官方 REF DLL、项目枚举和解压后的第三方导出，均与来源记录相符。未启动游戏，未将成品放入游戏目录。

## 复查与重建

在工作区根目录使用已有 Windows PowerShell 与项目内工具。[依赖及数据说明](../refs/README.md)列出了工具来源和重建方法。`--check` 只检查现有产物。去掉打包器的 `--check` 会重建四个同名发布包。

```powershell
uv --cache-dir .local/uv-cache sync --locked --offline --check
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest discover -s tests -v
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.native.run
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tools.report_bindings --check
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/build_fmm_zips.py --check
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate --first-seed 1 --seeds 64 --steps 2000
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate --native --first-seed 1 --seeds 24 --steps 1500
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.simulate --no-reload --first-seed 5801 --seeds 4 --steps 10000
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m tests.compare_sessions --native
& .\tools\check_fonts.ps1
```

## 各 ZIP 目录树

[怪物血量使用说明](../mods/MHWilds_LowestLegalMonsterHP/README.md)

```text
MHWilds_LowestLegalMonsterHP.zip
├── modinfo.ini
└── reframework/
    ├── autorun/MHWilds_LowestLegalMonsterHP.lua
    └── fonts/MHWilds_LowestLegalMonsterHP/
        ├── NotoSansSC-Regular.otf
        └── LICENSE
```

[猎人幻化使用说明](../mods/MHWilds_UnlockAllLayeredArmor/README.md)

```text
MHWilds_UnlockAllLayeredArmor.zip
├── modinfo.ini
└── reframework/
    ├── autorun/MHWilds_UnlockAllLayeredArmor.lua
    └── fonts/MHWilds_UnlockAllLayeredArmor/
        ├── NotoSansSC-Regular.otf
        └── LICENSE
```

[自炊猫饭使用说明](../mods/MHWilds_CustomRandomMealSkills/README.md)

```text
MHWilds_CustomRandomMealSkills.zip
├── modinfo.ini
└── reframework/
    ├── autorun/MHWilds_CustomRandomMealSkills.lua
    └── fonts/MHWilds_CustomRandomMealSkills/
        ├── NotoSansSC-Regular.otf
        └── LICENSE
```

[属性特效使用说明](../mods/MHWilds_ReduceElementalVFX/README.md)

```text
MHWilds_ReduceElementalVFX.zip
├── modinfo.ini
└── reframework/
    ├── autorun/MHWilds_ReduceElementalVFX.lua
    └── fonts/MHWilds_ReduceElementalVFX/
        ├── NotoSansSC-Regular.otf
        └── LICENSE
```
