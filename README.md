# 《怪物猎人：荒野》四个独立 Mod

Windows Steam 标题 **1.043.00.0** · Build **26623353** · REFramework Nightly **01482**（`f9bd6498`，TDB 81）· 版本 **0.1.3**

从 [dist](dist) 选取需要的 ZIP，分别导入 Fluffy Mod Manager。每包自带脚本、中文字体和许可。**已做静态核验和离线模拟，游戏效果及 FMM 安装尚未实测。** 见[连续操作模拟与修复](docs/0.1.3-连续模拟复查.md)、[生效排查](docs/0.1.2-实机生效排查.md)及[压缩包校验值](docs/Phase5-进度.md)。

| 独立安装包 | 初始行为 | 操作与边界 |
|---|---|---|
| [怪物血量最低合法档](dist/MHWilds_LowestLegalMonsterHP.zip) | 默认开启，单人或本机任务房主的新生成怪物使用正权重最低血量倍率 | [血量与调试](mods/MHWilds_LowestLegalMonsterHP/README.md) |
| [猎人防具幻化](dist/MHWilds_UnlockAllLayeredArmor.zip) | 默认开启，可浏览、试穿和确认穿戴符合条件的常规外观。付费内容沿用原生权限 | [穿戴与卸载](mods/MHWilds_UnlockAllLayeredArmor/README.md) |
| [自炊随机猫饭技能](dist/MHWilds_CustomRandomMealSkills.zip) | 默认两槽原版随机。选齐三种食材后可锁定其一或两槽，保存 5 套预设 | [预设与冲突](mods/MHWilds_CustomRandomMealSkills/README.md) |
| [减少属性武器攻击特效](dist/MHWilds_ReduceElementalVFX.zip) | 默认把已识别的五属性攻击及命中尺寸调到 35%。异常、附魔、蓄力及记录默认关闭 | [四种模式与训练场记录](mods/MHWilds_ReduceElementalVFX/README.md) |

## 升级到 0.1.3

退出游戏，在 FMM 停用要升级的旧包，导入同名 ZIP 再启用。**保留现有 JSON**，无需重建预设。启动后打开 `Insert → Script Generated UI`，检查标题末尾显示 `0.1.3`。

本版重点处理切图换怪、换角色后试穿、确认用餐时食材改变和光效播放中切换设置。血量记录会标出任务身份变化，幻化重进列表会重新读表，猫饭会核对提交前的原生数值，特效面板会显示已记录的循环数。

## 装好却没看到变化

1. 缺少菜单或版本号不对时，可下载完整仓库，在根目录运行一次 `uv --cache-dir .local/uv-cache sync --locked`，再双击 [检查模组.cmd](检查模组.cmd)。它只读检查安装位置、脚本版本、字体、探针冲突和最近一次 REF 脚本加载。检查工具无需放进游戏目录。
2. 能看到菜单时，按下表触发一次相应操作。需要排查时再点该包的「写入诊断日志」，重新运行检查工具。无需打开 Debug Console 或导出类型库。

| 模组 | 怎么看是否生效 |
|---|---|
| 血量 | 新任务生成前打开「显示最近生成记录」，观察大型怪物的目标档与结算前后档位。原档已经最低或固定档都无需调整 |
| 幻化 | 重新进入猎人外观部位列表。区分候选、逐件判定、原版应用和确认结束时核实的补穿。出现「请检查穿搭」先检查外观再保存 |
| 猫饭 | 默认双随机。选齐三食材，指定至少一槽并确认。吃完恢复操作后点「核对当前餐效」，查看上次提交和猎人实际状态是否一致 |
| 特效 | 在训练场用属性武器命中，对照 35% 与 100%。更改参数后重新计数。普通诊断无需开启训练场实时抓包 |

出现“未保存”时，检查目录权限后点“重试保存”。“配置异常”表示读取或格式核对失败，脚本会保留原文件。退出游戏后备份并移走对应包的 JSON，再重新启动。猫饭的五套预设都在同一个文件里。

菜单出现方框或缺字时，在检查结果里确认字体与脚本位于同一套 REF 目录。缺少字体时，退出游戏并用 FMM 重新启用完整的同名包，再冷启动。只点 `Reset scripts` 可能继续使用框架缓存的默认字体。

## 安装

1. 退出游戏。按 [REFramework 发布说明](https://github.com/praydog/REFramework-nightly/releases/tag/nightly-01482-f9bd6498fe44658329ed1486b26f7941a872520a)准备兼容版本，确认 `dinput8.dll` 与 `MonsterHunterWilds.exe` 同目录。四包均为 Lua，**无需开启 Loose File Loader**，也不需要导出类型库、打开开发工具、调试控制台或安装开发环境。
2. 使用已有的 Fluffy Mod Manager，或从[作者发布页](https://www.patreon.com/FluffyQuack/posts/fluffy-mod-36745578)下载并解压到单独的可写目录，再运行管理器。
3. 在 FMM 选择 **Monster Hunter Wilds**，核对游戏安装目录。从 [dist](dist) 选择需要的 ZIP，在 GitHub 文件页点击 **Download raw file**。将下载的单个模组 ZIP 原样拖入管理器，按表中对应的 `MHWilds_…` 包名查找并启用。分类配置为 `!Other > RE Framework`，分类显示以管理器版本为准。无需手动再复制 Lua。
4. 从 Steam 启动，按 `Insert` 打开 REF，展开 `Script Generated UI` 下各包独立菜单。猫饭请先选好基础食材、追加食材和佐料。特效仅处理能确认来自本机猎人的请求。血量房主设置可能影响同场玩家，仅限单人或知情同意的队友。
5. 每包在 REF 的 `reframework/data/<ModName>.json` 保存用户设置。通常位于游戏目录，持久目录不可用时也可能位于 `%APPDATA%\REFramework\MonsterHunterWilds\` 下。菜单修改可直接保存，平时无需重载。`ScriptRunner → Reset scripts` 会重置所有 Lua 脚本，不能撤销已完成的用餐、保存和生成结果。

## 升级、停用与卸载

**幻化卸载前先换回原生已解锁穿搭，检查个人组合并正常保存。** 脚本不会写入永久解锁或制作标志。确认穿戴的正常外观数据可随游戏保存，禁用后原版可能卸下未制作外观或将相关组合部位标为未设置。不要用未制作的外观覆盖唯一的常用组合。

退出游戏，在 FMM 停用目标包。升级时导入同名新版再启用，卸载时移除目标包。重新启动后生效。其他三包不依赖它，保留 REF 和其他脚本。各包 ZIP 不携带个人 JSON，可继续沿用设置。仅想恢复某包默认值时，退出游戏后只移走该包的同名 JSON，猫饭包的五套预设也会一起重置。

## 项目资料

- 仓库包含源码、测试、开发文档和四个独立安装包。开发记录提及的本机日志、备份、游戏类型导出和第三方安装程序未随仓库提供。
- [Phase 0 数据来源](docs/Phase0-进度.md)及[最终脚本实际请求的签名与枚举](docs/evidence/release.md)区分本机事实、第三方声明和运行时缺口。
- [血量](docs/Phase1-进度.md)、[幻化](docs/Phase2-进度.md)、[猫饭](docs/Phase3-进度.md)、[特效](docs/Phase4-进度.md)提供具体实现、验证和限制。
- [工具和复查步骤](refs/README.md)适用于继续开发。`probes/` 是独立的只读诊断脚本，成品不依赖它们。请勿把探针与同名成品一起放入游戏。

## 实机验证轻量版与扩展模组（社区共同维护）

[editions/live-verified](editions/live-verified/README.md) 收录了由 **绿叶苦瓜**（[@kirikikiri](https://github.com/kirikikiri)）在 Steam 1.043.00.0（Build 26623353）实机验证通过的轻量独立合集（不改动上方 0.1.3 的任何代码、压缩包或测试）：

- **4 个实机验证轻量版**：自选随机猫饭技能、怪物最低合法血量（单人/初始任务房主，含房主迁移锁死保护）、常规非 DLC 外观幻化解锁（猎人防具/武器与随从防具/武器，保留付费 DLC 原生校验）、减少属性武器攻击特效（单包 7~14 KB，不内置大体积字体）。
- **2 个新增扩展模组**：[减少/删除武器命中粉尘特效](editions/live-verified/mods/MHWilds_ReduceHitDustVFX/README.md)、[屏蔽远程武器「强四射击」音效](editions/live-verified/mods/MHWilds_MuteTetradShotSFX/README.md)（独立单文件脚本，详见 [说明与验证边界](editions/live-verified/README.md)）。
- **互斥提醒**：与上方 0.1.3 同功能的四个模组在 FMM 中请二选一启用，切勿同时勾选两套。详阅 [实机验证轻量版说明与下载](editions/live-verified/README.md)。
