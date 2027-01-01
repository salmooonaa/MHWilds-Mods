# 发布脚本的签名与本机枚举核对

四个脚本共请求 42 个独立挂接入口，含首次启用训练场日志时的 8 个。对照 118 项方法、219 项非枚举常量的字段绑定，按包计数。脚本取值或遍历的枚举共 28 组，去重后 3616 项，其中 77 项需按声明的有符号宽度还原。

通过 [Lua 离线装载](../../tests/bundle_session.lua)记录发布脚本实际请求的声明，覆盖初始化与首次开启抓包。对照[指定类型库](../Phase0-来源.json)和本机枚举头文件。表中同址数包含该声明自身。每个 Hook 在第三方库中均有唯一非零入口。函数是否内联、游戏是否经过该分支及 REF 是否成功注册仍需运行时证据。

本机行号指向 `refs/Enums_Internal.hpp`。表中 JSON Pointer 从 `refs/il2cpp_dump.json` 根开始。完整候选清单另见 [Phase 0](../Phase0-进度.md)。

## `` MHWilds_LowestLegalMonsterHP ``

Lua SHA-256 为 `` 7c6fb21f2218e9a14d351d265cd413b338be22ecbbdbafaafdf75b19ce7954bb ``。

### 挂接入口（2）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` app.EnemyManager `` | `` setupNetSyncRandomValue(app.cEnemyContextHolder, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.EnemyManager/methods/setupNetSyncRandomValue611235 `` |
| `` app.cEnemyContext `` | `` applyDifficulty_Health(app.cEnemyContextHolder) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEnemyContext/methods/applyDifficulty_Health721329 `` |

### 调用方法（8）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` System.Int32[] `` | `` Get(System.Int32) `` → `` System.Int32 `` | 实例 · 同址 20488 · `` FamANDAssem \| Family `` | `` /System.Int32[]/methods/Get442 `` |
| `` System.Int32[] `` | `` Set(System.Int32, System.Int32) `` → `` System.Void `` | 实例 · 同址 20488 · `` FamANDAssem \| Family `` | `` /System.Int32[]/methods/Set441 `` |
| `` ace.GAElement`1<app.NetworkManager> `` | `` get_Instance() `` → `` app.NetworkManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.NetworkManager>/methods/get_Instance761938 `` |
| `` app.Net_SessionService `` | `` isMultiplay(app.net_session_manager.SESSION_TYPE) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isMultiplay645799 `` |
| `` app.Net_SessionService `` | `` isOnline(app.net_session_manager.SESSION_TYPE) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isOnline645798 `` |
| `` app.Net_SessionService `` | `` isQuestSessionHost(System.Boolean) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isQuestSessionHost645807 `` |
| `` app.Net_SessionService `` | `` isSessionHost(app.net_session_manager.SESSION_TYPE, System.Boolean) `` → `` System.Boolean `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.Net_SessionService/methods/isSessionHost645809 `` |
| `` app.cHealthManager `` | `` get_MaxHealth() `` → `` System.Single `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHealthManager/methods/get_MaxHealth41693 `` |

### 访问字段（53）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` System.Int32 `` | `` m_value `` → `` System.Int32 `` | `` Private \| InitOnly `` | `` /System.Int32/fields/m_value `` |
| `` ace.GAElement`1<app.NetworkManager> `` | `` _Instance `` → `` app.NetworkManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.NetworkManager>/fields/_Instance `` |
| `` app.EnemyDef `` | `` DifficultyRandomOffset `` → `` System.Int32 `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef/fields/DifficultyRandomOffset `` |
| `` app.EnemyManager `` | `` _Setting `` → `` app.user_data.EnemyManagerSetting `` | `` Private \| ExposeMember `` | `` /app.EnemyManager/fields/_Setting `` |
| `` app.Net_SessionService `` | `` _LocalSession `` → `` app.net_local_session.cLocalSession `` | `` Private `` | `` /app.Net_SessionService/fields/_LocalSession `` |
| `` app.Net_SessionService `` | `` _QuestSession `` → `` app.net_quest_session.cQuestSession `` | `` Private \| ExposeMember `` | `` /app.Net_SessionService/fields/_QuestSession `` |
| `` app.NetworkManager `` | `` _IsLocalNetwork `` → `` System.Boolean `` | `` Private `` | `` /app.NetworkManager/fields/_IsLocalNetwork `` |
| `` app.NetworkManager `` | `` _IsSwitchingLocal `` → `` System.Boolean `` | `` Private `` | `` /app.NetworkManager/fields/_IsSwitchingLocal `` |
| `` app.NetworkManager `` | `` _SessionService `` → `` app.Net_SessionService `` | `` Private \| ExposeMember `` | `` /app.NetworkManager/fields/_SessionService `` |
| `` app.NetworkManager `` | `` _UserInfoManager `` → `` app.Net_UserInfoManager `` | `` Private \| ExposeMember `` | `` /app.NetworkManager/fields/_UserInfoManager `` |
| `` app.cCharacterContext `` | `` <HealthManager>k__BackingField `` → `` app.cHealthManager `` | `` Private `` | `` /app.cCharacterContext/fields/<HealthManager>k__BackingField `` |
| `` app.cContextCreateArg_Enemy `` | `` <DifficultyAdjustRange>k__BackingField `` → `` System.Int32 `` | `` Private `` | `` /app.cContextCreateArg_Enemy/fields/<DifficultyAdjustRange>k__BackingField `` |
| `` app.cContextCreateArg_Enemy `` | `` <DifficultyRandomArrayForReceiveNet>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.cContextCreateArg_Enemy/fields/<DifficultyRandomArrayForReceiveNet>k__BackingField `` |
| `` app.cEmModuleBasic `` | `` Category `` → `` app.EnemyDef.CATEGORY `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEmModuleBasic/fields/Category `` |
| `` app.cEmModuleBasic `` | `` EmID `` → `` app.EnemyDef.ID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEmModuleBasic/fields/EmID `` |
| `` app.cEmModuleBasic `` | `` UniqueIndex `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEmModuleBasic/fields/UniqueIndex `` |
| `` app.cEnemyContext `` | `` Basic `` → `` app.cEmModuleBasic `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/Basic `` |
| `` app.cEnemyContext `` | `` DifficultyRandomArray `` → `` System.Int32[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/DifficultyRandomArray `` |
| `` app.cEnemyContext `` | `` IsRequestRemoveContext `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/IsRequestRemoveContext `` |
| `` app.cEnemyContext `` | `` NetInfo `` → `` app.cEnemyNetMemberInfo `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/NetInfo `` |
| `` app.cEnemyContext `` | `` PlayerCountWhenApplyDifficulty `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyContext/fields/PlayerCountWhenApplyDifficulty `` |
| `` app.cEnemyContextHolder `` | `` _Chara `` → `` app.cCharacterContext `` | `` Private \| ExposeMember `` | `` /app.cEnemyContextHolder/fields/_Chara `` |
| `` app.cEnemyContextHolder `` | `` _Em `` → `` app.cEnemyContext `` | `` Private \| ExposeMember `` | `` /app.cEnemyContextHolder/fields/_Em `` |
| `` app.cEnemyNetMemberInfo `` | `` _HostMemberIndex `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.cEnemyNetMemberInfo/fields/_HostMemberIndex `` |
| `` app.cEnemyNetMemberInfo `` | `` _SelfMemberIndex `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.cEnemyNetMemberInfo/fields/_SelfMemberIndex `` |
| `` app.cGameContextHolder `` | `` <IsDestroyed>k__BackingField `` → `` System.Boolean `` | `` Private `` | `` /app.cGameContextHolder/fields/<IsDestroyed>k__BackingField `` |
| `` app.cHealthManager `` | `` _MaxHealth `` → `` via.rds.DahliaFloatBox `` | `` Private `` | `` /app.cHealthManager/fields/_MaxHealth `` |
| `` app.net_local_session.cLocalSession `` | `` IsQuestHost `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.net_local_session.cLocalSession/fields/IsQuestHost `` |
| `` app.net_local_session.cLocalSession `` | `` IsQuestJoinWait `` → `` System.Boolean `` | `` Private `` | `` /app.net_local_session.cLocalSession/fields/IsQuestJoinWait `` |
| `` app.net_quest_session.cQuestSession `` | `` _CallEndQuest `` → `` System.Boolean `` | `` Private `` | `` /app.net_quest_session.cQuestSession/fields/_CallEndQuest `` |
| `` app.net_quest_session.cQuestSession `` | `` _LeaveState `` → `` app.net_quest_session.cQuestSession.LEAVE_STATE `` | `` Private `` | `` /app.net_quest_session.cQuestSession/fields/_LeaveState `` |
| `` app.net_session_manager.SessionManager `` | `` SessionParam `` → `` app.net_session_manager.SessionManager.cSessionParam `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.net_session_manager.SessionManager/fields/SessionParam `` |
| `` app.net_session_manager.SessionManager `` | `` _SessionType `` → `` app.net_session_manager.SESSION_TYPE `` | `` Private `` | `` /app.net_session_manager.SessionManager/fields/_SessionType `` |
| `` app.net_session_manager.SessionManager.cSessionParam `` | `` _HostMemberIndex `` → `` System.Int32 `` | `` Private `` | `` /app.net_session_manager.SessionManager.cSessionParam/fields/_HostMemberIndex `` |
| `` app.net_session_manager.SessionManager.cSessionParam `` | `` _SelfMemberIndex `` → `` System.Int32 `` | `` Private `` | `` /app.net_session_manager.SessionManager.cSessionParam/fields/_SelfMemberIndex `` |
| `` app.net_session_manager.SessionManager.cSessionParam `` | `` _SessionState `` → `` app.net_session_manager.SessionManager.SESSION_STATE `` | `` Private `` | `` /app.net_session_manager.SessionManager.cSessionParam/fields/_SessionState `` |
| `` app.user_data.EmParamDifficulty2 `` | `` _RandomProbabilityTblArray `` → `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable[] `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_RandomProbabilityTblArray `` |
| `` app.user_data.EmParamDifficulty2 `` | `` _RandomRateTblArray `` → `` app.user_data.EmParamDifficulty2.cRandomRateTable[] `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2/fields/_RandomRateTblArray `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _Prob0 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_Prob0 `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _ProbM1 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbM1 `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _ProbM2 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbM2 `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _ProbM3 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbM3 `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _ProbP1 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbP1 `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _ProbP2 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbP2 `` |
| `` app.user_data.EmParamDifficulty2.cRandomProbabilityTable `` | `` _ProbP3 `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomProbabilityTable/fields/_ProbP3 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _Value0 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_Value0 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _ValueM1 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueM1 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _ValueM2 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueM2 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _ValueM3 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueM3 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _ValueP1 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueP1 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _ValueP2 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueP2 `` |
| `` app.user_data.EmParamDifficulty2.cRandomRateTable `` | `` _ValueP3 `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.user_data.EmParamDifficulty2.cRandomRateTable/fields/_ValueP3 `` |
| `` app.user_data.EnemyManagerSetting `` | `` _Difficulty2 `` → `` app.user_data.EmParamDifficulty2 `` | `` Private \| ExposeMember `` | `` /app.user_data.EnemyManagerSetting/fields/_Difficulty2 `` |

### 本机枚举

| 名称 | 起始行 | 核对项数 |
|---|---:|---:|
| `` app.EnemyDef.CATEGORY `` | 74988 | 5 |
| `` app.EnemyDef.DIFFICULTY_RANDOM_TYPE `` | 94790 | 3 |
| `` app.EnemyDef.SYNC_TYPE `` | 198633 | 5 |
| `` app.net_quest_session.cQuestSession.LEAVE_STATE `` | 50127 | 4 |
| `` app.net_session_manager.SESSION_TYPE `` | 58978 | 7 |
| `` app.net_session_manager.SessionManager.SESSION_STATE `` | 149650 | 12 |

## `` MHWilds_UnlockAllLayeredArmor ``

Lua SHA-256 为 `` 264c732062099202d9c6a1186a4bc6f183d5f1bfb317b59ec86ca0bf0a0a9a73 ``。

### 挂接入口（12）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` app.EquipUtil `` | `` getOwnedOuterArmorCount(System.Int32) `` → `` System.UInt32 `` | 静态 · 同址 1 · P1 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/getOwnedOuterArmorCount1183726 `` |
| `` app.EquipUtil `` | `` isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32) `` → `` System.Boolean `` | 静态 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/isHaveOuterArmor1183725 `` |
| `` app.EquipUtil `` | `` setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Void `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/setCurrentOuterArmor1183724 `` |
| `` app.GUI080200HunterOuterEquipList `` | `` decide(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/decide681759 `` |
| `` app.GUI080200HunterOuterEquipList `` | `` getFirstHitEquip() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/getFirstHitEquip681751 `` |
| `` app.GUI080200HunterOuterEquipList `` | `` iconAddSetting(app.cGUIArmorSeriesListParts.ListDispInfo, via.gui.SelectItem, via.gui.Panel, via.gui.Panel, via.gui.Panel, via.gui.Panel, via.gui.Panel) `` → `` System.Void `` | 实例 · 同址 1 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/iconAddSetting681764 `` |
| `` app.GUI080200HunterOuterEquipList `` | `` isVisibleItem(app.cGUIArmorSeriesListParts.ListDispInfo, app.ArmorDef.ARMOR_PARTS) `` → `` System.Boolean `` | 实例 · 同址 1 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/isVisibleItem681763 `` |
| `` app.GUI080200HunterOuterEquipList `` | `` setupArmorSeriesCore() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/setupArmorSeriesCore681760 `` |
| `` app.GUI080200HunterOuterEquipList `` | `` updatePreview() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/updatePreview681748 `` |
| `` app.GUI080200HunterOverview `` | `` setupDisplayCore() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOverview/methods/setupDisplayCore681623 `` |
| `` app.GUI080200HunterOverview `` | `` updateValuesCore() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOverview/methods/updateValuesCore681636 `` |
| `` app.savedata.cOuterArmorSet `` | `` checkUnowned(ace.Bitset, System.Boolean, System.Int32) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault ``，P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cOuterArmorSet/methods/checkUnowned499227 `` |

### 调用方法（6）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` ace.GAElement`1<ace.GUIManagerBase> `` | `` get_Instance() `` → `` ace.GUIManagerBase `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<ace.GUIManagerBase>/methods/get_Instance226862 `` |
| `` ace.GAElement`1<ace.SaveDataManagerBase> `` | `` get_Instance() `` → `` ace.SaveDataManagerBase `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<ace.SaveDataManagerBase>/methods/get_Instance663246 `` |
| `` ace.GAElement`1<app.VariousDataManager> `` | `` get_Instance() `` → `` app.VariousDataManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.VariousDataManager>/methods/get_Instance1014514 `` |
| `` app.cGUISystemModuleDlc `` | `` getDlcItemState(app.DLC_ITEM_TYPE, System.Int32) `` → `` app.DLC_ITEM_STATE `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleDlc/methods/getDlcItemState669741 `` |
| `` app.cGUISystemModuleDlc `` | `` isDlcItem(app.DLC_ITEM_TYPE, System.Int32) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleDlc/methods/isDlcItem669740 `` |
| `` app.savedata.cOuterArmorParam `` | `` set(app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Void `` | 实例 · 同址 90 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cOuterArmorParam/methods/set445530 `` |

### 访问字段（44）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` System.Guid `` | `` mData1 `` → `` System.UInt32 `` | `` Private \| InitOnly `` | `` /System.Guid/fields/mData1 `` |
| `` System.Guid `` | `` mData2 `` → `` System.UInt16 `` | `` Private \| InitOnly `` | `` /System.Guid/fields/mData2 `` |
| `` System.Guid `` | `` mData3 `` → `` System.UInt16 `` | `` Private \| InitOnly `` | `` /System.Guid/fields/mData3 `` |
| `` System.Guid `` | `` mData4L `` → `` System.UInt64 `` | `` Private \| InitOnly `` | `` /System.Guid/fields/mData4L `` |
| `` System.Int32 `` | `` m_value `` → `` System.Int32 `` | `` Private \| InitOnly `` | `` /System.Int32/fields/m_value `` |
| `` ace.GAElement`1<ace.GUIManagerBase> `` | `` _Instance `` → `` ace.GUIManagerBase `` | `` Private \| Static `` | `` /ace.GAElement`1<ace.GUIManagerBase>/fields/_Instance `` |
| `` ace.GAElement`1<ace.SaveDataManagerBase> `` | `` _Instance `` → `` ace.SaveDataManagerBase `` | `` Private \| Static `` | `` /ace.GAElement`1<ace.SaveDataManagerBase>/fields/_Instance `` |
| `` ace.GAElement`1<app.VariousDataManager> `` | `` _Instance `` → `` app.VariousDataManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.VariousDataManager>/fields/_Instance `` |
| `` ace.user_data.ExcelUserData `` | `` _Values `` → `` ace.user_data.ExcelUserData.cData[] `` | `` Family \| ExposeMember `` | `` /ace.user_data.ExcelUserData/fields/_Values `` |
| `` app.ArmorDef.ARMOR_PARTS_Serializable `` | `` _Value `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.ArmorDef.ARMOR_PARTS_Serializable/fields/_Value `` |
| `` app.ArmorDef.MODEL_VARIETY_Serializable `` | `` _Value `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.ArmorDef.MODEL_VARIETY_Serializable/fields/_Value `` |
| `` app.ArmorDef.SERIES_Serializable `` | `` _Value `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.ArmorDef.SERIES_Serializable/fields/_Value `` |
| `` app.GUIManager `` | `` <DLC>k__BackingField `` → `` app.cGUISystemModuleDlc `` | `` Private `` | `` /app.GUIManager/fields/<DLC>k__BackingField `` |
| `` app.SaveDataManager `` | `` CurrentUserDataIndex `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.SaveDataManager/fields/CurrentUserDataIndex `` |
| `` app.SaveDataManager `` | `` MAX_USER_SAVEDATA `` → `` System.UInt32 `` = `` 3 `` | `` Private \| Static \| Literal `` | `` /app.SaveDataManager/fields/MAX_USER_SAVEDATA `` |
| `` app.SaveDataManager `` | `` _UserSaveData `` → `` app.savedata.cUserSaveData `` | `` Private `` | `` /app.SaveDataManager/fields/_UserSaveData `` |
| `` app.VariousDataManager `` | `` _Setting `` → `` app.user_data.VariousDataManagerSetting `` | `` Private \| ExposeMember `` | `` /app.VariousDataManager/fields/_Setting `` |
| `` app.cGUISystemModuleDlc `` | `` _Links `` → `` System.Collections.Generic.Dictionary`2[[System.Int32, System.Private.CoreLib, Version=1.0.0.0, Culture=neutral, PublicKeyToken=null],[app.dlc.DlcProductId.ID[], System.Private.CoreLib, Version=1.0.0.0, Culture=neutral, PublicKeyToken=null]][] `` | `` Private `` | `` /app.cGUISystemModuleDlc/fields/_Links `` |
| `` app.savedata.cEquipParam `` | `` _OuterArmorCurrent `` → `` app.savedata.cOuterArmorSet `` | `` Private \| ExposeMember `` | `` /app.savedata.cEquipParam/fields/_OuterArmorCurrent `` |
| `` app.savedata.cOuterArmorParam `` | `` Gender `` → `` app.CharacterDef.GENDER `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.savedata.cOuterArmorParam/fields/Gender `` |
| `` app.savedata.cOuterArmorParam `` | `` Series `` → `` app.ArmorDef.SERIES `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.savedata.cOuterArmorParam/fields/Series `` |
| `` app.savedata.cOuterArmorSet `` | `` OUTER_ARMOR_SLOTS `` → `` System.UInt32 `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.savedata.cOuterArmorSet/fields/OUTER_ARMOR_SLOTS `` |
| `` app.savedata.cOuterArmorSet `` | `` _Armor `` → `` app.savedata.cOuterArmorParam[] `` | `` Private \| ExposeMember `` | `` /app.savedata.cOuterArmorSet/fields/_Armor `` |
| `` app.savedata.cUserSaveData `` | `` _Data `` → `` app.savedata.cUserSaveParam[] `` | `` Private \| ExposeMember `` | `` /app.savedata.cUserSaveData/fields/_Data `` |
| `` app.savedata.cUserSaveParam `` | `` _Equip `` → `` app.savedata.cEquipParam `` | `` Private \| ExposeMember `` | `` /app.savedata.cUserSaveParam/fields/_Equip `` |
| `` app.user_data.ArmorSeriesData.cData `` | `` _IsOneSet `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_IsOneSet `` |
| `` app.user_data.ArmorSeriesData.cData `` | `` _ModId `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_ModId `` |
| `` app.user_data.ArmorSeriesData.cData `` | `` _ModelVariety `` → `` app.ArmorDef.MODEL_VARIETY_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_ModelVariety `` |
| `` app.user_data.ArmorSeriesData.cData `` | `` _Series `` → `` app.ArmorDef.SERIES_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_Series `` |
| `` app.user_data.ArmorSeriesData.cData `` | `` _SortId `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_SortId `` |
| `` app.user_data.DlcLinkData `` | `` _OuterArmor `` → `` app.user_data.DlcLinkDataOuterArmor `` | `` Private \| ExposeMember `` | `` /app.user_data.DlcLinkData/fields/_OuterArmor `` |
| `` app.user_data.DlcLinkDataOuterArmor.cData `` | `` _ArmorSeries_Fixed `` → `` app.ArmorDef.SERIES_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.DlcLinkDataOuterArmor.cData/fields/_ArmorSeries_Fixed `` |
| `` app.user_data.EquipDataSetting `` | `` ArmorSeriesDataIndex `` → `` System.Int32[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EquipDataSetting/fields/ArmorSeriesDataIndex `` |
| `` app.user_data.EquipDataSetting `` | `` OuterArmorDataIndex `` → `` System.Int32[][] `` | `` FamANDAssem \| Family `` | `` /app.user_data.EquipDataSetting/fields/OuterArmorDataIndex `` |
| `` app.user_data.EquipDataSetting `` | `` _ArmorSeriesData `` → `` app.user_data.ArmorSeriesData `` | `` Private \| ExposeMember `` | `` /app.user_data.EquipDataSetting/fields/_ArmorSeriesData `` |
| `` app.user_data.EquipDataSetting `` | `` _OuterArmorData `` → `` app.user_data.OuterArmorData `` | `` Private \| ExposeMember `` | `` /app.user_data.EquipDataSetting/fields/_OuterArmorData `` |
| `` app.user_data.OuterArmorData.cData `` | `` _DataValue `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_DataValue `` |
| `` app.user_data.OuterArmorData.cData `` | `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_Index `` |
| `` app.user_data.OuterArmorData.cData `` | `` _NameFemale `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_NameFemale `` |
| `` app.user_data.OuterArmorData.cData `` | `` _NameMale `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_NameMale `` |
| `` app.user_data.OuterArmorData.cData `` | `` _PartsType `` → `` app.ArmorDef.ARMOR_PARTS_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_PartsType `` |
| `` app.user_data.OuterArmorData.cData `` | `` _Series `` → `` app.ArmorDef.SERIES_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_Series `` |
| `` app.user_data.VariousDataManagerSetting `` | `` _DlcLinkData `` → `` app.user_data.DlcLinkData `` | `` Private \| ExposeMember `` | `` /app.user_data.VariousDataManagerSetting/fields/_DlcLinkData `` |
| `` app.user_data.VariousDataManagerSetting `` | `` _EquipDatas `` → `` app.user_data.EquipDataSetting `` | `` Private \| ExposeMember `` | `` /app.user_data.VariousDataManagerSetting/fields/_EquipDatas `` |

### 本机枚举

| 名称 | 起始行 | 核对项数 |
|---|---:|---:|
| `` app.ArmorDef.ARMOR_PARTS `` | 10216 | 7 |
| `` app.ArmorDef.ARMOR_PARTS_Fixed `` | 192175 | 7 |
| `` app.ArmorDef.MODEL_VARIETY_Fixed `` | 32728 | 3 |
| `` app.ArmorDef.SERIES `` | 181063 | 242 |
| `` app.ArmorDef.SERIES_Fixed `` | 28 | 242 |
| `` app.CharacterDef.GENDER `` | 28690 | 3 |
| `` app.DLC_ITEM_STATE `` | 127252 | 3 |
| `` app.DLC_ITEM_TYPE `` | 99984 | 25 |

## `` MHWilds_CustomRandomMealSkills ``

Lua SHA-256 为 `` 0bbe9b465e8a7728ea37bb70ff3fb087006719592f225ed7fcbc1860c4d3b6fc ``。

### 挂接入口（10）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` app.FacilityDining `` | `` execute(app.cMealEffect, System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/execute1013462 `` |
| `` app.GUI090200 `` | `` onClose() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI090200/methods/onClose713041 `` |
| `` app.GUI090200.<>c__DisplayClass79_0 `` | `` <executeMyset>b__1(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| FamANDAssem \| HideBySig `` | `` /app.GUI090200.<>c__DisplayClass79_0/methods/<executeMyset>b__11195250 `` |
| `` app.GUI090200PartsMainList `` | `` <execute>b__85_1(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/<execute>b__85_1713128 `` |
| `` app.GUI090200PartsMainList `` | `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/getCurrentMealEffect713114 `` |
| `` app.GUI090200PartsMysetContents `` | `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMysetContents/methods/getCurrentMealEffect712946 `` |
| `` app.GUI090200PartsMysetList `` | `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMysetList/methods/getCurrentMealEffect712915 `` |
| `` app.GUI090203PartsMainList `` | `` <execute>b__46_1(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/<execute>b__46_1713176 `` |
| `` app.GUI090203PartsMainList `` | `` end() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/end713171 `` |
| `` app.GUI090203PartsMainList `` | `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/getCurrentMealEffect713169 `` |

### 调用方法（14）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` ace.GAElement`1<app.PlayerManager> `` | `` get_Instance() `` → `` app.PlayerManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.PlayerManager>/methods/get_Instance439060 `` |
| `` ace.GAElement`1<app.VariousDataManager> `` | `` get_Instance() `` → `` app.VariousDataManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.VariousDataManager>/methods/get_Instance1014514 `` |
| `` app.HunterCharacter `` | `` get_HunterContext() `` → `` app.cHunterContext `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_HunterContext730687 `` |
| `` app.ItemDef `` | `` isValid(app.ItemDef.ID) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ItemDef/methods/isValid733054 `` |
| `` app.MealDef `` | `` isValid(app.MealDef.SKILL) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/isValid372411 `` |
| `` app.MealUtil `` | `` getFoodDataFromItemId(app.ItemDef.ID) `` → `` app.user_data.FoodData.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getFoodDataFromItemId1202742 `` |
| `` app.PlayerManager `` | `` getMasterPlayer() `` → `` app.cPlayerManageInfo `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/getMasterPlayer446403 `` |
| `` app.cHunterStatus `` | `` get_IsNpc() `` → `` System.Boolean `` | 实例 · 同址 8 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_IsNpc494272 `` |
| `` app.cMealEffect `` | `` addSkill(app.MealDef.SKILL) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/addSkill493821 `` |
| `` app.cMealEffect `` | `` copyFrom(app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/copyFrom493816 `` |
| `` app.cMealEffect `` | `` resetMealSkill() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/resetMealSkill493823 `` |
| `` app.cMealEffect `` | `` setDurationSec(System.Single) `` → `` System.Void `` | 实例 · 同址 45 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/setDurationSec493812 `` |
| `` app.cPlayerManageInfo `` | `` get_CharacterValid() `` → `` System.Boolean `` | 实例 · 同址 32 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_CharacterValid525424 `` |
| `` via.gui.message `` | `` get(System.Guid, via.Language) `` → `` System.String `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /via.gui.message/methods/get1001169 `` |

### 访问字段（65）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` System.Int32 `` | `` m_value `` → `` System.Int32 `` | `` Private \| InitOnly `` | `` /System.Int32/fields/m_value `` |
| `` System.Single `` | `` m_value `` → `` System.Single `` | `` Private \| InitOnly `` | `` /System.Single/fields/m_value `` |
| `` System.UInt32 `` | `` m_value `` → `` System.UInt32 `` | `` Private \| InitOnly `` | `` /System.UInt32/fields/m_value `` |
| `` ace.Bitset `` | `` _Value `` → `` System.UInt32[] `` | `` Private \| ExposeMember `` | `` /ace.Bitset/fields/_Value `` |
| `` ace.GAElement`1<app.PlayerManager> `` | `` _Instance `` → `` app.PlayerManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.PlayerManager>/fields/_Instance `` |
| `` ace.GAElement`1<app.VariousDataManager> `` | `` _Instance `` → `` app.VariousDataManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.VariousDataManager>/fields/_Instance `` |
| `` ace.user_data.ExcelUserData `` | `` _Values `` → `` ace.user_data.ExcelUserData.cData[] `` | `` Family \| ExposeMember `` | `` /ace.user_data.ExcelUserData/fields/_Values `` |
| `` app.FacilityDining `` | `` <MealInfo>k__BackingField `` → `` app.cMealMySetUse `` | `` Private `` | `` /app.FacilityDining/fields/<MealInfo>k__BackingField `` |
| `` app.GUI090200.<>c__DisplayClass79_0 `` | `` mysetData `` → `` app.cMealMySetUse `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090200.<>c__DisplayClass79_0/fields/mysetData `` |
| `` app.GUI090200PartsMainList `` | `` <_AddFoodsIndex>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.GUI090200PartsMainList/fields/<_AddFoodsIndex>k__BackingField `` |
| `` app.GUI090200PartsMainList `` | `` <_PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.GUI090200PartsMainList/fields/<_PortableFoodType>k__BackingField `` |
| `` app.GUI090200PartsMysetContents `` | `` <_AddFoods>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.GUI090200PartsMysetContents/fields/<_AddFoods>k__BackingField `` |
| `` app.GUI090200PartsMysetContents `` | `` <_PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.GUI090200PartsMysetContents/fields/<_PortableFoodType>k__BackingField `` |
| `` app.GUI090200PartsMysetList `` | `` <_MysetData>k__BackingField `` → `` app.cMealMySetUse `` | `` Private `` | `` /app.GUI090200PartsMysetList/fields/<_MysetData>k__BackingField `` |
| `` app.GUI090203PartsMainList `` | `` <_AddFoodsIndex>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_AddFoodsIndex>k__BackingField `` |
| `` app.GUI090203PartsMainList `` | `` <_AddFoodsNum>k__BackingField `` → `` System.Int32 `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_AddFoodsNum>k__BackingField `` |
| `` app.GUI090203PartsMainList `` | `` <_PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_PortableFoodType>k__BackingField `` |
| `` app.GUI090203PartsMainList `` | `` <_UseAddFoods>k__BackingField `` → `` System.Boolean `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_UseAddFoods>k__BackingField `` |
| `` app.HunterCharacter `` | `` _ContextHolder `` → `` app.IHunterContextHolder `` | `` Private `` | `` /app.HunterCharacter/fields/_ContextHolder `` |
| `` app.ItemDef.ID `` | `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ItemDef.ID/fields/value__ `` |
| `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` | `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/value__ `` |
| `` app.MealDef.SKILL `` | `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.SKILL/fields/value__ `` |
| `` app.PlayerManager `` | `` _PlayerList `` → `` app.cPlayerManageControl[] `` | `` Private \| ExposeMember `` | `` /app.PlayerManager/fields/_PlayerList `` |
| `` app.VariousDataManager `` | `` _Setting `` → `` app.user_data.VariousDataManagerSetting `` | `` Private \| ExposeMember `` | `` /app.VariousDataManager/fields/_Setting `` |
| `` app.cHunterContext `` | `` <HunterStatus>k__BackingField `` → `` app.cHunterStatus `` | `` Private `` | `` /app.cHunterContext/fields/<HunterStatus>k__BackingField `` |
| `` app.cHunterContext `` | `` _IsUserControl `` → `` System.Boolean `` | `` Private `` | `` /app.cHunterContext/fields/_IsUserControl `` |
| `` app.cHunterMealEffect `` | `` _IsEffectActive `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.cHunterMealEffect/fields/_IsEffectActive `` |
| `` app.cHunterMealEffect `` | `` _MealEffect `` → `` app.cMealEffect `` | `` Private \| ExposeMember `` | `` /app.cHunterMealEffect/fields/_MealEffect `` |
| `` app.cHunterStatus `` | `` _MealEffect `` → `` app.cHunterMealEffect `` | `` Private \| ExposeMember `` | `` /app.cHunterStatus/fields/_MealEffect `` |
| `` app.cMealEffect `` | `` <DurationSec>k__BackingField `` → `` System.Single `` | `` Private `` | `` /app.cMealEffect/fields/<DurationSec>k__BackingField `` |
| `` app.cMealEffect `` | `` <SkillEnabeFlag>k__BackingField `` → `` ace.Bitset`1<app.MealDef.SKILL> `` | `` Private `` | `` /app.cMealEffect/fields/<SkillEnabeFlag>k__BackingField `` |
| `` app.cMealEffect `` | `` <SkillFlag>k__BackingField `` → `` ace.Bitset`1<app.MealDef.SKILL> `` | `` Private `` | `` /app.cMealEffect/fields/<SkillFlag>k__BackingField `` |
| `` app.cMealEffect `` | `` _AttackAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_AttackAdd `` |
| `` app.cMealEffect `` | `` _AttrResistAdd `` → `` System.Single[] `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_AttrResistAdd `` |
| `` app.cMealEffect `` | `` _DefenceAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_DefenceAdd `` |
| `` app.cMealEffect `` | `` _DurationTimer `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_DurationTimer `` |
| `` app.cMealEffect `` | `` _MaxHealthAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_MaxHealthAdd `` |
| `` app.cMealEffect `` | `` _MaxStaminaAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_MaxStaminaAdd `` |
| `` app.cMealEffect `` | `` _SkillEnum `` → `` app.MealDef.SKILL[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cMealEffect/fields/_SkillEnum `` |
| `` app.cMealMySetUse `` | `` <AddFoods>k__BackingField `` → `` app.ItemDef.ID[] `` | `` Private `` | `` /app.cMealMySetUse/fields/<AddFoods>k__BackingField `` |
| `` app.cMealMySetUse `` | `` <PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.cMealMySetUse/fields/<PortableFoodType>k__BackingField `` |
| `` app.cPlayerManageControl `` | `` _PlayerInfo `` → `` app.cPlayerManageInfo `` | `` Private \| ExposeMember `` | `` /app.cPlayerManageControl/fields/_PlayerInfo `` |
| `` app.cPlayerManageInfo `` | `` <Character>k__BackingField `` → `` app.HunterCharacter `` | `` Private `` | `` /app.cPlayerManageInfo/fields/<Character>k__BackingField `` |
| `` app.cPlayerManageInfo `` | `` _IsRequestedDestroy `` → `` System.Boolean `` | `` Private `` | `` /app.cPlayerManageInfo/fields/_IsRequestedDestroy `` |
| `` app.user_data.FacilityDiningSetting `` | `` _FoodData `` → `` app.user_data.FoodData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_FoodData `` |
| `` app.user_data.FacilityDiningSetting `` | `` _MealData `` → `` app.user_data.MealData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealData `` |
| `` app.user_data.FacilityDiningSetting `` | `` _MealSkill `` → `` app.user_data.MealSkillData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealSkill `` |
| `` app.user_data.FacilityDiningSetting `` | `` _MealSkillRandomTable `` → `` app.user_data.MealSkillRandomTable `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealSkillRandomTable `` |
| `` app.user_data.FacilitySetting `` | `` _FacilityDiningSetting `` → `` app.user_data.FacilityDiningSetting `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilitySetting/fields/_FacilityDiningSetting `` |
| `` app.user_data.FoodData.cData `` | `` <ItemId>k__BackingField `` → `` app.ItemDef.ID `` | `` Private `` | `` /app.user_data.FoodData.cData/fields/<ItemId>k__BackingField `` |
| `` app.user_data.FoodData.cData `` | `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL `` | `` Private `` | `` /app.user_data.FoodData.cData/fields/<MealSkill>k__BackingField `` |
| `` app.user_data.FoodData.cData `` | `` _IsMain `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_IsMain `` |
| `` app.user_data.FoodData.cData `` | `` _MealSkill `` → `` app.MealDef.SKILL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_MealSkill `` |
| `` app.user_data.FoodData.cData `` | `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_RandomTable `` |
| `` app.user_data.MealData.cData `` | `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL[] `` | `` Private `` | `` /app.user_data.MealData.cData/fields/<MealSkill>k__BackingField `` |
| `` app.user_data.MealData.cData `` | `` <PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.user_data.MealData.cData/fields/<PortableFoodType>k__BackingField `` |
| `` app.user_data.MealData.cData `` | `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_RandomTable `` |
| `` app.user_data.MealSkillData.cData `` | `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL `` | `` Private `` | `` /app.user_data.MealSkillData.cData/fields/<MealSkill>k__BackingField `` |
| `` app.user_data.MealSkillData.cData `` | `` _MealSkill `` → `` app.MealDef.SKILL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_MealSkill `` |
| `` app.user_data.MealSkillData.cData `` | `` _Name `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_Name `` |
| `` app.user_data.MealSkillRandomTable.cData `` | `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL `` | `` Private `` | `` /app.user_data.MealSkillRandomTable.cData/fields/<MealSkill>k__BackingField `` |
| `` app.user_data.MealSkillRandomTable.cData `` | `` _MealSkill `` → `` app.MealDef.SKILL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_MealSkill `` |
| `` app.user_data.MealSkillRandomTable.cData `` | `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_RandomTable `` |
| `` app.user_data.MealSkillRandomTable.cData `` | `` _RandomValue `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_RandomValue `` |
| `` app.user_data.VariousDataManagerSetting `` | `` _FacilitySetting `` → `` app.user_data.FacilitySetting `` | `` Private \| ExposeMember `` | `` /app.user_data.VariousDataManagerSetting/fields/_FacilitySetting `` |

### 本机枚举

| 名称 | 起始行 | 核对项数 |
|---|---:|---:|
| `` app.ItemDef.ID `` | 55208 | 976 |
| `` app.MealDef.PORTABLE_FOOD `` | 170308 | 5 |
| `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` | 74484 | 10 |
| `` app.MealDef.SKILL `` | 107260 | 41 |
| `` app.MealDef.SKILL_Fixed `` | 132844 | 41 |
| `` via.Language `` | 130821 | 35 |

## `` MHWilds_ReduceElementalVFX ``

Lua SHA-256 为 `` bcd5b5c527bbd95c4b3dc32e673015717db26a1a3f1f56d90fefc67a41536bca ``。

### 挂接入口（18）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` app.EPVExpertCommon `` | `` playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertCommon/methods/playEffect17877 `` |
| `` app.EPVExpertCommon `` | `` playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertCommon/methods/playEffectLoop17878 `` |
| `` app.EPVExpertCommon.<getRequestInfo>d__21 `` | `` MoveNext() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /app.EPVExpertCommon.<getRequestInfo>d__21/methods/MoveNext1183628 `` |
| `` app.EPVExpertHit `` | `` playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertHit/methods/playEffect16748 `` |
| `` app.EPVExpertHit.<getRequestInfo>d__8 `` | `` MoveNext() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/methods/MoveNext1183660 `` |
| `` app.cEnemyStockDamage.mcAnimalHitMarkManager `` | `` playHitMarkEffect(app.cEnemyStockDamage.cCalcDamage, app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cEnemyStockDamage.mcAnimalHitMarkManager/methods/playHitMarkEffect616523 `` |
| `` app.cEnemyStockDamage.mcEnemyHitMarkManager `` | `` playHitMarkEffect(app.cEnemyStockDamage.cCalcDamage, app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cEnemyStockDamage.mcEnemyHitMarkManager/methods/playHitMarkEffect616518 `` |
| `` app.mcShellCallEffect `` | `` callShellHitMarkEffect(app.HitInfo, via.vec3, via.Quaternion) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.mcShellCallEffect/methods/callShellHitMarkEffect264629 `` |
| `` app.mcShellPlGun `` | `` callHitMarkEffect(app.HitInfo, System.Nullable`1<via.vec3>, System.Nullable`1<via.Quaternion>) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.mcShellPlGun/methods/callHitMarkEffect265362 `` |
| `` app.mcShellPlWp11Arrow `` | `` callHitMarkEffect(app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.mcShellPlWp11Arrow/methods/callHitMarkEffect552271 `` |
| `` via.effect.script.ObjectEffectManager `` | `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740742 `` |
| `` via.effect.script.ObjectEffectManager `` | `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.mat4, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault ``，P7 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740743 `` |
| `` via.effect.script.ObjectEffectManager `` | `` requestEffect(via.effect.script.RequestEffectParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740797 `` |
| `` via.effect.script.ObjectEffectManager `` | `` requestEffectInternal(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo, via.effect.script.EffectManager.RequestParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffectInternal740796 `` |
| `` via.effect.script.ObjectEffectManager2 `` | `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20542 `` |
| `` via.effect.script.ObjectEffectManager2 `` | `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.mat4, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault ``，P7 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20543 `` |
| `` via.effect.script.ObjectEffectManager2 `` | `` requestEffect(via.effect.script.RequestEffectParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20597 `` |
| `` via.effect.script.ObjectEffectManager2 `` | `` requestEffectInternal(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo, via.effect.script.EffectManager.RequestParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffectInternal20596 `` |

### 调用方法（48）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` System.Collections.Generic.List`1<app.EPVExpertCommonData.Element> `` | `` GetRange(System.Int32, System.Int32) `` → `` System.Collections.Generic.List`1<app.EPVExpertCommonData.Element> `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /System.Collections.Generic.List`1<app.EPVExpertCommonData.Element>/methods/GetRange17276 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertCommonData.Element> `` | `` RemoveAt(System.Int32) `` → `` System.Void `` | 实例 · 同址 2403 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /System.Collections.Generic.List`1<app.EPVExpertCommonData.Element>/methods/RemoveAt17282 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertCommonData.Element> `` | `` get_Count() `` → `` System.Int32 `` | 实例 · 同址 2993 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<app.EPVExpertCommonData.Element>/methods/get_Count17252 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertCommonData.Element> `` | `` get_Item(System.Int32) `` → `` app.EPVExpertCommonData.Element `` | 实例 · 同址 2406 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<app.EPVExpertCommonData.Element>/methods/get_Item17254 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | `` GetRange(System.Int32, System.Int32) `` → `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /System.Collections.Generic.List`1<app.EPVExpertHitData.Element>/methods/GetRange16473 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | `` RemoveAt(System.Int32) `` → `` System.Void `` | 实例 · 同址 2403 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /System.Collections.Generic.List`1<app.EPVExpertHitData.Element>/methods/RemoveAt16479 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | `` get_Count() `` → `` System.Int32 `` | 实例 · 同址 2993 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<app.EPVExpertHitData.Element>/methods/get_Count16449 `` |
| `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | `` get_Item(System.Int32) `` → `` app.EPVExpertHitData.Element `` | 实例 · 同址 2406 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<app.EPVExpertHitData.Element>/methods/get_Item16451 `` |
| `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer> `` | `` get_Count() `` → `` System.Int32 `` | 实例 · 同址 2993 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer>/methods/get_Count9230 `` |
| `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer> `` | `` get_Item(System.Int32) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 2406 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer>/methods/get_Item9232 `` |
| `` System.Collections.Generic.List`1<via.effect.script.EPVDataElement> `` | `` get_Count() `` → `` System.Int32 `` | 实例 · 同址 2993 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<via.effect.script.EPVDataElement>/methods/get_Count8001 `` |
| `` System.Collections.Generic.List`1<via.effect.script.EPVDataElement> `` | `` get_Item(System.Int32) `` → `` via.effect.script.EPVDataElement `` | 实例 · 同址 2406 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<via.effect.script.EPVDataElement>/methods/get_Item8003 `` |
| `` System.Collections.Generic.List`1<via.effect.script.ObjectEffectManagerBase.CreatedEffectData> `` | `` get_Count() `` → `` System.Int32 `` | 实例 · 同址 2993 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<via.effect.script.ObjectEffectManagerBase.CreatedEffectData>/methods/get_Count18865 `` |
| `` System.Collections.Generic.List`1<via.effect.script.ObjectEffectManagerBase.CreatedEffectData> `` | `` get_Item(System.Int32) `` → `` via.effect.script.ObjectEffectManagerBase.CreatedEffectData `` | 实例 · 同址 2406 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /System.Collections.Generic.List`1<via.effect.script.ObjectEffectManagerBase.CreatedEffectData>/methods/get_Item18867 `` |
| `` ace.GAElement`1<app.MasterFieldManager> `` | `` get_Instance() `` → `` app.MasterFieldManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.MasterFieldManager>/methods/get_Instance767829 `` |
| `` ace.GAElement`1<app.PlayerManager> `` | `` get_Instance() `` → `` app.PlayerManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.PlayerManager>/methods/get_Instance439060 `` |
| `` ace.cActionController `` | `` get_CurrentActionID() `` → `` ace.ACTION_ID `` | 实例 · 同址 7 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.cActionController/methods/get_CurrentActionID246643 `` |
| `` app.CharacterBase `` | `` get_BaseActionController() `` → `` ace.cActionController `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.CharacterBase/methods/get_BaseActionController728346 `` |
| `` app.CharacterBase `` | `` get_SubActionController() `` → `` ace.cActionController `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.CharacterBase/methods/get_SubActionController728347 `` |
| `` app.FieldUtil `` | `` isTrainingStage(app.FieldDef.STAGE) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FieldUtil/methods/isTrainingStage1185051 `` |
| `` app.HitInfo `` | `` getActualAttackOwner() `` → `` via.GameObject `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.HitInfo/methods/getActualAttackOwner248037 `` |
| `` app.HitInfo `` | `` get_AttackData() `` → `` app.cAttackParamBase `` | 实例 · 同址 130 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_AttackData248019 `` |
| `` app.HitInfo `` | `` get_AttackObj() `` → `` via.GameObject `` | 实例 · 同址 308 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_AttackObj247999 `` |
| `` app.HitInfo `` | `` get_AttackOwner() `` → `` via.GameObject `` | 实例 · 同址 366 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_AttackOwner247995 `` |
| `` app.HitInfo `` | `` get_HitID() `` → `` System.Int32 `` | 实例 · 同址 20 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_HitID248027 `` |
| `` app.HunterCharacter `` | `` get_HunterContext() `` → `` app.cHunterContext `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_HunterContext730687 `` |
| `` app.HunterCharacter `` | `` get_HunterEffect() `` → `` app.cHunterEffect `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_HunterEffect730846 `` |
| `` app.MasterFieldManager `` | `` get_CurrentStage() `` → `` app.FieldDef.STAGE `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.MasterFieldManager/methods/get_CurrentStage771230 `` |
| `` app.PlayerManager `` | `` getMasterPlayer() `` → `` app.cPlayerManageInfo `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/getMasterPlayer446403 `` |
| `` app.cHunterStatus `` | `` get_AttackPower() `` → `` app.cHunterAttackPower `` | 实例 · 同址 3086 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_AttackPower494257 `` |
| `` app.cHunterStatus `` | `` get_IsNpc() `` → `` System.Boolean `` | 实例 · 同址 8 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_IsNpc494272 `` |
| `` app.cPlayerManageInfo `` | `` get_Character() `` → `` app.HunterCharacter `` | 实例 · 同址 2144 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_Character525427 `` |
| `` app.cPlayerManageInfo `` | `` get_CharacterValid() `` → `` System.Boolean `` | 实例 · 同址 32 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_CharacterValid525424 `` |
| `` app.cPlayerManageInfo `` | `` get_Object() `` → `` via.GameObject `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_Object525425 `` |
| `` via.Component `` | `` get_GameObject() `` → `` via.GameObject `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.Component/methods/get_GameObject1668 `` |
| `` via.Component `` | `` get_Valid() `` → `` System.Boolean `` | 实例 · 同址 105 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.Component/methods/get_Valid1669 `` |
| `` via.GameObject `` | `` get_Valid() `` → `` System.Boolean `` | 实例 · 同址 35 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.GameObject/methods/get_Valid756455 `` |
| `` via.effect.script.CreatedEffectContainer `` | `` getEPVDataElement() `` → `` System.Collections.Generic.List`1<via.effect.script.EPVDataElement> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.CreatedEffectContainer/methods/getEPVDataElement8131 `` |
| `` via.effect.script.CreatedEffectContainer `` | `` getSerialNo() `` → `` System.Int32 `` | 实例 · 同址 43 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.CreatedEffectContainer/methods/getSerialNo8110 `` |
| `` via.effect.script.CreatedEffectContainer `` | `` get_isDisposing() `` → `` System.Boolean `` | 实例 · 同址 28 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isDisposing8065 `` |
| `` via.effect.script.CreatedEffectContainer `` | `` get_isFinished() `` → `` System.Boolean `` | 实例 · 同址 15 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isFinished8060 `` |
| `` via.effect.script.CreatedEffectContainer `` | `` get_isLoopEffect() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isLoopEffect8073 `` |
| `` via.effect.script.CreatedEffectContainer `` | `` setUniformScale(System.Single) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/setUniformScale8151 `` |
| `` via.effect.script.EffectManager.RequestInfo `` | `` get_RequestParam() `` → `` via.effect.script.EffectManager.RequestParam `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectManager.RequestInfo/methods/get_RequestParam8872 `` |
| `` via.effect.script.EffectManager.RequestInfo `` | `` set_RequestParam(via.effect.script.EffectManager.RequestParam) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectManager.RequestInfo/methods/set_RequestParam8873 `` |
| `` via.effect.script.EffectManager.RequestParam `` | `` create() `` → `` via.effect.script.EffectManager.RequestParam `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /via.effect.script.EffectManager.RequestParam/methods/create6447 `` |
| `` via.effect.script.EffectManager.RequestParam `` | `` set(via.effect.script.EPVStandardData.Element) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.EffectManager.RequestParam/methods/set6448 `` |
| `` via.effect.script.EffectManager.RequestParam `` | `` set(via.effect.script.EffectManager.RequestParam) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.EffectManager.RequestParam/methods/set6449 `` |

### 访问字段（57）

| 声明类型 | 成员与返回类型 | 类型及参数 | JSON Pointer |
|---|---|---|---|
| `` ace.ACTION_ID `` | `` _Category `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /ace.ACTION_ID/fields/_Category `` |
| `` ace.ACTION_ID `` | `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /ace.ACTION_ID/fields/_Index `` |
| `` ace.GAElement`1<app.MasterFieldManager> `` | `` _Instance `` → `` app.MasterFieldManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.MasterFieldManager>/fields/_Instance `` |
| `` ace.GAElement`1<app.PlayerManager> `` | `` _Instance `` → `` app.PlayerManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.PlayerManager>/fields/_Instance `` |
| `` app.EPVExpertCommon.<getRequestInfo>d__21 `` | `` <>1__state `` → `` System.Int32 `` | `` Private `` | `` /app.EPVExpertCommon.<getRequestInfo>d__21/fields/<>1__state `` |
| `` app.EPVExpertCommon.<getRequestInfo>d__21 `` | `` <>2__current `` → `` via.effect.script.EffectManager.RequestInfo `` | `` Private `` | `` /app.EPVExpertCommon.<getRequestInfo>d__21/fields/<>2__current `` |
| `` app.EPVExpertCommon.<getRequestInfo>d__21 `` | `` Owner `` → `` via.GameObject `` | `` Private `` | `` /app.EPVExpertCommon.<getRequestInfo>d__21/fields/Owner `` |
| `` app.EPVExpertCommon.<getRequestInfo>d__21 `` | `` elements `` → `` System.Collections.Generic.List`1<app.EPVExpertCommonData.Element> `` | `` Private `` | `` /app.EPVExpertCommon.<getRequestInfo>d__21/fields/elements `` |
| `` app.EPVExpertCommon.<getRequestInfo>d__21 `` | `` parent `` → `` via.GameObject `` | `` Private `` | `` /app.EPVExpertCommon.<getRequestInfo>d__21/fields/parent `` |
| `` app.EPVExpertCommonData.Element `` | `` _ElementID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.EPVExpertCommonData.Element/fields/_ElementID `` |
| `` app.EPVExpertHit.<getRequestInfo>d__8 `` | `` <>1__state `` → `` System.Int32 `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/<>1__state `` |
| `` app.EPVExpertHit.<getRequestInfo>d__8 `` | `` <>2__current `` → `` via.effect.script.EffectManager.RequestInfo `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/<>2__current `` |
| `` app.EPVExpertHit.<getRequestInfo>d__8 `` | `` <>4__this `` → `` app.EPVExpertHit `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/<>4__this `` |
| `` app.EPVExpertHit.<getRequestInfo>d__8 `` | `` elements `` → `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/elements `` |
| `` app.EPVExpertHitData.Element `` | `` _ElementID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.EPVExpertHitData.Element/fields/_ElementID `` |
| `` app.EPVExpertHitData.Element `` | `` _Sub `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.EPVExpertHitData.Element/fields/_Sub `` |
| `` app.HunterCharacter `` | `` _ContextHolder `` → `` app.IHunterContextHolder `` | `` Private `` | `` /app.HunterCharacter/fields/_ContextHolder `` |
| `` app.HunterCharacter `` | `` _HunterComp `` → `` app.HunterCharacter.COMPONENT_HOLDER `` | `` Private \| ExposeMember `` | `` /app.HunterCharacter/fields/_HunterComp `` |
| `` app.HunterCharacter.COMPONENT_HOLDER `` | `` Prepare `` → `` app.HunterPrepare `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.HunterCharacter.COMPONENT_HOLDER/fields/Prepare `` |
| `` app.HunterPrepare `` | `` <WeaponBuilder>k__BackingField `` → `` app.mcHunterWeaponBuilder `` | `` Private `` | `` /app.HunterPrepare/fields/<WeaponBuilder>k__BackingField `` |
| `` app.MasterFieldManager `` | `` _CurrentStage `` → `` app.FieldDef.STAGE `` | `` Private `` | `` /app.MasterFieldManager/fields/_CurrentStage `` |
| `` app.PlayerManager `` | `` _PlayerList `` → `` app.cPlayerManageControl[] `` | `` Private \| ExposeMember `` | `` /app.PlayerManager/fields/_PlayerList `` |
| `` app.cAttackParamBase `` | `` _AttackAttr `` → `` app.HitDef.ATTR `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamBase/fields/_AttackAttr `` |
| `` app.cAttackParamPl `` | `` _IsNPC `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_IsNPC `` |
| `` app.cAttackParamPl `` | `` _IsReserveShellHit `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_IsReserveShellHit `` |
| `` app.cAttackParamPl `` | `` _WeaponType `` → `` app.WeaponDef.TYPE `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_WeaponType `` |
| `` app.cEffectController `` | `` _CommonEffect `` → `` app.EPVExpertCommon `` | `` Private `` | `` /app.cEffectController/fields/_CommonEffect `` |
| `` app.cHunterAttackPower `` | `` _WeaponAttrType `` → `` app.WeaponDef.ATTR `` | `` Private \| ExposeMember `` | `` /app.cHunterAttackPower/fields/_WeaponAttrType `` |
| `` app.cHunterContext `` | `` <CreateInfo>k__BackingField `` → `` app.cHunterCreateInfo `` | `` Private `` | `` /app.cHunterContext/fields/<CreateInfo>k__BackingField `` |
| `` app.cHunterContext `` | `` <HunterStatus>k__BackingField `` → `` app.cHunterStatus `` | `` Private `` | `` /app.cHunterContext/fields/<HunterStatus>k__BackingField `` |
| `` app.cHunterContext `` | `` _IsUserControl `` → `` System.Boolean `` | `` Private `` | `` /app.cHunterContext/fields/_IsUserControl `` |
| `` app.cHunterCreateInfo `` | `` _WpID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.cHunterCreateInfo/fields/_WpID `` |
| `` app.cHunterEffect `` | `` _Controller `` → `` app.cEffectController `` | `` Private `` | `` /app.cHunterEffect/fields/_Controller `` |
| `` app.cHunterEffect `` | `` _OEM2 `` → `` via.effect.script.ObjectEffectManager2 `` | `` Private `` | `` /app.cHunterEffect/fields/_OEM2 `` |
| `` app.cHunterStatus `` | `` <IsNpc>k__BackingField `` → `` System.Boolean `` | `` Private `` | `` /app.cHunterStatus/fields/<IsNpc>k__BackingField `` |
| `` app.cPlayerManageControl `` | `` _PlayerInfo `` → `` app.cPlayerManageInfo `` | `` Private \| ExposeMember `` | `` /app.cPlayerManageControl/fields/_PlayerInfo `` |
| `` app.cPlayerManageInfo `` | `` <Character>k__BackingField `` → `` app.HunterCharacter `` | `` Private `` | `` /app.cPlayerManageInfo/fields/<Character>k__BackingField `` |
| `` app.cPlayerManageInfo `` | `` <Object>k__BackingField `` → `` via.GameObject `` | `` Private `` | `` /app.cPlayerManageInfo/fields/<Object>k__BackingField `` |
| `` app.cPlayerManageInfo `` | `` _IsRequestedDestroy `` → `` System.Boolean `` | `` Private `` | `` /app.cPlayerManageInfo/fields/_IsRequestedDestroy `` |
| `` app.mcHunterWeaponBuilder `` | `` _EquippedWeaponType `` → `` app.WeaponDef.TYPE `` | `` Private \| ExposeMember `` | `` /app.mcHunterWeaponBuilder/fields/_EquippedWeaponType `` |
| `` app.mcHunterWeaponBuilder `` | `` _SubWeapon `` → `` app.Weapon `` | `` Private \| ExposeMember `` | `` /app.mcHunterWeaponBuilder/fields/_SubWeapon `` |
| `` app.mcHunterWeaponBuilder `` | `` _Weapon `` → `` app.Weapon `` | `` Private \| ExposeMember `` | `` /app.mcHunterWeaponBuilder/fields/_Weapon `` |
| `` via.effect.script.EPVDataElement `` | `` StopTriggerId `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataElement/fields/StopTriggerId `` |
| `` via.effect.script.EPVDataElement `` | `` TriggerId `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataElement/fields/TriggerId `` |
| `` via.effect.script.EPVSoundParam `` | `` InvalidId `` → `` System.UInt32 `` = `` 4294967295 `` | `` Family \| Static \| Literal `` | `` /via.effect.script.EPVSoundParam/fields/InvalidId `` |
| `` via.effect.script.EffectID `` | `` ContainerID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EffectID/fields/ContainerID `` |
| `` via.effect.script.EffectID `` | `` DataContainerIndex `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EffectID/fields/DataContainerIndex `` |
| `` via.effect.script.EffectID `` | `` ElementID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EffectID/fields/ElementID `` |
| `` via.effect.script.EffectID `` | `` IsContainerIDOnly `` → `` System.Boolean `` | `` Private `` | `` /via.effect.script.EffectID/fields/IsContainerIDOnly `` |
| `` via.effect.script.EffectID `` | `` IsDataContainerIndexOnly `` → `` System.Boolean `` | `` Private `` | `` /via.effect.script.EffectID/fields/IsDataContainerIndexOnly `` |
| `` via.effect.script.EffectID `` | `` IsElementIDOnly `` → `` System.Boolean `` | `` Private `` | `` /via.effect.script.EffectID/fields/IsElementIDOnly `` |
| `` via.effect.script.EffectManager.RequestInfo `` | `` Data `` → `` via.effect.ProviderData `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/Data `` |
| `` via.effect.script.EffectManager.RequestParam `` | `` UniformScale `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestParam/fields/UniformScale `` |
| `` via.effect.script.ObjectEffectManagerBase `` | `` CreatedEffectDataList `` → `` System.Collections.Generic.List`1<via.effect.script.ObjectEffectManagerBase.CreatedEffectData> `` | `` Family `` | `` /via.effect.script.ObjectEffectManagerBase/fields/CreatedEffectDataList `` |
| `` via.effect.script.ObjectEffectManagerBase.CreatedEffectData `` | `` id `` → `` via.effect.script.EffectID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.ObjectEffectManagerBase.CreatedEffectData/fields/id `` |
| `` via.effect.script.ObjectEffectManagerBase.CreatedEffectData `` | `` list `` → `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer> `` | `` FamANDAssem \| Family `` | `` /via.effect.script.ObjectEffectManagerBase.CreatedEffectData/fields/list `` |
| `` via.effect.script.RequestEffectParam `` | `` _EffectId `` → `` via.effect.script.EffectID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectParam/fields/_EffectId `` |

### 本机枚举

| 名称 | 起始行 | 核对项数 |
|---|---:|---:|
| `` app.EffectID_Common.ELEMENT_ID `` | 24856 | 796 |
| `` app.EffectID_Common.ID `` | 172917 | 796 |
| `` app.EffectID_Hit.ELEMENT_ID `` | 10046 | 148 |
| `` app.EffectID_Hit.ID `` | 197301 | 148 |
| `` app.FieldDef.STAGE `` | 184321 | 19 |
| `` app.HitDef.ATTR `` | 181637 | 7 |
| `` app.WeaponDef.ATTR `` | 52869 | 10 |
| `` app.WeaponDef.TYPE `` | 29237 | 16 |
