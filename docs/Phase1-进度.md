# Phase 1 · 血量档位实现与证据

以下记录初版 0.1.0。后续变更见 [0.1.1 复查](0.1.1-复查.md)、[0.1.2 生效排查](0.1.2-实机生效排查.md)和 [0.1.3 连续模拟复查](0.1.3-连续模拟复查.md)。

2026-12-31　标题 1.043.00.0，Steam Build 26623353，程序文件 1.43.0.0，REF Nightly 01482 / f9bd6498，TDB 81。[脚本与使用方法](../mods/MHWilds_LowestLegalMonsterHP/README.md) · [初始检索](Phase0-血量.md) · [完整签名](evidence/hp.md)

用户通过 Phase 0 后曾短暂部署[只读探针](Phase1-血量探针.md)，未收到运行样本。用户随后取消实机测试。已撤下探针，成品仅存于项目中。以下把静态证据、模拟结果和运行时缺口分列。

## 选点与静态核对

按第三方 JSON 的完整声明、函数标识及本机枚举确定候选。再以本机安装的 `MonsterHunterWilds.exe` 为只读输入，用已有的 `objdump.exe` 核对相关普通玩法函数的调用和字段访问。原件摘要见[来源记录](Phase0-来源.json)。下列地址仅用于复查这个构建，脚本内不使用任何程序地址或对象偏移。

| 本机检查点 | 观察及作用 |
|---|---|
| `app.EnemyManager.create` 611233 | 在 `0x14a01ffeb` 调用 `setupNetSyncRandomValue` 611235。后者对路线、难度、体型分别调用不同代码，调用点为 `0x14a02068f`、`0x14a0206d9`、`0x14a020720`。使用这个入口的返回阶段处理已完成的本地抽取。 |
| 难度分支 611401 | 接收数组存在时使用原有数组。负调整范围跳过本地抽取。`0x14a033ac8` 与 `0x14a033aef` 两次调用 `lotteryDifficultyRateRandom`，结果分别进 `DifficultyRandomArray` 的 0、1 元素。本机枚举为 `HEALTH=0`、`ATTACK=1`。 |
| `app.EnemyUtil.lotteryDifficultyRateRandom` 869120，`0x145636c90` | 依据创建参数中的调整范围索引 `_Setting._Difficulty2._RandomProbabilityTblArray`。原生取余 100，再进入 `cRandomProbabilityTable.lottery` 278790，`0x1444a6180`。按 M3、M2、M1、0、P1、P2 依次扣减，余量进入 P3，输出有符号档位。 |
| `cRandomRateTable.getValue` 278758，`0x1441b15a0` | 档位加 `DifficultyRandomOffset=3` 后对应七个倍率。`getDifficultyRateRandom` 869119（`0x1455c7340`）分别读取不同用途的档位和倍率行。 |
| `getMaxHealth_Difficulty` 869131，`0x145637530` | 直接取血量槽并在 `0x1456376d5` 调倍率读取器，单独挂接 `getDifficultyRateRandom` 会遗漏这条内联路径。后续仍有任务、人数、历战和个体修正。`applyDifficulty_Health` 721329 读取人数、调用该方法并自行结算。 |
| `System.Int32[].Get(System.Int32)` 与 `Set(System.Int32, System.Int32)` | `0x147479fa0` 与 `0x147479fb0` 分别为按索引读写。只在实际档位高于最低档时写回 `HEALTH`，立即复读，失败时尝试恢复。没有修改共享表、网络封包、当前或最大血量。 |

实际候选必须同时满足声明权重大于零、落在原生可达区间、血量倍率为有限正数。原档本身不在这个集合或查值失败时跳过。比较实际倍率，允许非单调或并列。每只怪物独立判断，不用固定任务表或星级推断，固定档与相同最低倍率无需写入。

[历史表样本](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/MHWS-in-json/natives/STM/GameDesign/Enemy/CommonData/Data/EmCommonDifficulty2.user.3.json#L15878-L15950)仅提供离线测试的四行分布及示例倍率。其[计算脚本](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/src/database/missions/health.py#L65-L84)不能证明当前补丁的具体数值。发布 Lua 不包含这些权重或倍率。

## 权限与失效保护

- `app.Net_SessionService.isQuestSessionHost(System.Boolean)` 645807（`0x148ac3d80`）的真分支检查有效会话，普通网络检查本机和房主成员号，本地会话检查任务状态及 `IsQuestHost`。配合 `isSessionHost(QUEST, true)` 645809 与 `isOnline(QUEST)`。活动网络任务还要求成员号非负、相同、状态有效。本地会话排除等待加入。
- `isMultiplay(QUEST)` 645799 判断任务成员状态。`cSessionParam.clear`（`0x14c19d050`）清理两个成员号为 -1。单人路径同时要求任务离线、非多人、状态 INACTIVE、成员号均已清空。任何路径均排除切换、离开和结束，生成前后再次判定身份。
- `SYNC_TYPE` 只接纳 AUTO、ONLY_MASTER、ONLY_LOCAL 和 ONLY_MASTER_FOR_KEEP_QUEST。除明确的 ONLY_LOCAL，怪物自身还需无指定主机或由本机负责。跨端接收的随机数组一律不改。对象已销毁、仅读到部分字段、类型不符、参数失效或线程上下文缺失时保留原流程。
- 只在调试开启时关联最近一只大型怪物。通过地址、UniqueIndex 和 EmID 比对首次血量应用，时间窗 900 帧，最多保存 3,600 帧的标量。没有为比较原血量追加一次抽签。

## 离线验证和边界

[Python 测试](../tests/test_hp_mod.py)从 SQLite 类型索引取真实字段和方法交给 [Lua 5.4.3 模拟环境](../tests/hp_mod_mock.lua)。9 项测试覆盖四类分布、200 组随机权重与非单调倍率、固定和零权重、普通及本地房主、客机、身份切换、嵌套多怪、接收数组、对象失效、回调途中关停、读写失败、配置损坏、调试和重复加载。零次额外抽签，断言攻击槽保持原值。复跑命令如下。

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest tests.test_hp_mod -v
```

本机程序里的调用关系不能确定所有任务都经过该入口。任务房主切换的真实时序、同步侧接收结果、支援人数变化和面板可见的最终数值均未实机验收。若以后补测，优先在同任务对照固定档、单人浮动档、不同人数与客机场景，核对首次最大血量。
