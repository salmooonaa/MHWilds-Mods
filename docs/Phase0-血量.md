# Phase 0 · 怪物血量最低合法档

`MHWilds_LowestLegalMonsterHP`　建议先观察**任务权限、每只怪的原始抽取、首次血量结算**。若能证明有独立的血量随机档，并且能在原生同步和结算前识别该档，再仅替换这一次选择。保持任务既定难度、攻击、体型、部位耐久、奖励、参与人数和支援修正。

本机标题 `1.043.00.0`、Steam Build `26623353`、REF `f9bd6498`、TDB 81。第三方类型库的文件版本相符，导出者 Build ID 和 REF 修订未核准。Python 已按 `DifficultyRandom`、`EmParamDifficulty2`、`QuestSessionHost`、`MaxHealth` 及字段和返回类型反查。以下 ID 用于在[完整重载与字段](evidence/hp.md)和 JSON 原件中复核。本机按声明类与完整原型查找，不能直接使用这些 ID 或地址。

## 首轮只读观察

先检查本机方法的声明类、静态性、参数数量与顺序、返回类型、可用入口和共享情况。四个主观察点在第三方导出中各有一个非零且无第二条同址的声明。按自然调用记录，**表的行号不表示已知调用顺序**。没有观察到的值保留为空。

| 声明类型和方法 ID | 完整原型 → 返回类型 | 记录与证伪 |
|---|---|---|
| `app.EnemyManager` 实例 611235 | `setupNetSyncRandomValue(app.cEnemyContextHolder, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE) → System.Void` | 对照进入和返回时的具体怪物、难度 GUID、调整范围、同步类别、已有接收值和随机数组。检查是否也覆盖重入、固定任务及网络接收 |
| `app.EnemyUtil` 静态 869119 | `getDifficultyRateRandom(app.cEnemyContextHolder, app.EnemyDef.DIFFICULTY_RANDOM_TYPE) → System.Single` | 区分 `HEALTH` 与 `ATTACK`，对照同一上下文的原数组和原倍率。检查读数是否也用于 UI、后续人数变化或其他系统 |
| `app.cEnemyContext` 实例 721329 | `applyDifficulty_Health(app.cEnemyContextHolder) → System.Void` | 比对实例、参数内的怪物和血量管理器，记录前后最大血量、当前血量和人数。区分第一次应用与重算 |
| `app.EnemyUtil` 静态 869131 | `getMaxHealth_Difficulty(app.cEnemyContextHolder, System.Boolean) → System.Single` | 记录原生布尔实参和返回值，并与实际血量管理器比对。第二参有 Optional、HasDefault 标记，导出没有参数名或默认值，不能预设含义 |

对象路径为 `app.cEnemyContextHolder._Em → app.cEnemyContext`，以及 `_Chara → app.cCharacterContext.<HealthManager>k__BackingField → app.cHealthManager`。在有效对象上核对 `get_MaxHealth()` 与 `get_Health()`。这两个 getter 在全库分别有 5 和 6 条同址声明，`get_Em()` 有 648 条。只用作受保护读取，不挂到这些共用入口。可用另一路 `app.cEnemyBrowser.get_MaxHealth() → System.Single`（580239）与同一 `_Context` 对照。

## 任务权限与生命周期

| 实际查到的单例线索 | 获取下一级对象 | 需要证明的条件 |
|---|---|---|
| ``ace.GAElement`1<app.MissionManager>.get_Instance()``（242799） | `get_ActiveQuestData() → app.cActiveQuestData`、`get_QuestDirector() → app.cQuestDirector` | 活动任务、进图过渡、结算退出的边界。用任务 ID、`getActiveQuestLv()`、`getActiveQuestMissionType()`、目标难度 GUID 和实例 ID 关联 |
| ``ace.GAElement`1<app.NetworkManager>.get_Instance()``（761938） | `app.NetworkManager._SessionService → app.Net_SessionService._QuestSession → app.net_quest_session.cQuestSession` | 只用任务会话核对房主与本机身份，排除大厅、环境链接和怪物对象的所有者 |
| ``ace.GAElement`1<app.EnemyManager>.get_Instance()``（602168） | `app.EnemyManager._Setting → app.user_data.EnemyManagerSetting._Difficulty2` | 对应难度表在场景就绪后有效。切图及重载后重新取得，避免跨任务复用旧对象 |

三者的闭合泛型父类都有静态 `_Instance`。仍需用 ObjectExplorer 核准托管单例可用性和实际类型。仅发现静态字段不足以证明对象当前存活。

- 主判据候选为 `app.Net_SessionService.isQuestSessionHost(System.Boolean) → System.Boolean`（645807），对照 `isSessionHost(app.net_session_manager.SESSION_TYPE, System.Boolean) → System.Boolean`（645809）。布尔形参是未命名可选值。先看原生调用，不擅自选值。会话类别限定 `QUEST=2`。`LOBBY=1` 只作反例。
- 交叉检查 `app.MissionManager.getActiveQuestHostId() → System.Guid`（639569）与 `app.NetworkManager.isSelfId(System.Guid) → System.Boolean`（766766）是否属于同一标识体系。只记录相等性与有效性，不打印账号或 GUID。另查任务会话父类 `app.net_session_manager.SessionManager._Session` 指向的 `via.network.SessionBase.get_HostMemberIndex()` 和 `get_SelfMemberIndex()`，两者返回 `System.Int32`。未确认有效索引范围时，不能用两个相同的无效值证明房主。
- 单人分支对照 `isOnline(SESSION_TYPE)`、`isMultiplay(SESSION_TYPE)`、`getEnableMemberNum(SESSION_TYPE)`、`getQuestPlayerCount()`、`getJoinCompletePlayerCount()`、任务活动状态和实际测试场景。单人在线、临时仅一名成员、NPC 参加、求救未接入以及 `get_IsMaster()` 均不能单独放行。若找不到肯定的单人证据，必须取得明确的本机任务房主证据。
- 客机、过渡中、身份冲突或不明时静默跳过。任务切换、`evNetHostChange`、`notifyHostChangeQuestSession`、`notifyLeaveQuestSession` 和重载时清空关联，实际处理前复查。禁止改网络包。联机只与知情参与者对照。

## 哪个档合法、哪个档最低

1. 从 `app.user_data.EnemyLayoutDataBossZako.cMainTarget` 或 `app.point_graph_data.ContextLayoutEnemyBase` 反查 `_DifficultyRankId` 和 `_DifficultyAdjustRange`。对照创建参数的 `get_DifficultyRankId() → System.Guid` 与 `get_DifficultyAdjustRange() → System.Int32`。区分任务星级、强度、普通、历战、多目标和特殊固定配置。野外布局的 `cDifficultyWeight._RandomWeight` 与血量档权重分开核对，不改抽取难度或奖励的流程。
2. `app.user_data.EmParamDifficulty2` 有 `_RandomProbabilityTblArray`、`_RandomRateTblArray`。前者元素 `cRandomProbabilityTable` 含七个 Int32 字段 `_ProbM3…_ProbM1, _Prob0, _ProbP1…_ProbP3`，后者元素 `cRandomRateTable` 有对应的七个 Single 字段 `_ValueM3…_ValueP3`。两组列表的 ReadOnlySpan getter 为零地址，优先核实数组。导出有 `app.EnemyDef.DifficultyRandomOffset=3`，静态只读 `RandomRateStepNum` 无值。这些信息不能证明权重一定为正、所有行都能抽到或数组下标一定按偏移编码。
3. 若四个主观察点不足，按需增加 `app.EnemyUtil.lotteryDifficultyRateRandom(System.Int32, app.cRandomHolder) → System.Int32`（869120）、`cRandomProbabilityTable.lottery(System.Int32) → System.Int32`（278790）、`getProb(System.Int32) → System.Int32`（278789）及 `cRandomRateTable.getValue(System.Int32) → System.Single`（278758）。仅观察原本发生的抽取与查询，不补抽。核对实例对应的表行、实际允许范围、每项权重是否直接或累计、边界和偏移编码。静态抽取方法没有血量类型参数，不全局拦截。
4. `app.cEnemyContext.DifficultyRandomArray` 为 `System.Int32[]`，只读对比 `HEALTH=0`、`ATTACK=1` 与原返回，实证它们是数组槽、表号还是用途标识。创建参数另有 `get_DifficultyRandomArrayForReceiveNet()`。存在接收数据时先排除复制流程。导出还列出三个编译器生成的难度、路线和体型辅助方法，第二参数均为 ByRef 值类型，本轮不挂。
5. 按原生允许集合过滤零权重、越界、无效值。保留基准 `cDifficultyRate._Health`、`cUniqueRate._Health`、`cMultiRate._Health`、`EmParamLegendary.getHealthRate` 和人数修正。独立复算各候选的最终最大血量及取整规则，选择最小者。只在正倍率、单调性和范围映射得到实证时才允许以倍率等价比较。固定档、无可选行、映射矛盾时不改。相同最低血量时保留已有合法最低项。实际倍率、公式和舍入均待实机测定。

## 实现时的判定条件

若只读证据表明原生抽取后、同步及血量计算前有稳定且专属的窗口，优先只在该窗口替换已核准的本次血量档，沿用原生后续计算。若同步已经发生，不能靠客户端局部覆盖伪造一致性。若只读到倍率，先证明它能在同一原生初始化链里满足合法档、后续人数调整和房客一致性。证据不足继续追查。

总开关默认开启。每只怪只处理一次，受伤、重入、切图、人数变动均不得回填当前血量。调试对照只有实际观测的原档、原血量才可如此标示，复算值单列。验收包括同条件多次重进、零权重、固定档、多怪、不同任务强度、普通与历战、支援、开关和角色切换。核对攻击、体型、部位耐久与奖励没有连带改变。原版单人、任务房主、客机和大厅创建者不同的场次均须验证，最终以维护者实机反馈为准。
