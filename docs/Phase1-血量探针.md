# Phase 1 · 血量只读探针

**探针已撤下**　[探针 v0.1.0](../probes/phase1/MHWilds_LowestLegalMonsterHP.lua) 仅记录原生调用，未在实机运行。按用户最新要求取消实测，探针不入包。以下是留存的可选诊断步骤，无需执行。手动诊断时先退出游戏并在 FMM 停用血量成品，只在无同名文件时临时复制探针至 `reframework/autorun/`。查完只撤下探针，勿让二者同时加载。部署记录（本地文件 `安装与清理.md`） · [成品情况](Phase1-进度.md)

## 可选诊断流程

1. 从 Steam 启动，到稳定的标题画面。按 `Insert` 打开 REF，只进入 `ScriptRunner`。点 `Spawn Debug Console`，然后点一次 `Reset scripts`。不用打开 DeveloperTools 或 ObjectExplorer。
2. 查看 `[P1HP] BOOT` 和 `[P1HP] QUEUED queued=7/7 gaps=0`。前者显示游戏和框架，后者表示通过声明核对并请求注册。看到 `BLOCKED`、`GAP`、脚本错误或无法启动就先报现象，无需继续进任务。
3. 以单人方式正常游玩至首次大型怪物出现。新角色可用剧情第一次遭遇，不要求立即刷多次或联机。留意同一 `ctx` 下的 `SYNC`、`RATE`、`MAX`、`APPLY`。只需反馈场景、出现的怪物和是否出现标记或异常。可在 `Script Generated UI → MHWilds | HP probe (read only)` 点 `Log probe status` 输出计数。不用上传整个日志。

若已有画面或场景异常，先保留现状反馈。只观察到标题画面只能证明启动。未命中不等于合法最低档为零，继续核对实际执行链。

## 证据解释

| 标记 | 含义 |
|---|---|
| `SYNC` | `EnemyManager.setupNetSyncRandomValue` 的前后快照，含创建参数、接收数组、调整范围、任务与会话 |
| `DRAW`、`TABLE P` | 原生 `cRandomProbabilityTable.lottery` 的行、实参、原始返回和原权重字段。没有重新调用抽签函数 |
| `VALUE`、`TABLE V` | 原生 `cRandomRateTable.getValue` 的行、索引与返回倍率。字段按 M3、M2、M1、0、P1、P2、P3 展示，行列编码仍须核实 |
| `RATE` | `EnemyUtil.getDifficultyRateRandom` 的用途枚举、原数组、倍率和对应上下文。分开观察 HEALTH 与 ATTACK |
| `MAX` | `EnemyUtil.getMaxHealth_Difficulty` 的布尔实参和原生返回，不猜实参含义 |
| `APPLY` | `cEnemyContext.applyDifficulty_Health` 的前后值。进入时对象未就绪则不主动读血量。退出时重新验证对象和血量容器 |
| `HOST` | `Net_SessionService.isQuestSessionHost` 的实际布尔参数与返回。对照任务会话类型、状态、离开标志和成员索引。没有主动发起网络操作 |

`f` 为脚本帧序，`t` 为调用线程，`#` 后为进入顺序。相同编号的 enter 和 exit 配对。嵌套返回可能先输出内层事件。临时 `ctx`、`row` 仅在短采样窗口内关联，不是持久 ID。`?` 表示未取得，零和 false 另行保留。角色判断不能仅用成员编号相等、在线或单人数量。没有实机对照就不推定参数和倍率的因果关系。

每 1,800 帧重置采样额度与临时编号映射。队列最多 192 行，每 4 帧输出至多 3 行。状态中的 `hits/queuedLines` 为调用次数和排队行数。`pending` 是尚未输出的行数，`dropped` 与 `capped` 分别表示队列限流及采样限额。日志不完整时不能据此否定原生行为。

## 核对范围

- 标题 `1.043.00.0`，Build `26623353`，REF `01482 / f9bd6498`，TDB 81。[Phase 0 声明与重载](evidence/hp.md)来自第三方版本，已复验 SHA-256。七个入口在该导出中均为单独非零地址。本机启动时另查声明类型、完整参数和返回、静态性、过滤后的方法列表以及同类、探针入口之间的共享地址。不能据此排除本机所有跨类共享或内联。
- Python 追加核对 `cEnemyContext.Basic → cEmModuleBasic`、`cGameContextHolder` 生命周期字段、`cQuestDirector._QuestData`、`cActiveQuestData`、任务会话 `SessionParam` 及 `System.Int32.m_value`。涉及的 9 组枚举共 1,024 项均与本机对应，其中 3 项需按符号位还原。
- [Lua Hook 参数规则](https://refdocs.praydog.com/api/sdk.html)与[线程内临时存储](https://refdocs.praydog.com/api/thread.html)用于区分实例和静态方法及嵌套调用。仅在本次调用配对期间保留单个原始槽位，返回时重新校验。原返回值按位保留。表格及数组读取参考[REF 数组接口](https://refdocs.praydog.com/api/types/SystemArray.html)，装箱 Int32 读已核实的值字段。
- 本地 Lua 5.4.3 对项目脚本与游戏目录副本的语法检查通过，31 项离线测试通过，含 8 项探针相关测试。使用真实类型声明和模拟对象验证嵌套、失效对象、零值、异常、超大表、限流、重置和原值保留。未证明实机挂接、菜单、热重载和运行时安全性。
- 可用 `uv --cache-dir .local/uv-cache run --locked --offline python tools/read_hp_probe.py --tables --tail 50` 查看当前会话的探针摘要，可加 `--ctx 号码`。原始 REF 日志也需核对排队后是否有安装错误。
