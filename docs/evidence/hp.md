# 怪物血量 · 导出原型与成员

共 46 个声明类型，101 条方法，143 个字段，0 个属性。方法中 29 条与其他声明共用地址，3 条没有有效入口。

从[候选清单](../selection/hp.json)逐个精确查找并展开同名重载。同址数统计整个第三方 JSON 的 methods，含自身。即使只有一条，也要在本机排查桩函数、内联及实际调用情况。不把同址、抽象、零地址、未实例化泛型或未核准的引用参数直接用作全局 Hook。

所有原型按导出顺序列出参数类型。P1 起的补充信息只列原件非空的参数名、修饰和标志。无 params 键时按零参候选显示。字段默认值保留导出原数，枚举符号位见本机比对。属性读写器是裸名。各行末列均为相对 JSON 根的 RFC 6901 指针。

来源为第三方 build-data，解压后 SHA-256 为 `` a971d6954a6bfcabb69a076668888b7d2587596aa95bca94897bd3ff0d68a59f ``。实际导出者的 Build ID、REF 修订未确认。

## `` app.EnemyManager ``

类型 `` /app.EnemyManager ``　父类 `` ace.GAElement`1<app.EnemyManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setupNetSyncRandomValue(app.cEnemyContextHolder, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.EnemyManager/methods/setupNetSyncRandomValue611235 `` |
| `` create(app.EnemyDef.CONTEXT_SUB_CATEGORY, System.Int32, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE, via.GameObject) `` → `` app.cEnemyManageInfo `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EnemyManager/methods/create611231 `` |
| `` create(System.Int32, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE) `` → `` app.cEnemyManageInfo `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.EnemyManager/methods/create611233 `` |
| `` requestMultiDifficultyChange() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EnemyManager/methods/requestMultiDifficultyChange611342 `` |
| `` evNetHostChange(app.net_session_manager.SESSION_TYPE, System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.EnemyManager/methods/evNetHostChange611340 `` |
| `` get_Setting() `` → `` app.user_data.EnemyManagerSetting `` | 实例 · 同址 151 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EnemyManager/methods/get_Setting611120 `` |
| `` <setupNetSyncRandomValue>g__setupDifficultyRandom\|270_1(System.Int32, app.EnemyManager.<>c__DisplayClass270_0) `` → `` System.Void `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Private \| FamANDAssem \| Static \| HideBySig `` | `` /app.EnemyManager/methods/<setupNetSyncRandomValue>g__setupDifficultyRandom\|270_1611401 `` |
| `` <setupNetSyncRandomValue>g__setupFixedRouteRandom\|270_0(System.Int32, app.EnemyManager.<>c__DisplayClass270_0) `` → `` System.Void `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Private \| FamANDAssem \| Static \| HideBySig `` | `` /app.EnemyManager/methods/<setupNetSyncRandomValue>g__setupFixedRouteRandom\|270_0611400 `` |
| `` <setupNetSyncRandomValue>g__setupModelRandomSize\|270_2(System.Int32, app.EnemyManager.<>c__DisplayClass270_0) `` → `` System.Void `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Private \| FamANDAssem \| Static \| HideBySig `` | `` /app.EnemyManager/methods/<setupNetSyncRandomValue>g__setupModelRandomSize\|270_2611402 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Setting `` → `` app.user_data.EnemyManagerSetting `` | `` Private \| ExposeMember `` | `` /app.EnemyManager/fields/_Setting `` |
| `` _IsRequestChangeMultiDifficulty `` → `` System.Boolean `` | `` Private `` | `` /app.EnemyManager/fields/_IsRequestChangeMultiDifficulty `` |

## `` app.EnemyManager.<>c__DisplayClass270_0 ``

类型 `` /app.EnemyManager.<>c__DisplayClass270_0 ``　父类 `` System.ValueType ``　标志 `` Public \| NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` context `` → `` app.cEnemyContextHolder `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EnemyManager.<>c__DisplayClass270_0/fields/context `` |
| `` contextArg `` → `` app.cContextCreateArg_Enemy `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EnemyManager.<>c__DisplayClass270_0/fields/contextArg `` |

## `` app.EnemyUtil ``

类型 `` /app.EnemyUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` lotteryDifficultyRateRandom(System.Int32, app.cRandomHolder) `` → `` System.Int32 `` | 静态 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/lotteryDifficultyRateRandom869120 `` |
| `` getDifficultyRateRandom(app.cEnemyContextHolder, app.EnemyDef.DIFFICULTY_RANDOM_TYPE) `` → `` System.Single `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getDifficultyRateRandom869119 `` |
| `` getMaxHealth_Difficulty(app.cEnemyContextHolder, System.Boolean) `` → `` System.Single `` | 静态 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getMaxHealth_Difficulty869131 `` |
| `` getDifficultyRateMulti2(app.cEnemyContextHolder, System.Boolean) `` → `` app.user_data.EmParamDifficulty2.cMultiRate `` | 静态 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getDifficultyRateMulti2869116 `` |
| `` getDifficultyRateUnique(app.cEnemyContextHolder) `` → `` app.user_data.EmParamDifficulty2.cUniqueRate `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getDifficultyRateUnique869121 `` |
| `` getQuestPlayerCount() `` → `` System.Int32 `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getQuestPlayerCount869117 `` |
| `` getJoinCompletePlayerCount() `` → `` System.Int32 `` | 静态 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getJoinCompletePlayerCount869118 `` |
| `` getRewardRankFromDifficulty(app.cEnemyContextHolder) `` → `` app.QuestDef.EM_REWARD_RANK `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getRewardRankFromDifficulty869126 `` |
| `` getRewardRankFromDifficulty(System.Guid) `` → `` app.QuestDef.EM_REWARD_RANK `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getRewardRankFromDifficulty869127 `` |
| `` getRewardGradeFromDifficulty(app.cEnemyContextHolder) `` → `` System.Int32 `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getRewardGradeFromDifficulty869128 `` |
| `` getRewardGradeFromDifficulty(System.Guid) `` → `` System.Int32 `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyUtil/methods/getRewardGradeFromDifficulty869129 `` |

## `` app.cEnemyContext ``

类型 `` /app.cEnemyContext ``　父类 `` app.cGameContext ``　标志 `` Public \| BeforeFieldInit \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` applyDifficulty_Health(app.cEnemyContextHolder) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEnemyContext/methods/applyDifficulty_Health721329 `` |
| `` applyDifficulty_All(app.cEnemyContextHolder) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEnemyContext/methods/applyDifficulty_All721328 `` |
| `` get_EmID() `` → `` app.EnemyDef.ID `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_EmID721252 `` |
| `` get_DifficultyRankId() `` → `` System.Guid `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_DifficultyRankId721298 `` |
| `` get_DifficultyRate() `` → `` app.user_data.EmParamDifficulty2.cDifficultyRate `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_DifficultyRate721297 `` |
| `` get_LegendaryID() `` → `` app.EnemyDef.LEGENDARY_ID `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_LegendaryID721262 `` |
| `` get_IsHardLegendary() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_IsHardLegendary721263 `` |
| `` get_UniqueIndex() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_UniqueIndex721254 `` |
| `` get_IsBoss() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_IsBoss721268 `` |
| `` get_IsZako() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContext/methods/get_IsZako721269 `` |
| `` contextStart() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.cEnemyContext/methods/contextStart721331 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DifficultyRandomArray `` → `` System.Int32[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/DifficultyRandomArray `` |
| `` PlayerCountWhenApplyDifficulty `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/PlayerCountWhenApplyDifficulty `` |
| `` _DifficultyRankId `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.cEnemyContext/fields/_DifficultyRankId `` |
| `` _DifficultyRate `` → `` app.user_data.EmParamDifficulty2.cDifficultyRate `` | `` Private `` | `` /app.cEnemyContext/fields/_DifficultyRate `` |
| `` IsMainTarget `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/IsMainTarget `` |
| `` ExSpawnUniqueIndex `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/ExSpawnUniqueIndex `` |
| `` ModelRandomSize `` → `` System.UInt16 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/ModelRandomSize `` |
| `` ModelRandomWidth `` → `` System.UInt16 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/ModelRandomWidth `` |
| `` FixedRouteRandomOffsetH `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/FixedRouteRandomOffsetH `` |
| `` FixedRouteRandomOffsetW `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/FixedRouteRandomOffsetW `` |

## `` app.cContextCreateArg_Enemy ``

类型 `` /app.cContextCreateArg_Enemy ``　父类 `` app.cContextCreateArg ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_DifficultyAdjustRange() `` → `` System.Int32 `` | 实例 · 同址 47 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_DifficultyAdjustRange602862 `` |
| `` get_DifficultyRandomArrayForReceiveNet() `` → `` System.Int32[] `` | 实例 · 同址 648 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_DifficultyRandomArrayForReceiveNet602860 `` |
| `` get_DifficultyRankId() `` → `` System.Guid `` | 实例 · 同址 4 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_DifficultyRankId602858 `` |
| `` get_EmID() `` → `` app.EnemyDef.ID `` | 实例 · 同址 19 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_EmID602822 `` |
| `` get_IsHardLegendary() `` → `` System.Boolean `` | 实例 · 同址 7 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_IsHardLegendary602830 `` |
| `` get_LegendaryID() `` → `` app.EnemyDef.LEGENDARY_ID `` | 实例 · 同址 36 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_LegendaryID602828 `` |
| `` get_ModelRandomSizeDifficultyRankId() `` → `` System.Guid `` | 实例 · 同址 6 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_ModelRandomSizeDifficultyRankId602868 `` |
| `` get_ExSpawnUniqueIndex() `` → `` System.Int32 `` | 实例 · 同址 19 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cContextCreateArg_Enemy/methods/get_ExSpawnUniqueIndex602876 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <DifficultyAdjustRange>k__BackingField `` → `` System.Int32 `` | `` Private `` | `` /app.cContextCreateArg_Enemy/fields/<DifficultyAdjustRange>k__BackingField `` |
| `` <DifficultyRankId>k__BackingField `` → `` System.Guid `` | `` Private `` | `` /app.cContextCreateArg_Enemy/fields/<DifficultyRankId>k__BackingField `` |
| `` <DifficultyRandomArrayForReceiveNet>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.cContextCreateArg_Enemy/fields/<DifficultyRandomArrayForReceiveNet>k__BackingField `` |

## `` app.cEnemyContextHolder ``

类型 `` /app.cEnemyContextHolder ``　父类 `` app.cGameContextHolder ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Chara() `` → `` app.cCharacterContext `` | 实例 · 同址 4 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /app.cEnemyContextHolder/methods/get_Chara721422 `` |
| `` get_Em() `` → `` app.cEnemyContext `` | 实例 · 同址 648 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyContextHolder/methods/get_Em721424 `` |
| `` get_IsMaster() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Virtual \| HideBySig \| SpecialName `` | `` /app.cEnemyContextHolder/methods/get_IsMaster721426 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Chara `` → `` app.cCharacterContext `` | `` Private \| ExposeMember `` | `` /app.cEnemyContextHolder/fields/_Chara `` |
| `` _Em `` → `` app.cEnemyContext `` | `` Private \| ExposeMember `` | `` /app.cEnemyContextHolder/fields/_Em `` |

## `` app.cCharacterContext ``

类型 `` /app.cCharacterContext ``　父类 `` app.cGameContext ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_HealthManager() `` → `` app.cHealthManager `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cCharacterContext/methods/get_HealthManager42883 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <HealthManager>k__BackingField `` → `` app.cHealthManager `` | `` Private `` | `` /app.cCharacterContext/fields/<HealthManager>k__BackingField `` |

## `` app.cHealthManager ``

类型 `` /app.cHealthManager ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_MaxHealth() `` → `` System.Single `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHealthManager/methods/get_MaxHealth41693 `` |
| `` get_Health() `` → `` System.Single `` | 实例 · 同址 6 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHealthManager/methods/get_Health41691 `` |
| `` setup(System.Single) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHealthManager/methods/setup41697 `` |

## `` app.cEnemyBrowser ``

类型 `` /app.cEnemyBrowser ``　父类 `` ace.cNonCycleTypeObject ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_MaxHealth() `` → `` System.Single `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyBrowser/methods/get_MaxHealth580239 `` |
| `` get_IsContextValid_DoneSetupEnd() `` → `` System.Boolean `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyBrowser/methods/get_IsContextValid_DoneSetupEnd580274 `` |
| `` get_UniqueIndex() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyBrowser/methods/get_UniqueIndex580162 `` |
| `` get_DifficultyRankId() `` → `` System.Guid `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEnemyBrowser/methods/get_DifficultyRankId580244 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Context `` → `` app.cEnemyContextHolder `` | `` Private `` | `` /app.cEnemyBrowser/fields/_Context `` |

## `` app.EnemyDef ``

类型 `` /app.EnemyDef ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DifficultyRandomOffset `` → `` System.Int32 `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef/fields/DifficultyRandomOffset `` |

## `` app.cEmParamGuidBase ``

类型 `` /app.cEmParamGuidBase ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| BeforeFieldInit \| LocalHeap ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Value `` → `` System.Guid `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEmParamGuidBase/fields/Value `` |

## `` app.cEmParamGuid_Difficulty2_DifficultyRate ``

类型 `` /app.cEmParamGuid_Difficulty2_DifficultyRate ``　父类 `` app.cEmParamGuidBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

## `` app.EnemyDef.DIFFICULTY_RANDOM_TYPE ``

类型 `` /app.EnemyDef.DIFFICULTY_RANDOM_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` HEALTH `` → `` app.EnemyDef.DIFFICULTY_RANDOM_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_TYPE/fields/HEALTH `` |
| `` ATTACK `` → `` app.EnemyDef.DIFFICULTY_RANDOM_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_TYPE/fields/ATTACK `` |
| `` MAX `` → `` app.EnemyDef.DIFFICULTY_RANDOM_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_TYPE/fields/MAX `` |

## `` app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE ``

类型 `` /app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` RANGE_0 `` → `` app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE/fields/RANGE_0 `` |
| `` RANGE_1 `` → `` app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE/fields/RANGE_1 `` |
| `` RANGE_2 `` → `` app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE/fields/RANGE_2 `` |
| `` RANGE_3 `` → `` app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE/fields/RANGE_3 `` |

## `` app.EnemyDef.SYNC_TYPE ``

类型 `` /app.EnemyDef.SYNC_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` AUTO `` → `` app.EnemyDef.SYNC_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.SYNC_TYPE/fields/AUTO `` |
| `` ONLY_LOCAL `` → `` app.EnemyDef.SYNC_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.SYNC_TYPE/fields/ONLY_LOCAL `` |
| `` ONLY_MASTER `` → `` app.EnemyDef.SYNC_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.SYNC_TYPE/fields/ONLY_MASTER `` |
| `` ONLY_MASTER_FOR_KEEP_QUEST `` → `` app.EnemyDef.SYNC_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.SYNC_TYPE/fields/ONLY_MASTER_FOR_KEEP_QUEST `` |
| `` ONLY_MASTER_FORCE_REMOVE `` → `` app.EnemyDef.SYNC_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.SYNC_TYPE/fields/ONLY_MASTER_FORCE_REMOVE `` |

## `` app.EnemyDef.LEGENDARY_ID ``

类型 `` /app.EnemyDef.LEGENDARY_ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.EnemyDef.LEGENDARY_ID `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.LEGENDARY_ID/fields/NONE `` |
| `` NORMAL `` → `` app.EnemyDef.LEGENDARY_ID `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.LEGENDARY_ID/fields/NORMAL `` |
| `` KING `` → `` app.EnemyDef.LEGENDARY_ID `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.LEGENDARY_ID/fields/KING `` |
| `` MAX `` → `` app.EnemyDef.LEGENDARY_ID `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.LEGENDARY_ID/fields/MAX `` |

## `` app.user_data.EnemyManagerSetting ``

类型 `` /app.user_data.EnemyManagerSetting ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Difficulty2() `` → `` app.user_data.EmParamDifficulty2 `` | 实例 · 同址 413 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.EnemyManagerSetting/methods/get_Difficulty2607142 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Difficulty2 `` → `` app.user_data.EmParamDifficulty2 `` | `` Private \| ExposeMember `` | `` /app.user_data.EnemyManagerSetting/fields/_Difficulty2 `` |

## `` app.user_data.EmParamDifficulty2 ``

类型 `` /app.user_data.EmParamDifficulty2 ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getDifficultyRate(System.Guid) `` → `` app.user_data.EmParamDifficulty2.cDifficultyRate `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamDifficulty2/methods/getDifficultyRate279301 `` |
| `` getMultiRate(System.Guid, System.Int32) `` → `` app.user_data.EmParamDifficulty2.cMultiRate `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamDifficulty2/methods/getMultiRate279302 `` |
| `` getUniqueRate(app.EnemyDef.ID_Fixed, System.Guid) `` → `` app.user_data.EmParamDifficulty2.cUniqueRate `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamDifficulty2/methods/getUniqueRate279303 `` |
| `` get_RandomRateTblList() `` → `` System.ReadOnlySpan`1<app.user_data.EmParamDifficulty2.cRandomRateTable> `` | 实例 · 无有效入口 · 未导出 params，需核对零参；缺少有效函数地址 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.EmParamDifficulty2/methods/get_RandomRateTblList279298 `` |
| `` get_RandomProbabilityTblList() `` → `` System.ReadOnlySpan`1<app.user_data.EmParamDifficulty2.cRandomProbabilityTable> `` | 实例 · 无有效入口 · 未导出 params，需核对零参；缺少有效函数地址 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.EmParamDifficulty2/methods/get_RandomProbabilityTblList279299 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` RandomRateStepNum `` → `` System.Int32 `` | `` FamANDAssem \| Family \| Static \| InitOnly `` | `` /app.user_data.EmParamDifficulty2/fields/RandomRateStepNum `` |
| `` _DifficultyRateArray `` → `` ace.cInstanceGuidArray`1<app.user_data.EmParamDifficulty2.cDifficultyRate> `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_DifficultyRateArray `` |
| `` _RandomProbabilityTblArray `` → `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable[] `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_RandomProbabilityTblArray `` |
| `` _RandomRateTblArray `` → `` app.user_data.EmParamDifficulty2.cRandomRateTable[] `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_RandomRateTblArray `` |
| `` _MultiRateTblArray `` → `` ace.cInstanceGuidArray`1<app.user_data.EmParamDifficulty2.cMultiRateTable> `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_MultiRateTblArray `` |
| `` _UniqueRateTblArray `` → `` app.user_data.EmParamDifficulty2.cUniqueRateTable[] `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_UniqueRateTblArray `` |

## `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable ``

类型 `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getProb(System.Int32) `` → `` System.Int32 `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/methods/getProb278789 `` |
| `` lottery(System.Int32) `` → `` System.Int32 `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/methods/lottery278790 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _ProbM3 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbM3 `` |
| `` _ProbM2 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbM2 `` |
| `` _ProbM1 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbM1 `` |
| `` _Prob0 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_Prob0 `` |
| `` _ProbP1 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbP1 `` |
| `` _ProbP2 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbP2 `` |
| `` _ProbP3 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbP3 `` |

## `` app.user_data.EmParamDifficulty2.cRandomRateTable ``

类型 `` /app.user_data.EmParamDifficulty2.cRandomRateTable ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValue(System.Int32) `` → `` System.Single `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/methods/getValue278758 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _ValueM3 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueM3 `` |
| `` _ValueM2 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueM2 `` |
| `` _ValueM1 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueM1 `` |
| `` _Value0 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_Value0 `` |
| `` _ValueP1 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueP1 `` |
| `` _ValueP2 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueP2 `` |
| `` _ValueP3 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueP3 `` |

## `` app.user_data.EmParamDifficulty2.cDifficultyRate ``

类型 `` /app.user_data.EmParamDifficulty2.cDifficultyRate ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _InstanceGuid `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_InstanceGuid `` |
| `` _IsTutorial `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_IsTutorial `` |
| `` _Health `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_Health `` |
| `` _Attack `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_Attack `` |
| `` _PartsVital `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_PartsVital `` |
| `` _RewardGrade `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_RewardGrade `` |
| `` _RewardRank `` → `` app.QuestDef.EM_REWARD_RANK_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_RewardRank `` |
| `` _MultiTableId `` → `` app.cEmParamGuid_Difficulty2_MultiRateTbl `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cDifficultyRate/fields/_MultiTableId `` |

## `` app.user_data.EmParamDifficulty2.cMultiRate ``

类型 `` /app.user_data.EmParamDifficulty2.cMultiRate ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Count `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cMultiRate/fields/_Count `` |
| `` _Health `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cMultiRate/fields/_Health `` |
| `` _Attack `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cMultiRate/fields/_Attack `` |
| `` _PartsVital `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cMultiRate/fields/_PartsVital `` |

## `` app.user_data.EmParamDifficulty2.cUniqueRate ``

类型 `` /app.user_data.EmParamDifficulty2.cUniqueRate ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Health `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cUniqueRate/fields/_Health `` |
| `` _Attack `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cUniqueRate/fields/_Attack `` |
| `` _PartsVital `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cUniqueRate/fields/_PartsVital `` |
| `` _DifficultyId `` → `` app.cEmParamGuid_Difficulty2_DifficultyRate `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cUniqueRate/fields/_DifficultyId `` |

## `` app.user_data.EmParamLegendary ``

类型 `` /app.user_data.EmParamLegendary ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getHealthRate(app.cEnemyContextHolder) `` → `` System.Single `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.EmParamLegendary/methods/getHealthRate570207 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` HealthRate `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamLegendary/fields/HealthRate `` |
| `` HealthRate_Hard `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamLegendary/fields/HealthRate_Hard `` |
| `` HealthRate_King `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamLegendary/fields/HealthRate_King `` |
| `` HealthRate_King_Hard `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamLegendary/fields/HealthRate_King_Hard `` |

## `` app.user_data.EmParamCommon.cQuest ``

类型 `` /app.user_data.EmParamCommon.cQuest ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` QuestStartHealthRate `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamCommon.cQuest/fields/QuestStartHealthRate `` |
| `` DisableQuestStartHealthRate `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamCommon.cQuest/fields/DisableQuestStartHealthRate `` |
| `` QuestStartHealthResetTimer `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EmParamCommon.cQuest/fields/QuestStartHealthResetTimer `` |

## `` app.user_data.EnemyLayoutDataBossZako.cMainTarget ``

类型 `` /app.user_data.EnemyLayoutDataBossZako.cMainTarget ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _DifficultyRankId `` → `` app.cEmParamGuid_Difficulty2_DifficultyRate `` | `` Private \| ExposeMember `` | `` /app.user_data.EnemyLayoutDataBossZako.cMainTarget/fields/_DifficultyRankId `` |
| `` _DifficultyAdjustRange `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EnemyLayoutDataBossZako.cMainTarget/fields/_DifficultyAdjustRange `` |

## `` app.point_graph_data.ContextLayoutEnemyBase ``

类型 `` /app.point_graph_data.ContextLayoutEnemyBase ``　父类 `` app.point_graph_data.ContextLayoutBase ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_IsUseDifficultyId() `` → `` System.Boolean `` | 实例 · 同址 19755 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /app.point_graph_data.ContextLayoutEnemyBase/methods/get_IsUseDifficultyId602629 `` |
| `` get_IsUseDifficultyRank() `` → `` System.Boolean `` | 实例 · 同址 19755 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /app.point_graph_data.ContextLayoutEnemyBase/methods/get_IsUseDifficultyRank602628 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _DifficultyRankId `` → `` app.cEmParamGuid_Difficulty2_DifficultyRate `` | `` Private \| ExposeMember `` | `` /app.point_graph_data.ContextLayoutEnemyBase/fields/_DifficultyRankId `` |
| `` _DifficultyAdjustRange `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.point_graph_data.ContextLayoutEnemyBase/fields/_DifficultyAdjustRange `` |

## `` app.user_data.ExFieldParam_LayoutData.cDifficultyWeight ``

类型 `` /app.user_data.ExFieldParam_LayoutData.cDifficultyWeight ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getDifficultyRankID(app.EnemyDef.LEGENDARY_ID) `` → `` System.Guid `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.ExFieldParam_LayoutData.cDifficultyWeight/methods/getDifficultyRankID472780 `` |
| `` getDifficultyRankID(System.Boolean) `` → `` System.Guid `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.ExFieldParam_LayoutData.cDifficultyWeight/methods/getDifficultyRankID472781 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _DifficultyRank `` → `` app.cEmParamGuid_Difficulty2_DifficultyRate `` | `` Private \| ExposeMember `` | `` /app.user_data.ExFieldParam_LayoutData.cDifficultyWeight/fields/_DifficultyRank `` |
| `` _LegendaryDifficultyRank `` → `` app.cEmParamGuid_Difficulty2_DifficultyRate `` | `` Private \| ExposeMember `` | `` /app.user_data.ExFieldParam_LayoutData.cDifficultyWeight/fields/_LegendaryDifficultyRank `` |
| `` _RandomWeight `` → `` System.Byte `` | `` Private \| ExposeMember `` | `` /app.user_data.ExFieldParam_LayoutData.cDifficultyWeight/fields/_RandomWeight `` |

## `` app.net_packet.cEmCreate ``

类型 `` /app.net_packet.cEmCreate ``　父类 `` app.net_packet.cEmBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DifficultyRandom `` → `` System.Byte[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.net_packet.cEmCreate/fields/DifficultyRandom `` |
| `` DifficultyRank `` → `` System.Byte `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.net_packet.cEmCreate/fields/DifficultyRank `` |

## `` ace.GAElement`1<app.EnemyManager> ``

类型 `` /ace.GAElement`1<app.EnemyManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.EnemyManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.EnemyManager>/methods/get_Instance602168 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.EnemyManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.EnemyManager>/fields/_Instance `` |

## `` ace.GAElement`1<app.NetworkManager> ``

类型 `` /ace.GAElement`1<app.NetworkManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.NetworkManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.NetworkManager>/methods/get_Instance761938 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.NetworkManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.NetworkManager>/fields/_Instance `` |

## `` ace.GAElement`1<app.MissionManager> ``

类型 `` /ace.GAElement`1<app.MissionManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.MissionManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.MissionManager>/methods/get_Instance242799 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.MissionManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.MissionManager>/fields/_Instance `` |

## `` app.NetworkManager ``

类型 `` /app.NetworkManager ``　父类 `` ace.GAElement`1<app.NetworkManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_SessionService() `` → `` app.Net_SessionService `` | 实例 · 同址 236 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.NetworkManager/methods/get_SessionService766788 `` |
| `` isSelfId(System.Guid) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.NetworkManager/methods/isSelfId766766 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _SessionService `` → `` app.Net_SessionService `` | `` Private \| ExposeMember `` | `` /app.NetworkManager/fields/_SessionService `` |

## `` app.Net_SessionService ``

类型 `` /app.Net_SessionService ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_QuestSession() `` → `` app.net_quest_session.cQuestSession `` | 实例 · 同址 3086 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.Net_SessionService/methods/get_QuestSession645718 `` |
| `` isQuestSessionHost(System.Boolean) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isQuestSessionHost645807 `` |
| `` isSessionHost(app.net_session_manager.SESSION_TYPE, System.Boolean) `` → `` System.Boolean `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isSessionHost645809 `` |
| `` isMultiplay(app.net_session_manager.SESSION_TYPE) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isMultiplay645799 `` |
| `` isOnline(app.net_session_manager.SESSION_TYPE) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isOnline645798 `` |
| `` isSoloOnline() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isSoloOnline645801 `` |
| `` getEnableMemberNum(app.net_session_manager.SESSION_TYPE) `` → `` System.UInt32 `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/getEnableMemberNum645811 `` |
| `` getHostIndex(app.net_session_manager.SESSION_TYPE, System.Boolean) `` → `` System.Int32 `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/getHostIndex645808 `` |
| `` getSelfIndex(app.net_session_manager.SESSION_TYPE, System.Boolean) `` → `` System.Int32 `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/getSelfIndex645805 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _QuestSession `` → `` app.net_quest_session.cQuestSession `` | `` Private \| ExposeMember `` | `` /app.Net_SessionService/fields/_QuestSession `` |

## `` app.net_quest_session.cQuestSession ``

类型 `` /app.net_quest_session.cQuestSession ``　父类 `` app.net_session_manager.SessionManager ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isLeaving() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.net_quest_session.cQuestSession/methods/isLeaving642167 `` |

## `` app.net_session_manager.SessionManager ``

类型 `` /app.net_session_manager.SessionManager ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_SessionType() `` → `` app.net_session_manager.SESSION_TYPE `` | 实例 · 同址 7 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.net_session_manager.SessionManager/methods/get_SessionType640903 `` |
| `` get_GetSession() `` → `` via.network.SessionBase `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.net_session_manager.SessionManager/methods/get_GetSession640891 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _SessionType `` → `` app.net_session_manager.SESSION_TYPE `` | `` Private `` | `` /app.net_session_manager.SessionManager/fields/_SessionType `` |
| `` _Session `` → `` via.network.SessionBase `` | `` Private `` | `` /app.net_session_manager.SessionManager/fields/_Session `` |

## `` via.network.SessionBase ``

类型 `` /via.network.SessionBase ``　父类 `` via.network.ServiceBase ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeType \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_HostMemberIndex() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.network.SessionBase/methods/get_HostMemberIndex241075 `` |
| `` get_SelfMemberIndex() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.network.SessionBase/methods/get_SelfMemberIndex241074 `` |

## `` app.net_session_manager.SESSION_TYPE ``

类型 `` /app.net_session_manager.SESSION_TYPE ``　父类 `` System.Enum ``　标志 `` Public \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.net_session_manager.SESSION_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/NONE `` |
| `` LOBBY `` → `` app.net_session_manager.SESSION_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/LOBBY `` |
| `` QUEST `` → `` app.net_session_manager.SESSION_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/QUEST `` |
| `` LINK `` → `` app.net_session_manager.SESSION_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/LINK `` |
| `` MEMORIES `` → `` app.net_session_manager.SESSION_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/MEMORIES `` |
| `` LOCAL `` → `` app.net_session_manager.SESSION_TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/LOCAL `` |
| `` MAX `` → `` app.net_session_manager.SESSION_TYPE `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_session_manager.SESSION_TYPE/fields/MAX `` |

## `` app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING ``

类型 `` /app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PLAYER_WITH_NPC `` → `` app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING/fields/PLAYER_WITH_NPC `` |
| `` PLAYER_ONLY `` → `` app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING/fields/PLAYER_ONLY `` |
| `` NPC_ONLY `` → `` app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING/fields/NPC_ONLY `` |

## `` app.MissionManager ``

类型 `` /app.MissionManager ``　父类 `` ace.GAElement`1<app.MissionManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_QuestDirector() `` → `` app.cQuestDirector `` | 实例 · 同址 39 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.MissionManager/methods/get_QuestDirector639525 `` |
| `` get_IsPlayingQuest() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.MissionManager/methods/get_IsPlayingQuest639536 `` |
| `` get_IsActiveQuest() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.MissionManager/methods/get_IsActiveQuest639526 `` |
| `` getActiveQuestHostId() `` → `` System.Guid `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.MissionManager/methods/getActiveQuestHostId639569 `` |
| `` getActiveQuestLv() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.MissionManager/methods/getActiveQuestLv639570 `` |
| `` getActiveQuestMissionType() `` → `` app.MissionTypeList.TYPE `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.MissionManager/methods/getActiveQuestMissionType639566 `` |
| `` get_ActiveQuestData() `` → `` app.cActiveQuestData `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.MissionManager/methods/get_ActiveQuestData639545 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _QuestDirector `` → `` app.cQuestDirector `` | `` Private \| ExposeMember `` | `` /app.MissionManager/fields/_QuestDirector `` |

## `` app.cQuestDirector ``

类型 `` /app.cQuestDirector ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getActiveQuestTargetEmDifficultyRankIds() `` → `` System.Guid[] `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cQuestDirector/methods/getActiveQuestTargetEmDifficultyRankIds581590 `` |
| `` getQuestTargetEmBrowsers() `` → `` System.ReadOnlySpan`1<app.cEnemyBrowser> `` | 实例 · 无有效入口 · 未导出 params，需核对零参；缺少有效函数地址 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cQuestDirector/methods/getQuestTargetEmBrowsers581588 `` |
| `` isQuestTarget(app.TARGET_ACCESS_KEY) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cQuestDirector/methods/isQuestTarget581589 `` |
| `` get_MultiPlaySetting() `` → `` app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING `` | 实例 · 同址 36 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cQuestDirector/methods/get_MultiPlaySetting581618 `` |
| `` notifyHostChangeQuestSession(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cQuestDirector/methods/notifyHostChangeQuestSession581582 `` |
| `` notifyLeaveQuestSession() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cQuestDirector/methods/notifyLeaveQuestSession581581 `` |

## `` app.cActiveQuestData ``

类型 `` /app.cActiveQuestData ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_MissionId() `` → `` app.MissionIDList.ID `` | 实例 · 同址 254 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cActiveQuestData/methods/get_MissionId648978 `` |
| `` get_QuestData() `` → `` app.user_data.QuestData `` | 实例 · 同址 2144 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cActiveQuestData/methods/get_QuestData648980 `` |

## `` app.user_data.QuestData ``

类型 `` /app.user_data.QuestData ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_QuestLv() `` → `` System.Byte `` | 实例 · 同址 9 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.QuestData/methods/get_QuestLv648932 `` |
| `` get_QuestType() `` → `` app.QuestDef.QUEST_TYPE_Fixed `` | 实例 · 同址 50 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.QuestData/methods/get_QuestType648929 `` |
| `` getQuestType(app.QuestDef.QUEST_TYPE) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.QuestData/methods/getQuestType648930 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _QuestLv `` → `` System.Byte `` | `` Private \| ExposeMember `` | `` /app.user_data.QuestData/fields/_QuestLv `` |
| `` _QuestType `` → `` app.QuestDef.QUEST_TYPE_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.QuestData/fields/_QuestType `` |

## `` app.MissionTypeList.TYPE ``

类型 `` /app.MissionTypeList.TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` INVALID `` → `` app.MissionTypeList.TYPE `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/INVALID `` |
| `` MAINSTORY `` → `` app.MissionTypeList.TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/MAINSTORY `` |
| `` SIDESTORY `` → `` app.MissionTypeList.TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/SIDESTORY `` |
| `` FREEQUEST `` → `` app.MissionTypeList.TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/FREEQUEST `` |
| `` TUTORIAL `` → `` app.MissionTypeList.TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/TUTORIAL `` |
| `` KEEPQUEST `` → `` app.MissionTypeList.TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/KEEPQUEST `` |
| `` INSTANTQUEST `` → `` app.MissionTypeList.TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/INSTANTQUEST `` |
| `` STREAM_EVENTQUEST `` → `` app.MissionTypeList.TYPE `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/STREAM_EVENTQUEST `` |
| `` STREAM_CHALLENGEQUEST `` → `` app.MissionTypeList.TYPE `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/STREAM_CHALLENGEQUEST `` |
| `` TOURNAMENTQUEST `` → `` app.MissionTypeList.TYPE `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/TOURNAMENTQUEST `` |
| `` TA_FREEQUEST `` → `` app.MissionTypeList.TYPE `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/TA_FREEQUEST `` |
| `` TRIALQUEST `` → `` app.MissionTypeList.TYPE `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/TRIALQUEST `` |
| `` MAX `` → `` app.MissionTypeList.TYPE `` = `` 11 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MissionTypeList.TYPE/fields/MAX `` |

## `` app.QuestDef.QUEST_TYPE_Fixed ``

类型 `` /app.QuestDef.QUEST_TYPE_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` HUNTING `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/HUNTING `` |
| `` KILL `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/KILL `` |
| `` CAPTURE `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/CAPTURE `` |
| `` COLLECTS `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/COLLECTS `` |
| `` TRANSPORT `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/TRANSPORT `` |
| `` ARENA `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/ARENA `` |
| `` BOSSRUSH `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/BOSSRUSH `` |
| `` SPECIAL `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/SPECIAL `` |
| `` MAX `` → `` app.QuestDef.QUEST_TYPE_Fixed `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE_Fixed/fields/MAX `` |

## `` app.QuestDef.QUEST_TYPE ``

类型 `` /app.QuestDef.QUEST_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` HUNTING `` → `` app.QuestDef.QUEST_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/HUNTING `` |
| `` KILL `` → `` app.QuestDef.QUEST_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/KILL `` |
| `` CAPTURE `` → `` app.QuestDef.QUEST_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/CAPTURE `` |
| `` COLLECTS `` → `` app.QuestDef.QUEST_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/COLLECTS `` |
| `` TRANSPORT `` → `` app.QuestDef.QUEST_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/TRANSPORT `` |
| `` ARENA `` → `` app.QuestDef.QUEST_TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/ARENA `` |
| `` BOSSRUSH `` → `` app.QuestDef.QUEST_TYPE `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/BOSSRUSH `` |
| `` SPECIAL `` → `` app.QuestDef.QUEST_TYPE `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/SPECIAL `` |
| `` MAX `` → `` app.QuestDef.QUEST_TYPE `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.QuestDef.QUEST_TYPE/fields/MAX `` |
