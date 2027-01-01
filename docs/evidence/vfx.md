# 属性特效 · 导出原型与成员

共 115 个声明类型，234 条方法，302 个字段，18 个属性。方法中 95 条与其他声明共用地址，0 条没有有效入口。

从[候选清单](../selection/vfx.json)逐个精确查找并展开同名重载。同址数统计整个第三方 JSON 的 methods，含自身。即使只有一条，也要在本机排查桩函数、内联及实际调用情况。不把同址、抽象、零地址、未实例化泛型或未核准的引用参数直接用作全局 Hook。

所有原型按导出顺序列出参数类型。P1 起的补充信息只列原件非空的参数名、修饰和标志。无 params 键时按零参候选显示。字段默认值保留导出原数，枚举符号位见本机比对。属性读写器是裸名。各行末列均为相对 JSON 根的 RFC 6901 指针。

来源为第三方 build-data，解压后 SHA-256 为 `` a971d6954a6bfcabb69a076668888b7d2587596aa95bca94897bd3ff0d68a59f ``。实际导出者的 Build ID、REF 修订未确认。

## `` ace.GAElement`1<app.PlayerManager> ``

类型 `` /ace.GAElement`1<app.PlayerManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.PlayerManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.PlayerManager>/methods/get_Instance439060 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.PlayerManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.PlayerManager>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<app.PlayerManager>/properties/Instance `` |

## `` ace.GAElement`1<app.MasterFieldManager> ``

类型 `` /ace.GAElement`1<app.MasterFieldManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.MasterFieldManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.MasterFieldManager>/methods/get_Instance767829 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.MasterFieldManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.MasterFieldManager>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<app.MasterFieldManager>/properties/Instance `` |

## `` ace.GAElement`1<app.AppEffectManager> ``

类型 `` /ace.GAElement`1<app.AppEffectManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.AppEffectManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.AppEffectManager>/methods/get_Instance15805 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.AppEffectManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.AppEffectManager>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<app.AppEffectManager>/properties/Instance `` |

## `` app.PlayerManager ``

类型 `` /app.PlayerManager ``　父类 `` ace.GAElement`1<app.PlayerManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getMasterPlayer() `` → `` app.cPlayerManageInfo `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/getMasterPlayer446403 `` |
| `` getMasterPlayerInfo() `` → `` app.cPlayerManageInfo `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/getMasterPlayerInfo446404 `` |
| `` isUserControlPlayer(via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/isUserControlPlayer446402 `` |

## `` app.cPlayerManageInfo ``

类型 `` /app.cPlayerManageInfo ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_CharacterValid() `` → `` System.Boolean `` | 实例 · 同址 32 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_CharacterValid525424 `` |
| `` get_Character() `` → `` app.HunterCharacter `` | 实例 · 同址 2144 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_Character525427 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <Character>k__BackingField `` → `` app.HunterCharacter `` | `` Private `` | `` /app.cPlayerManageInfo/fields/<Character>k__BackingField `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Character `` | getter `` get_Character `` · setter `` set_Character `` | `` /app.cPlayerManageInfo/properties/Character `` |

## `` app.MasterFieldManager ``

类型 `` /app.MasterFieldManager ``　父类 `` ace.GAElement`1<app.MasterFieldManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_CurrentStage() `` → `` app.FieldDef.STAGE `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.MasterFieldManager/methods/get_CurrentStage771230 `` |

## `` app.FieldUtil ``

类型 `` /app.FieldUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isTrainingStage(app.FieldDef.STAGE) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FieldUtil/methods/isTrainingStage1185051 `` |

## `` app.PorterUtil ``

类型 `` /app.PorterUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isInTrainingArea() `` → `` System.Boolean `` | 静态 · 同址 3 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.PorterUtil/methods/isInTrainingArea1225124 `` |

## `` app.FieldDef.STAGE ``

类型 `` /app.FieldDef.STAGE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

## `` app.AppEffectManager ``

类型 `` /app.AppEffectManager ``　父类 `` ace.GAElement`1<app.AppEffectManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_EffectController() `` → `` app.cEffectController `` | 实例 · 同址 471 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.AppEffectManager/methods/get_EffectController27173 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _EffectController `` → `` app.cEffectController `` | `` Private `` | `` /app.AppEffectManager/fields/_EffectController `` |

## `` app.AppEffectManager.EffectEmitMask ``

类型 `` /app.AppEffectManager.EffectEmitMask ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DrawBlood `` → `` System.UInt32 `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.AppEffectManager.EffectEmitMask/fields/DrawBlood `` |
| `` MasterOnly `` → `` System.UInt32 `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.AppEffectManager.EffectEmitMask/fields/MasterOnly `` |
| `` LobbyReplicaCulling `` → `` System.UInt32 `` = `` 256 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.AppEffectManager.EffectEmitMask/fields/LobbyReplicaCulling `` |
| `` CV_Normal `` → `` System.UInt32 `` = `` 16 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.AppEffectManager.EffectEmitMask/fields/CV_Normal `` |

## `` app.HunterCharacter ``

类型 `` /app.HunterCharacter ``　父类 `` app.CharacterBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_IsUserControl() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_IsUserControl730692 `` |
| `` get_IsMaster() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_IsMaster730691 `` |
| `` get_HunterStatus() `` → `` app.cHunterStatus `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_HunterStatus730703 `` |
| `` get_WeaponType() `` → `` app.WeaponDef.TYPE `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_WeaponType730723 `` |
| `` get_WeaponID() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_WeaponID730725 `` |
| `` get_Weapon() `` → `` app.Weapon `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_Weapon730730 `` |
| `` get_SubWeapon() `` → `` app.Weapon `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_SubWeapon730732 `` |
| `` get_WeaponHandling() `` → `` app.cHunterWeaponHandlingBase `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_WeaponHandling730740 `` |
| `` get_HunterEffect() `` → `` app.cHunterEffect `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_HunterEffect730846 `` |
| `` evHit_AttackPostProcess(app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.HunterCharacter/methods/evHit_AttackPostProcess731165 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _HunterEffect `` → `` app.cHunterEffect `` | `` Private \| ExposeMember `` | `` /app.HunterCharacter/fields/_HunterEffect `` |

## `` app.CharacterBase ``

类型 `` /app.CharacterBase ``　父类 `` app.AppBehavior ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_BaseActionController() `` → `` ace.cActionController `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.CharacterBase/methods/get_BaseActionController728346 `` |
| `` get_SubActionController() `` → `` ace.cActionController `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.CharacterBase/methods/get_SubActionController728347 `` |

## `` app.AppBehavior ``

类型 `` /app.AppBehavior ``　父类 `` via.Behavior ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

## `` via.Behavior ``

类型 `` /via.Behavior ``　父类 `` via.Component ``　标志 `` Public \| BeforeFieldInit \| NativeType \| NativeCtor ``

## `` via.Component ``

类型 `` /via.Component ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeType \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_GameObject() `` → `` via.GameObject `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.Component/methods/get_GameObject1668 `` |

## `` via.GameObject ``

类型 `` /via.GameObject ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| NativeType \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Valid() `` → `` System.Boolean `` | 实例 · 同址 35 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.GameObject/methods/get_Valid756455 `` |

## `` ace.cActionController ``

类型 `` /ace.cActionController ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_CurrentActionID() `` → `` ace.ACTION_ID `` | 实例 · 同址 7 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.cActionController/methods/get_CurrentActionID246643 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _CurrentActionID `` → `` ace.ACTION_ID `` | `` Private `` | `` /ace.cActionController/fields/_CurrentActionID `` |

## `` ace.ACTION_ID ``

类型 `` /ace.ACTION_ID ``　父类 `` System.ValueType ``　标志 `` Public \| SequentialLayout \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Category() `` → `` System.Int32 `` | 实例 · 同址 1714 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.ACTION_ID/methods/get_Category34487 `` |
| `` get_Index() `` → `` System.Int32 `` | 实例 · 同址 804 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.ACTION_ID/methods/get_Index34488 `` |
| `` get_Valid() `` → `` System.Boolean `` | 实例 · 同址 3 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.ACTION_ID/methods/get_Valid34489 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Category `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /ace.ACTION_ID/fields/_Category `` |
| `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /ace.ACTION_ID/fields/_Index `` |

## `` app.Weapon ``

类型 `` /app.Weapon ``　父类 `` app.AppBehavior ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Hunter() `` → `` app.HunterCharacter `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig \| SpecialName `` | `` /app.Weapon/methods/get_Hunter551556 `` |
| `` get_IsUserControl() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.Weapon/methods/get_IsUserControl551558 `` |
| `` get_IsReserveWeapon() `` → `` System.Boolean `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.Weapon/methods/get_IsReserveWeapon551568 `` |
| `` get_IsSubWeapon() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.Weapon/methods/get_IsSubWeapon551567 `` |
| `` get_WpType() `` → `` app.WeaponDef.TYPE `` | 实例 · 同址 6 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.Weapon/methods/get_WpType551573 `` |
| `` evHit_AttackPostProcess(app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.Weapon/methods/evHit_AttackPostProcess551653 `` |
| `` evHit_ShellAttackPostProcess(app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.Weapon/methods/evHit_ShellAttackPostProcess551654 `` |

## `` app.cHunterStatus ``

类型 `` /app.cHunterStatus ``　父类 `` ace.cNonCycleTypeObject ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_AttackPower() `` → `` app.cHunterAttackPower `` | 实例 · 同址 3086 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_AttackPower494257 `` |
| `` get_IsNpc() `` → `` System.Boolean `` | 实例 · 同址 8 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_IsNpc494272 `` |
| `` get_IsUserControl() `` → `` System.Boolean `` | 实例 · 同址 7 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_IsUserControl494270 `` |

## `` app.cHunterAttackPower ``

类型 `` /app.cHunterAttackPower ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _WeaponAttrType `` → `` app.WeaponDef.ATTR `` | `` Private \| ExposeMember `` | `` /app.cHunterAttackPower/fields/_WeaponAttrType `` |

## `` app.WeaponDef ``

类型 `` /app.WeaponDef ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Attribute(app.WeaponDef.TYPE, System.Int32) `` → `` app.WeaponDef.ATTR `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.WeaponDef/methods/Attribute731677 `` |
| `` SubAttribute(app.WeaponDef.TYPE, System.Int32) `` → `` app.WeaponDef.ATTR `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.WeaponDef/methods/SubAttribute731679 `` |
| `` hitAttrToWpAttr(app.HitDef.ATTR) `` → `` app.WeaponDef.ATTR `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.WeaponDef/methods/hitAttrToWpAttr731721 `` |
| `` wpAttrToHitAttr(app.WeaponDef.ATTR) `` → `` app.HitDef.ATTR `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.WeaponDef/methods/wpAttrToHitAttr731720 `` |
| `` hitCondToWpAttr(app.HitDef.CONDITION) `` → `` app.WeaponDef.ATTR `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.WeaponDef/methods/hitCondToWpAttr731722 `` |

## `` app.WeaponDef.ATTR ``

类型 `` /app.WeaponDef.ATTR ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.WeaponDef.ATTR `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/NONE `` |
| `` FIRE `` → `` app.WeaponDef.ATTR `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/FIRE `` |
| `` WATER `` → `` app.WeaponDef.ATTR `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/WATER `` |
| `` ICE `` → `` app.WeaponDef.ATTR `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/ICE `` |
| `` ELEC `` → `` app.WeaponDef.ATTR `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/ELEC `` |
| `` DRAGON `` → `` app.WeaponDef.ATTR `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/DRAGON `` |
| `` POISON `` → `` app.WeaponDef.ATTR `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/POISON `` |
| `` PARALYSE `` → `` app.WeaponDef.ATTR `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/PARALYSE `` |
| `` SLEEP `` → `` app.WeaponDef.ATTR `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/SLEEP `` |
| `` BLAST `` → `` app.WeaponDef.ATTR `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.ATTR/fields/BLAST `` |

## `` app.WeaponDef.TYPE ``

类型 `` /app.WeaponDef.TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` LONG_SWORD `` → `` app.WeaponDef.TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/LONG_SWORD `` |
| `` SHORT_SWORD `` → `` app.WeaponDef.TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/SHORT_SWORD `` |
| `` TWIN_SWORD `` → `` app.WeaponDef.TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/TWIN_SWORD `` |
| `` TACHI `` → `` app.WeaponDef.TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/TACHI `` |
| `` HAMMER `` → `` app.WeaponDef.TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/HAMMER `` |
| `` WHISTLE `` → `` app.WeaponDef.TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/WHISTLE `` |
| `` LANCE `` → `` app.WeaponDef.TYPE `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/LANCE `` |
| `` GUN_LANCE `` → `` app.WeaponDef.TYPE `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/GUN_LANCE `` |
| `` SLASH_AXE `` → `` app.WeaponDef.TYPE `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/SLASH_AXE `` |
| `` CHARGE_AXE `` → `` app.WeaponDef.TYPE `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/CHARGE_AXE `` |
| `` ROD `` → `` app.WeaponDef.TYPE `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/ROD `` |
| `` BOW `` → `` app.WeaponDef.TYPE `` = `` 11 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/BOW `` |
| `` HEAVY_BOWGUN `` → `` app.WeaponDef.TYPE `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/HEAVY_BOWGUN `` |
| `` LIGHT_BOWGUN `` → `` app.WeaponDef.TYPE `` = `` 13 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.WeaponDef.TYPE/fields/LIGHT_BOWGUN `` |

## `` app.cEnemyStockDamage.mcEnemyHitMarkManager ``

类型 `` /app.cEnemyStockDamage.mcEnemyHitMarkManager ``　父类 `` ace.minicomponent.cOrderedActionBase ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` playHitMarkEffect(app.cEnemyStockDamage.cCalcDamage, app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cEnemyStockDamage.mcEnemyHitMarkManager/methods/playHitMarkEffect616518 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _EffectController `` → `` app.cEffectController `` | `` Private `` | `` /app.cEnemyStockDamage.mcEnemyHitMarkManager/fields/_EffectController `` |

## `` app.cEnemyStockDamage.mcAnimalHitMarkManager ``

类型 `` /app.cEnemyStockDamage.mcAnimalHitMarkManager ``　父类 `` ace.minicomponent.cOrderedActionBase ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` playHitMarkEffect(app.cEnemyStockDamage.cCalcDamage, app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cEnemyStockDamage.mcAnimalHitMarkManager/methods/playHitMarkEffect616523 `` |

## `` app.cEnemyStockDamage.cCalcDamage ``

类型 `` /app.cEnemyStockDamage.cCalcDamage ``　父类 `` System.Object ``　标志 `` Public \| NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Common `` → `` app.cEnemyStockDamage.cCalcDamageCommon `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyStockDamage.cCalcDamage/fields/Common `` |
| `` Element `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyStockDamage.cCalcDamage/fields/Element `` |
| `` Physical `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyStockDamage.cCalcDamage/fields/Physical `` |
| `` HitResponse `` → `` app.Hit.HIT_RESPONSE `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyStockDamage.cCalcDamage/fields/HitResponse `` |

## `` app.cEnemyStockDamage.cCalcDamageCommon ``

类型 `` /app.cEnemyStockDamage.cCalcDamageCommon ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Attacker `` → `` app.TARGET_ACCESS_KEY `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cEnemyStockDamage.cCalcDamageCommon/fields/Attacker `` |

## `` app.TARGET_ACCESS_KEY ``

类型 `` /app.TARGET_ACCESS_KEY ``　父类 `` System.ValueType ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Valid() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.TARGET_ACCESS_KEY/methods/get_Valid43370 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Category `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` | `` FamANDAssem \| Family \| InitOnly \| ExposeMember `` | `` /app.TARGET_ACCESS_KEY/fields/Category `` |
| `` UniqueIndex `` → `` System.Int32 `` | `` FamANDAssem \| Family \| InitOnly \| ExposeMember `` | `` /app.TARGET_ACCESS_KEY/fields/UniqueIndex `` |

## `` app.TARGET_ACCESS_KEY.CATEGORY ``

类型 `` /app.TARGET_ACCESS_KEY.CATEGORY ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PLAYER `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.TARGET_ACCESS_KEY.CATEGORY/fields/PLAYER `` |
| `` ENEMY `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.TARGET_ACCESS_KEY.CATEGORY/fields/ENEMY `` |
| `` OTOMO `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.TARGET_ACCESS_KEY.CATEGORY/fields/OTOMO `` |
| `` NPC `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.TARGET_ACCESS_KEY.CATEGORY/fields/NPC `` |
| `` PORTER `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.TARGET_ACCESS_KEY.CATEGORY/fields/PORTER `` |
| `` GIMMICK `` → `` app.TARGET_ACCESS_KEY.CATEGORY `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.TARGET_ACCESS_KEY.CATEGORY/fields/GIMMICK `` |

## `` app.TargetAccessKeyUtil ``

类型 `` /app.TargetAccessKeyUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getHunterCharacter(app.TARGET_ACCESS_KEY) `` → `` app.HunterCharacter `` | 静态 · 同址 1 · P1 `` ByRef `` · `` In `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.TargetAccessKeyUtil/methods/getHunterCharacter1226830 `` |
| `` getGameObject(app.TARGET_ACCESS_KEY) `` → `` via.GameObject `` | 静态 · 同址 1 · P1 `` ByRef `` · `` In `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.TargetAccessKeyUtil/methods/getGameObject1226814 `` |

## `` app.HitInfo ``

类型 `` /app.HitInfo ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getActualAttackOwner() `` → `` via.GameObject `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.HitInfo/methods/getActualAttackOwner248037 `` |
| `` get_AttackOwner() `` → `` via.GameObject `` | 实例 · 同址 366 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_AttackOwner247995 `` |
| `` get_AttackObj() `` → `` via.GameObject `` | 实例 · 同址 308 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_AttackObj247999 `` |
| `` get_DamageOwner() `` → `` via.GameObject `` | 实例 · 同址 339 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_DamageOwner247997 `` |
| `` get_AttackData() `` → `` app.cAttackParamBase `` | 实例 · 同址 130 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_AttackData248019 `` |
| `` get_HitID() `` → `` System.Int32 `` | 实例 · 同址 20 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_HitID248027 `` |
| `` get_MultiHitCount() `` → `` System.Int32 `` | 实例 · 同址 29 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HitInfo/methods/get_MultiHitCount248029 `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` AttackOwner `` | getter `` get_AttackOwner `` · setter `` set_AttackOwner `` | `` /app.HitInfo/properties/AttackOwner `` |
| `` AttackData `` | getter `` get_AttackData `` · setter `` set_AttackData `` | `` /app.HitInfo/properties/AttackData `` |
| `` DamageOwner `` | getter `` get_DamageOwner `` · setter `` set_DamageOwner `` | `` /app.HitInfo/properties/DamageOwner `` |
| `` HitID `` | getter `` get_HitID `` · setter `` set_HitID `` | `` /app.HitInfo/properties/HitID `` |

## `` app.cAttackParamBase ``

类型 `` /app.cAttackParamBase ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _AttackAttr `` → `` app.HitDef.ATTR `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamBase/fields/_AttackAttr `` |
| `` _AttackCond `` → `` app.HitDef.CONDITION `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamBase/fields/_AttackCond `` |
| `` _AttrValue `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamBase/fields/_AttrValue `` |

## `` app.cAttackParamPl ``

类型 `` /app.cAttackParamPl ``　父类 `` app.cAttackParamBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _WeaponType `` → `` app.WeaponDef.TYPE `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_WeaponType `` |
| `` _IsReserveShellHit `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_IsReserveShellHit `` |
| `` _HitEffectType `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_HitEffectType `` |
| `` _HitEffectOverwriteConnectID `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_HitEffectOverwriteConnectID `` |
| `` _DisableHitEffect `` → `` ace.Bitset`1<app.HitDef.HIT_EFFECT_DISABLE_TYPE> `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cAttackParamPl/fields/_DisableHitEffect `` |

## `` app.HitDef.ATTR ``

类型 `` /app.HitDef.ATTR ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.HitDef.ATTR `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/NONE `` |
| `` FIRE `` → `` app.HitDef.ATTR `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/FIRE `` |
| `` WATER `` → `` app.HitDef.ATTR `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/WATER `` |
| `` ELEC `` → `` app.HitDef.ATTR `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/ELEC `` |
| `` ICE `` → `` app.HitDef.ATTR `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/ICE `` |
| `` DRAGON `` → `` app.HitDef.ATTR `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/DRAGON `` |
| `` MAX `` → `` app.HitDef.ATTR `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.ATTR/fields/MAX `` |

## `` app.HitDef.CONDITION ``

类型 `` /app.HitDef.CONDITION ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.HitDef.CONDITION `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.CONDITION/fields/NONE `` |
| `` POISON `` → `` app.HitDef.CONDITION `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.CONDITION/fields/POISON `` |
| `` PARALYSE `` → `` app.HitDef.CONDITION `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.CONDITION/fields/PARALYSE `` |
| `` SLEEP `` → `` app.HitDef.CONDITION `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.CONDITION/fields/SLEEP `` |
| `` BLAST `` → `` app.HitDef.CONDITION `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.CONDITION/fields/BLAST `` |

## `` app.HitDef.HIT_EFFECT_TYPE_PL ``

类型 `` /app.HitDef.HIT_EFFECT_TYPE_PL ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/NONE `` |
| `` SLASH `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/SLASH `` |
| `` BLOW `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/BLOW `` |
| `` STAB `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/STAB `` |
| `` SHOT `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/SHOT `` |
| `` ARROW `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/ARROW `` |
| `` ARROW_KYOKUSYA `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/ARROW_KYOKUSYA `` |
| `` EXPLOSION `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/EXPLOSION `` |
| `` GUNLANCE_SHOT `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/GUNLANCE_SHOT `` |
| `` PARRY `` → `` app.HitDef.HIT_EFFECT_TYPE_PL `` = `` 18 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_TYPE_PL/fields/PARRY `` |

## `` app.HitDef.HIT_EFFECT_DISABLE_TYPE ``

类型 `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PHYSICAL `` → `` app.HitDef.HIT_EFFECT_DISABLE_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE/fields/PHYSICAL `` |
| `` ELEMENT `` → `` app.HitDef.HIT_EFFECT_DISABLE_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE/fields/ELEMENT `` |
| `` CONDITION `` → `` app.HitDef.HIT_EFFECT_DISABLE_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE/fields/CONDITION `` |
| `` MAIN_WP_HIT `` → `` app.HitDef.HIT_EFFECT_DISABLE_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE/fields/MAIN_WP_HIT `` |
| `` SUB_WP_HIT `` → `` app.HitDef.HIT_EFFECT_DISABLE_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE/fields/SUB_WP_HIT `` |
| `` WP10_INSECT `` → `` app.HitDef.HIT_EFFECT_DISABLE_TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.HitDef.HIT_EFFECT_DISABLE_TYPE/fields/WP10_INSECT `` |

## `` app.Hit.HIT_RESPONSE ``

类型 `` /app.Hit.HIT_RESPONSE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` LOW `` → `` app.Hit.HIT_RESPONSE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.HIT_RESPONSE/fields/LOW `` |
| `` MIDDLE `` → `` app.Hit.HIT_RESPONSE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.HIT_RESPONSE/fields/MIDDLE `` |
| `` HIGH `` → `` app.Hit.HIT_RESPONSE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.HIT_RESPONSE/fields/HIGH `` |
| `` RECOIL `` → `` app.Hit.HIT_RESPONSE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.HIT_RESPONSE/fields/RECOIL `` |

## `` app.Hit.CRITICAL_TYPE ``

类型 `` /app.Hit.CRITICAL_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` NONE `` → `` app.Hit.CRITICAL_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.CRITICAL_TYPE/fields/NONE `` |
| `` CRITICAL `` → `` app.Hit.CRITICAL_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.CRITICAL_TYPE/fields/CRITICAL `` |
| `` NEGATIVE `` → `` app.Hit.CRITICAL_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Hit.CRITICAL_TYPE/fields/NEGATIVE `` |

## `` app.EnemyDef.CONDITION ``

类型 `` /app.EnemyDef.CONDITION ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` POISON `` → `` app.EnemyDef.CONDITION `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.CONDITION/fields/POISON `` |
| `` PARALYSE `` → `` app.EnemyDef.CONDITION `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.CONDITION/fields/PARALYSE `` |
| `` SLEEP `` → `` app.EnemyDef.CONDITION `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.CONDITION/fields/SLEEP `` |
| `` BLAST `` → `` app.EnemyDef.CONDITION `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.CONDITION/fields/BLAST `` |
| `` STUN `` → `` app.EnemyDef.CONDITION `` = `` 15 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EnemyDef.CONDITION/fields/STUN `` |

## `` app.EnemyDef.Effect ``

类型 `` /app.EnemyDef.Effect ``　父类 `` System.Object ``　标志 `` NestedPublic \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getHitEffectID(app.HitDef.HIT_EFFECT_TYPE_PL, app.Hit.HIT_RESPONSE) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectID1106627 `` |
| `` getHitEffectID(app.HitDef.HIT_EFFECT_TYPE_PL, app.Hit.CRITICAL_TYPE) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectID1106628 `` |
| `` getHitEffectID(app.HitDef.HIT_EFFECT_TYPE_PL, app.HitDef.ATTR, System.Boolean) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectID1106629 `` |
| `` getHitEffectID(app.HitDef.HIT_EFFECT_TYPE_PL, app.EnemyDef.CONDITION) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectID1106630 `` |
| `` getHitEffectIDPoint(app.HitDef.HIT_EFFECT_TYPE_PL) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectIDPoint1106631 `` |
| `` getHitEffectIDLegendaryScar(app.HitDef.HIT_EFFECT_TYPE_PL) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectIDLegendaryScar1106632 `` |
| `` getHitEffectIDSkillRyukiExplosion(app.HitDef.HIT_EFFECT_TYPE_PL) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectIDSkillRyukiExplosion1106634 `` |
| `` getHitEffectIDSkillScorching(app.HitDef.HIT_EFFECT_TYPE_PL) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EnemyDef.Effect/methods/getHitEffectIDSkillScorching1106633 `` |

## `` app.EffectID_Hit ``

类型 `` /app.EffectID_Hit ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getTypeID(app.EffectID_Hit.ID) `` → `` app.EffectID_Hit.TYPE_ID `` | 静态 · 同址 3 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getTypeID16366 `` |
| `` getCategoryID(app.EffectID_Hit.ID) `` → `` app.EffectID_Hit.CATEGORY_ID `` | 静态 · 同址 3 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getCategoryID16367 `` |
| `` getElementID(app.EffectID_Hit.ID) `` → `` app.EffectID_Hit.ELEMENT_ID `` | 静态 · 同址 7 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getElementID16368 `` |
| `` getID(app.EffectID_Hit.TYPE_ID_Fixed, app.EffectID_Hit.CATEGORY_ID_Fixed, app.EffectID_Hit.ELEMENT_ID_Fixed) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 2 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getID16369 `` |
| `` getID(app.EffectID_Hit.TYPE_ID, app.EffectID_Hit.CATEGORY_ID, app.EffectID_Hit.ELEMENT_ID) `` → `` app.EffectID_Hit.ID `` | 静态 · 同址 3 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getID16370 `` |
| `` getID(app.EffectID_Hit.TYPE_ID) `` → `` app.EffectID_Hit.TYPE_ID_Fixed `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getID16371 `` |
| `` getID(app.EffectID_Hit.CATEGORY_ID) `` → `` app.EffectID_Hit.CATEGORY_ID_Fixed `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getID16373 `` |
| `` getID(app.EffectID_Hit.ELEMENT_ID) `` → `` app.EffectID_Hit.ELEMENT_ID_Fixed `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Hit/methods/getID16375 `` |

## `` app.EffectID_Hit.TYPE_ID ``

类型 `` /app.EffectID_Hit.TYPE_ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL `` → `` app.EffectID_Hit.TYPE_ID `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.TYPE_ID/fields/PL `` |
| `` EM `` → `` app.EffectID_Hit.TYPE_ID `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.TYPE_ID/fields/EM `` |

## `` app.EffectID_Hit.CATEGORY_ID ``

类型 `` /app.EffectID_Hit.CATEGORY_ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL_SLASH `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/PL_SLASH `` |
| `` PL_BLOW `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/PL_BLOW `` |
| `` PL_STAB `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/PL_STAB `` |
| `` PL_SHOT `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/PL_SHOT `` |
| `` PL_ARROW `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/PL_ARROW `` |
| `` PL_PARRY `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/PL_PARRY `` |
| `` EM_COMMON `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/EM_COMMON `` |
| `` EM_EX `` → `` app.EffectID_Hit.CATEGORY_ID `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.CATEGORY_ID/fields/EM_EX `` |

## `` app.EffectID_Hit.ELEMENT_ID ``

类型 `` /app.EffectID_Hit.ELEMENT_ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL_SLASH_FIRE `` → `` app.EffectID_Hit.ELEMENT_ID `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ELEMENT_ID/fields/PL_SLASH_FIRE `` |

## `` app.EffectID_Hit.ELEMENT_ID_Fixed ``

类型 `` /app.EffectID_Hit.ELEMENT_ID_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL_SLASH_FIRE `` → `` app.EffectID_Hit.ELEMENT_ID_Fixed `` = `` 839826011 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ELEMENT_ID_Fixed/fields/PL_SLASH_FIRE `` |

## `` app.EffectID_Hit.ID ``

类型 `` /app.EffectID_Hit.ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL_SLASH_FIRE `` → `` app.EffectID_Hit.ID `` = `` 16842759 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_FIRE `` |
| `` PL_SLASH_WATER `` → `` app.EffectID_Hit.ID `` = `` 16842760 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_WATER `` |
| `` PL_SLASH_ICE `` → `` app.EffectID_Hit.ID `` = `` 16842761 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_ICE `` |
| `` PL_SLASH_ELEC `` → `` app.EffectID_Hit.ID `` = `` 16842762 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_ELEC `` |
| `` PL_SLASH_DRAGON `` → `` app.EffectID_Hit.ID `` = `` 16842763 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_DRAGON `` |
| `` PL_BLOW_FIRE `` → `` app.EffectID_Hit.ID `` = `` 16908319 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_BLOW_FIRE `` |
| `` PL_BLOW_WATER `` → `` app.EffectID_Hit.ID `` = `` 16908320 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_BLOW_WATER `` |
| `` PL_BLOW_ICE `` → `` app.EffectID_Hit.ID `` = `` 16908321 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_BLOW_ICE `` |
| `` PL_BLOW_ELEC `` → `` app.EffectID_Hit.ID `` = `` 16908322 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_BLOW_ELEC `` |
| `` PL_BLOW_DRAGON `` → `` app.EffectID_Hit.ID `` = `` 16908323 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_BLOW_DRAGON `` |
| `` PL_STAB_FIRE `` → `` app.EffectID_Hit.ID `` = `` 16973879 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_STAB_FIRE `` |
| `` PL_STAB_WATER `` → `` app.EffectID_Hit.ID `` = `` 16973880 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_STAB_WATER `` |
| `` PL_STAB_ICE `` → `` app.EffectID_Hit.ID `` = `` 16973881 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_STAB_ICE `` |
| `` PL_STAB_ELEC `` → `` app.EffectID_Hit.ID `` = `` 16973882 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_STAB_ELEC `` |
| `` PL_STAB_DRAGON `` → `` app.EffectID_Hit.ID `` = `` 16973883 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_STAB_DRAGON `` |
| `` PL_SHOT_FIRE `` → `` app.EffectID_Hit.ID `` = `` 17039439 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SHOT_FIRE `` |
| `` PL_SHOT_WATER `` → `` app.EffectID_Hit.ID `` = `` 17039440 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SHOT_WATER `` |
| `` PL_SHOT_ICE `` → `` app.EffectID_Hit.ID `` = `` 17039441 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SHOT_ICE `` |
| `` PL_SHOT_ELEC `` → `` app.EffectID_Hit.ID `` = `` 17039442 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SHOT_ELEC `` |
| `` PL_SHOT_DRAGON `` → `` app.EffectID_Hit.ID `` = `` 17039443 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SHOT_DRAGON `` |
| `` PL_ARROW_FIRE `` → `` app.EffectID_Hit.ID `` = `` 17104999 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_ARROW_FIRE `` |
| `` PL_ARROW_WATER `` → `` app.EffectID_Hit.ID `` = `` 17105000 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_ARROW_WATER `` |
| `` PL_ARROW_ICE `` → `` app.EffectID_Hit.ID `` = `` 17105001 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_ARROW_ICE `` |
| `` PL_ARROW_ELEC `` → `` app.EffectID_Hit.ID `` = `` 17105002 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_ARROW_ELEC `` |
| `` PL_ARROW_DRAGON `` → `` app.EffectID_Hit.ID `` = `` 17105003 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_ARROW_DRAGON `` |
| `` PL_PARRY_FIRE `` → `` app.EffectID_Hit.ID `` = `` 17170559 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_PARRY_FIRE `` |
| `` PL_PARRY_WATER `` → `` app.EffectID_Hit.ID `` = `` 17170560 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_PARRY_WATER `` |
| `` PL_PARRY_ICE `` → `` app.EffectID_Hit.ID `` = `` 17170561 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_PARRY_ICE `` |
| `` PL_PARRY_ELEC `` → `` app.EffectID_Hit.ID `` = `` 17170562 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_PARRY_ELEC `` |
| `` PL_PARRY_DRAGON `` → `` app.EffectID_Hit.ID `` = `` 17170563 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_PARRY_DRAGON `` |
| `` PL_SLASH_KAN `` → `` app.EffectID_Hit.ID `` = `` 16842753 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_KAN `` |
| `` PL_SLASH_CRITICAL `` → `` app.EffectID_Hit.ID `` = `` 16842757 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_CRITICAL `` |
| `` PL_SLASH_NON_ATTR `` → `` app.EffectID_Hit.ID `` = `` 16842770 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_NON_ATTR `` |
| `` PL_SLASH_POINT `` → `` app.EffectID_Hit.ID `` = `` 16842771 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_POINT `` |
| `` PL_SLASH_POISON `` → `` app.EffectID_Hit.ID `` = `` 16842764 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_POISON `` |
| `` PL_SLASH_PARALYSE `` → `` app.EffectID_Hit.ID `` = `` 16842765 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_PARALYSE `` |
| `` PL_SLASH_SLEEP `` → `` app.EffectID_Hit.ID `` = `` 16842766 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_SLEEP `` |
| `` PL_SLASH_BLAST `` → `` app.EffectID_Hit.ID `` = `` 16842767 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Hit.ID/fields/PL_SLASH_BLAST `` |

## `` app.cEffectController ``

类型 `` /app.cEffectController ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffect18711 `` |
| `` playEffect(app.EffectID_Damage.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffect18718 `` |
| `` playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffect18728 `` |
| `` playEffect(System.UInt32, app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffect18732 `` |
| `` playEffectCore(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.cEffectController/methods/playEffectCore18713 `` |
| `` playEffectCore(app.EffectID_Damage.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.cEffectController/methods/playEffectCore18720 `` |
| `` playEffectCore(System.UInt32, app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.cEffectController/methods/playEffectCore18736 `` |
| `` playEffectRefResident(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectRefResident18712 `` |
| `` playEffectRefResident(app.EffectID_Damage.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectRefResident18719 `` |
| `` playEffectRefResident(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectRefResident18730 `` |
| `` playEffectRefResident(System.UInt32, app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectRefResident18734 `` |
| `` playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectLoop18729 `` |
| `` playEffectLoop(System.UInt32, app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectLoop18733 `` |
| `` playEffectLoopCore(System.UInt32, app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.cEffectController/methods/playEffectLoopCore18737 `` |
| `` playEffectLoopRefResident(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectLoopRefResident18731 `` |
| `` playEffectLoopRefResident(System.UInt32, app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/playEffectLoopRefResident18735 `` |
| `` updateEffect(via.effect.script.CreatedEffectContainer, app.EffectID_Hit.ID, app.cEffectOverwriteParams, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/updateEffect18714 `` |
| `` updateEffect(System.UInt32, via.effect.script.CreatedEffectContainer, app.EffectID_Hit.ID, app.cEffectOverwriteParams, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/updateEffect18715 `` |
| `` updateEffect(via.effect.script.CreatedEffectContainer, app.EffectID_Damage.ID, app.cEffectOverwriteParams, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/updateEffect18721 `` |
| `` updateEffect(System.UInt32, via.effect.script.CreatedEffectContainer, app.EffectID_Damage.ID, app.cEffectOverwriteParams, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/updateEffect18722 `` |
| `` updateEffect(via.effect.script.CreatedEffectContainer, app.EffectID_Common.ID, app.cEffectOverwriteParams, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/updateEffect18738 `` |
| `` updateEffect(System.UInt32, via.effect.script.CreatedEffectContainer, app.EffectID_Common.ID, app.cEffectOverwriteParams, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEffectController/methods/updateEffect18739 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Owner `` → `` via.GameObject `` | `` Private `` | `` /app.cEffectController/fields/_Owner `` |
| `` _HitEffect `` → `` app.EPVExpertHit `` | `` Private `` | `` /app.cEffectController/fields/_HitEffect `` |
| `` _CommonEffect `` → `` app.EPVExpertCommon `` | `` Private `` | `` /app.cEffectController/fields/_CommonEffect `` |

## `` app.cEffectOverwriteParams ``

类型 `` /app.cEffectOverwriteParams ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Scale() `` → `` System.Single `` | 实例 · 同址 104 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_Scale16696 `` |
| `` set_Scale(System.Single) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/set_Scale16697 `` |
| `` get_IsUpdateScale() `` → `` System.Boolean `` | 实例 · 同址 4 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_IsUpdateScale16694 `` |
| `` set_IsUpdateScale(System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/set_IsUpdateScale16695 `` |
| `` get_DisableMain() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_DisableMain16716 `` |
| `` get_DisableSub() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_DisableSub16718 `` |
| `` set_DisableSub(System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/set_DisableSub16719 `` |
| `` get_IsMaster() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_IsMaster16722 `` |
| `` get_ConnectID() `` → `` System.Int32 `` | 实例 · 同址 171 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_ConnectID16710 `` |
| `` get_FollowParent() `` → `` via.GameObject `` | 实例 · 同址 648 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cEffectOverwriteParams/methods/get_FollowParent16698 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Scale `` → `` System.Single `` | `` Private `` | `` /app.cEffectOverwriteParams/fields/_Scale `` |
| `` _BitFlag `` → `` ace.BIT_FLAG `` | `` Private `` | `` /app.cEffectOverwriteParams/fields/_BitFlag `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Scale `` | getter `` get_Scale `` · setter `` set_Scale `` | `` /app.cEffectOverwriteParams/properties/Scale `` |
| `` IsUpdateScale `` | getter `` get_IsUpdateScale `` · setter `` set_IsUpdateScale `` | `` /app.cEffectOverwriteParams/properties/IsUpdateScale `` |
| `` DisableMain `` | getter `` get_DisableMain `` · setter `` set_DisableMain `` | `` /app.cEffectOverwriteParams/properties/DisableMain `` |
| `` DisableSub `` | getter `` get_DisableSub `` · setter `` set_DisableSub `` | `` /app.cEffectOverwriteParams/properties/DisableSub `` |
| `` IsMaster `` | getter `` get_IsMaster `` · setter `` set_IsMaster `` | `` /app.cEffectOverwriteParams/properties/IsMaster `` |
| `` ConnectID `` | getter `` get_ConnectID `` · setter `` set_ConnectID `` | `` /app.cEffectOverwriteParams/properties/ConnectID `` |
| `` FollowParent `` | getter `` get_FollowParent `` · setter `` set_FollowParent `` | `` /app.cEffectOverwriteParams/properties/FollowParent `` |

## `` app.EPVExpertHit ``

类型 `` /app.EPVExpertHit ``　父类 `` app.EPVExpertHitBase`1<app.EPVExpertHitData> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertHit/methods/playEffect16748 `` |
| `` getPlayElements(app.EffectID_Hit.ID, System.Collections.Generic.List`1<app.EPVExpertHitData.Element>, app.cEffectOverwriteParams) `` → `` System.Boolean `` | 实例 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` Private \| HideBySig `` | `` /app.EPVExpertHit/methods/getPlayElements16746 `` |
| `` makeRequsetParams(via.GameObject, app.cEffectOverwriteParams, via.GameObject, via.GameObject, System.Int32, System.Boolean) `` → `` app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData> `` | 实例 · 同址 1 · P5 `` ByRef `` · `` Out ``，P6 `` ByRef `` · `` Out `` · `` Private \| HideBySig `` | `` /app.EPVExpertHit/methods/makeRequsetParams16747 `` |
| `` getRequestInfo(System.Collections.Generic.List`1<app.EPVExpertHitData.Element>, app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>, app.EPVExpertHit.ExRangeTrack_HitEffect, app.EPVExpertHit.ExRangeTrack_HitEffectSub) `` → `` System.Collections.Generic.IEnumerable`1<via.effect.script.EffectManager.RequestInfo> `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.EPVExpertHit/methods/getRequestInfo16749 `` |
| `` updateParam(via.effect.script.CreatedEffectContainer, app.EffectID_Hit.ID, app.cEffectOverwriteParams) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertHit/methods/updateParam16750 `` |
| `` applayOverwriteParams(via.effect.script.CreatedEffectContainer, System.Collections.Generic.List`1<app.EPVExpertHitData.Element>, app.cEffectOverwriteParams) `` → `` System.Void `` | 实例 · 同址 2 · `` Private \| HideBySig `` | `` /app.EPVExpertHit/methods/applayOverwriteParams16751 `` |

## `` app.EPVExpertHit.ExRangeTrack_HitEffectBase ``

类型 `` /app.EPVExpertHit.ExRangeTrack_HitEffectBase ``　父类 `` app.cEffectMotionTrack ``　标志 `` NestedFamily \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` updateRequsetParams(app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertHit.ExRangeTrack_HitEffectBase/methods/updateRequsetParams16742 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Scale `` → `` System.Single `` | `` Family \| ExposeMember `` | `` /app.EPVExpertHit.ExRangeTrack_HitEffectBase/fields/Scale `` |
| `` ScaleRandom `` → `` System.Single `` | `` Family \| ExposeMember `` | `` /app.EPVExpertHit.ExRangeTrack_HitEffectBase/fields/ScaleRandom `` |

## `` app.EPVExpertHit.ExRangeTrack_HitEffect ``

类型 `` /app.EPVExpertHit.ExRangeTrack_HitEffect ``　父类 `` app.EPVExpertHit.ExRangeTrack_HitEffectBase ``　标志 `` NestedFamily \| BeforeFieldInit \| NativeCtor ``

## `` app.EPVExpertHit.ExRangeTrack_HitEffectSub ``

类型 `` /app.EPVExpertHit.ExRangeTrack_HitEffectSub ``　父类 `` app.EPVExpertHit.ExRangeTrack_HitEffectBase ``　标志 `` NestedFamily \| BeforeFieldInit \| NativeCtor ``

## `` app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData> ``

类型 `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData> ``　父类 `` System.Object ``　标志 `` NestedFamily \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Owner `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/Owner `` |
| `` FollowParent `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/FollowParent `` |
| `` FollowJoint `` → `` System.String `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/FollowJoint `` |
| `` ConnectID `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/ConnectID `` |
| `` DisableMain `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/DisableMain `` |
| `` DisableSub `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/DisableSub `` |
| `` Scale `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>/fields/Scale `` |

## `` app.EPVExpertHitBase`1<app.EPVExpertHitData> ``

类型 `` /app.EPVExpertHitBase`1<app.EPVExpertHitData> ``　父类 `` via.effect.script.EPVExpert`1<app.EPVExpertHitData> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setupRequestInfo(via.effect.script.EffectManager.RequestInfo, app.EPVExpertDataElement, app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData>) `` → `` System.Void `` | 实例 · 同址 2 · P1 `` ByRef `` · `` Family \| HideBySig `` | `` /app.EPVExpertHitBase`1<app.EPVExpertHitData>/methods/setupRequestInfo16645 `` |

## `` app.EPVExpertHitBase`1<app.EPVExpertDamageData> ``

类型 `` /app.EPVExpertHitBase`1<app.EPVExpertDamageData> ``　父类 `` via.effect.script.EPVExpert`1<app.EPVExpertDamageData> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setupRequestInfo(via.effect.script.EffectManager.RequestInfo, app.EPVExpertDataElement, app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertDamageData>) `` → `` System.Void `` | 实例 · 同址 2 · P1 `` ByRef `` · `` Family \| HideBySig `` | `` /app.EPVExpertHitBase`1<app.EPVExpertDamageData>/methods/setupRequestInfo17005 `` |

## `` app.EPVExpertDamage ``

类型 `` /app.EPVExpertDamage ``　父类 `` app.EPVExpertHitBase`1<app.EPVExpertDamageData> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` applayOverwriteParams(via.effect.script.CreatedEffectContainer, System.Collections.Generic.List`1<app.EPVExpertDamageData.Element>, app.cEffectOverwriteParams) `` → `` System.Void `` | 实例 · 同址 2 · `` Private \| HideBySig `` | `` /app.EPVExpertDamage/methods/applayOverwriteParams17012 `` |

## `` app.EPVExpertHit.<getRequestInfo>d__8 ``

类型 `` /app.EPVExpertHit.<getRequestInfo>d__8 ``　父类 `` System.Object ``　标志 `` Public \| NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MoveNext() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/methods/MoveNext1183660 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <>2__current `` → `` via.effect.script.EffectManager.RequestInfo `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/<>2__current `` |
| `` elements `` → `` System.Collections.Generic.List`1<app.EPVExpertHitData.Element> `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/elements `` |
| `` param `` → `` app.EPVExpertHitBase`1.cRequsetParams<app.EPVExpertHitData> `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/param `` |
| `` rangeTrack_HitEffect `` → `` app.EPVExpertHit.ExRangeTrack_HitEffect `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/rangeTrack_HitEffect `` |
| `` rangeTrack_HitEffectSub `` → `` app.EPVExpertHit.ExRangeTrack_HitEffectSub `` | `` Private `` | `` /app.EPVExpertHit.<getRequestInfo>d__8/fields/rangeTrack_HitEffectSub `` |

## `` app.EPVExpertHitData ``

类型 `` /app.EPVExpertHitData ``　父类 `` via.effect.script.EPVData`1<app.EPVExpertHitData.Element> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_TypeID() `` → `` app.EffectID_Hit.TYPE_ID `` | 实例 · 同址 99 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertHitData/methods/get_TypeID16499 `` |
| `` get_CategoryID() `` → `` app.EffectID_Hit.CATEGORY_ID `` | 实例 · 同址 72 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertHitData/methods/get_CategoryID16500 `` |

## `` app.EPVExpertHitData.Element ``

类型 `` /app.EPVExpertHitData.Element ``　父类 `` app.EPVExpertDataElement ``　标志 `` NestedPublic \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_ElementID() `` → `` app.EffectID_Hit.ELEMENT_ID `` | 实例 · 同址 19 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertHitData.Element/methods/get_ElementID16379 `` |
| `` get_Sub() `` → `` System.Boolean `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertHitData.Element/methods/get_Sub16382 `` |
| `` get_ConnectPlayID() `` → `` System.Int32 `` | 实例 · 同址 15 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertHitData.Element/methods/get_ConnectPlayID16381 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Sub `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.EPVExpertHitData.Element/fields/_Sub `` |
| `` _ElementID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.EPVExpertHitData.Element/fields/_ElementID `` |
| `` ConnectID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.EPVExpertHitData.Element/fields/ConnectID `` |
| `` ElementID_Fixed `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.EPVExpertHitData.Element/fields/ElementID_Fixed `` |

## `` app.EPVExpertDataElement ``

类型 `` /app.EPVExpertDataElement ``　父类 `` via.effect.script.EPVStandardData.Element ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_GroupNames() `` → `` System.Collections.Generic.List`1<System.String> `` | 实例 · 同址 69 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertDataElement/methods/get_GroupNames16362 `` |

## `` app.mcShellCallEffect ``

类型 `` /app.mcShellCallEffect ``　父类 `` ace.mcShellCallEffectBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` callShellHitMarkEffect(app.HitInfo, via.vec3, via.Quaternion) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.mcShellCallEffect/methods/callShellHitMarkEffect264629 `` |

## `` app.mcShellPlGun ``

类型 `` /app.mcShellPlGun ``　父类 `` ace.mcShellBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` callHitMarkEffect(app.HitInfo, System.Nullable`1<via.vec3>, System.Nullable`1<via.Quaternion>) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.mcShellPlGun/methods/callHitMarkEffect265362 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _IsUserControl `` → `` System.Boolean `` | `` Family `` | `` /app.mcShellPlGun/fields/_IsUserControl `` |

## `` app.mcShellPlWp11Arrow ``

类型 `` /app.mcShellPlWp11Arrow ``　父类 `` ace.mcShellBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` callHitMarkEffect(app.HitInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.mcShellPlWp11Arrow/methods/callHitMarkEffect552271 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _HunterEffect `` → `` app.cHunterEffect `` | `` Private `` | `` /app.mcShellPlWp11Arrow/fields/_HunterEffect `` |

## `` app.cHunterEffect ``

类型 `` /app.cHunterEffect ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_HunterCharacter() `` → `` app.HunterCharacter `` | 实例 · 同址 2144 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterEffect/methods/get_HunterCharacter286875 `` |
| `` playWpEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterEffect/methods/playWpEffect286899 `` |
| `` playWpEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 2 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterEffect/methods/playWpEffectLoop286901 `` |
| `` playArrowEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 2 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterEffect/methods/playArrowEffectLoop286907 `` |
| `` playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.cHunterEffect/methods/playEffect286895 `` |
| `` playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 2 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.cHunterEffect/methods/playEffectLoop286896 `` |
| `` playEffectLoop_Force(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 2 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterEffect/methods/playEffectLoop_Force286909 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Controller `` → `` app.cEffectController `` | `` Private `` | `` /app.cHunterEffect/fields/_Controller `` |
| `` _OEM2 `` → `` via.effect.script.ObjectEffectManager2 `` | `` Private `` | `` /app.cHunterEffect/fields/_OEM2 `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` HunterCharacter `` | getter `` get_HunterCharacter `` · setter `` set_HunterCharacter `` | `` /app.cHunterEffect/properties/HunterCharacter `` |

## `` app.cHunterWeaponHandlingBase ``

类型 `` /app.cHunterWeaponHandlingBase ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Hunter() `` → `` app.HunterCharacter `` | 实例 · 同址 98 · 未导出 params，需核对零参 · `` Family \| HideBySig \| SpecialName `` | `` /app.cHunterWeaponHandlingBase/methods/get_Hunter551694 `` |

## `` app.cHunterWp00Handling ``

类型 `` /app.cHunterWp00Handling ``　父类 `` app.cHunterWeaponHandlingBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_ChargeLevel() `` → `` app.Wp00Def.CHARGE_LEVEL `` | 实例 · 同址 7 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterWp00Handling/methods/get_ChargeLevel511685 `` |
| `` callChargeEffect() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.cHunterWp00Handling/methods/callChargeEffect511720 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _EffectChargeLevel `` → `` app.Wp00Def.CHARGE_LEVEL `` | `` Private \| ExposeMember `` | `` /app.cHunterWp00Handling/fields/_EffectChargeLevel `` |

## `` app.Wp00Def.CHARGE_LEVEL ``

类型 `` /app.Wp00Def.CHARGE_LEVEL ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` LV0 `` → `` app.Wp00Def.CHARGE_LEVEL `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp00Def.CHARGE_LEVEL/fields/LV0 `` |
| `` LV1 `` → `` app.Wp00Def.CHARGE_LEVEL `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp00Def.CHARGE_LEVEL/fields/LV1 `` |
| `` LV2 `` → `` app.Wp00Def.CHARGE_LEVEL `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp00Def.CHARGE_LEVEL/fields/LV2 `` |
| `` LV3 `` → `` app.Wp00Def.CHARGE_LEVEL `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp00Def.CHARGE_LEVEL/fields/LV3 `` |

## `` app.cHunterWp08Handling ``

类型 `` /app.cHunterWp08Handling ``　父类 `` app.cHunterWeaponHandlingBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_BinEffectID() `` → `` app.Wp08Def.BIN_TYPE_EFFECT_ID `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterWp08Handling/methods/get_BinEffectID551024 `` |
| `` get_IsCallDischargeHitEffect() `` → `` System.Boolean `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterWp08Handling/methods/get_IsCallDischargeHitEffect551035 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _BinEffectID `` → `` app.Wp08Def.BIN_TYPE_EFFECT_ID `` | `` Private `` | `` /app.cHunterWp08Handling/fields/_BinEffectID `` |

## `` app.Wp08Def ``

类型 `` /app.Wp08Def ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getEffectID_Bin(app.Wp08Def.BIN_TYPE, app.WeaponDef.ATTR) `` → `` app.Wp08Def.BIN_TYPE_EFFECT_ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.Wp08Def/methods/getEffectID_Bin422569 `` |

## `` app.Wp08Def.BIN_TYPE ``

类型 `` /app.Wp08Def.BIN_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` POWER `` → `` app.Wp08Def.BIN_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp08Def.BIN_TYPE/fields/POWER `` |
| `` ELEMENT `` → `` app.Wp08Def.BIN_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp08Def.BIN_TYPE/fields/ELEMENT `` |
| `` DRAGON `` → `` app.Wp08Def.BIN_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp08Def.BIN_TYPE/fields/DRAGON `` |
| `` STAMINA `` → `` app.Wp08Def.BIN_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp08Def.BIN_TYPE/fields/STAMINA `` |
| `` PARALYSE `` → `` app.Wp08Def.BIN_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp08Def.BIN_TYPE/fields/PARALYSE `` |
| `` POISON `` → `` app.Wp08Def.BIN_TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp08Def.BIN_TYPE/fields/POISON `` |

## `` app.Wp08Def.BIN_TYPE_EFFECT_ID ``

类型 `` /app.Wp08Def.BIN_TYPE_EFFECT_ID ``　父类 `` System.ValueType ``　标志 `` NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _SwordAwakeLoop `` → `` app.EffectID_Common.ID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.Wp08Def.BIN_TYPE_EFFECT_ID/fields/_SwordAwakeLoop `` |
| `` _CompressCharge `` → `` app.EffectID_Common.ID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.Wp08Def.BIN_TYPE_EFFECT_ID/fields/_CompressCharge `` |
| `` _DischargeLoop `` → `` app.EffectID_Common.ID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.Wp08Def.BIN_TYPE_EFFECT_ID/fields/_DischargeLoop `` |
| `` _DischargeHit `` → `` app.EffectID_Common.ID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.Wp08Def.BIN_TYPE_EFFECT_ID/fields/_DischargeHit `` |

## `` app.cHunterWp09Handling ``

类型 `` /app.cHunterWp09Handling ``　父类 `` app.cHunterWeaponHandlingBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _BinEffectID `` → `` app.Wp09Def.BIN_TYPE_EFFECT_ID `` | `` Private `` | `` /app.cHunterWp09Handling/fields/_BinEffectID `` |

## `` app.Wp09Def ``

类型 `` /app.Wp09Def ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getEffectID_Bin(app.Wp09Def.BIN_TYPE, app.WeaponDef.ATTR) `` → `` app.Wp09Def.BIN_TYPE_EFFECT_ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.Wp09Def/methods/getEffectID_Bin422575 `` |

## `` app.Wp09Def.BIN_TYPE ``

类型 `` /app.Wp09Def.BIN_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` GRENADE `` → `` app.Wp09Def.BIN_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp09Def.BIN_TYPE/fields/GRENADE `` |
| `` ELEMENT `` → `` app.Wp09Def.BIN_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.Wp09Def.BIN_TYPE/fields/ELEMENT `` |

## `` app.Wp09Def.BIN_TYPE_EFFECT_ID ``

类型 `` /app.Wp09Def.BIN_TYPE_EFFECT_ID ``　父类 `` System.ValueType ``　标志 `` NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _SwordEnhancedLoop `` → `` app.EffectID_Common.ID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.Wp09Def.BIN_TYPE_EFFECT_ID/fields/_SwordEnhancedLoop `` |

## `` app.cHunterWp10Handling ``

类型 `` /app.cHunterWp10Handling ``　父类 `` app.cHunterWeaponHandlingBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` updateChargeEffect() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterWp10Handling/methods/updateChargeEffect327835 `` |
| `` updateInsectChargeEffect() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.cHunterWp10Handling/methods/updateInsectChargeEffect327849 `` |

## `` app.cHunterWp11Handling ``

类型 `` /app.cHunterWp11Handling ``　父类 `` app.cHunterWeaponHandlingBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` callChargeEffect() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterWp11Handling/methods/callChargeEffect552215 `` |

## `` app.PlayerEffectController ``

类型 `` /app.PlayerEffectController ``　父类 `` via.Behavior ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` updateCharge() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.PlayerEffectController/methods/updateCharge1224344 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _ChargeLevel `` → `` app.Wp00Def.CHARGE_LEVEL `` | `` Private \| ExposeMember `` | `` /app.PlayerEffectController/fields/_ChargeLevel `` |
| `` _EffectContainer `` → `` via.effect.script.CreatedEffectContainer `` | `` Private `` | `` /app.PlayerEffectController/fields/_EffectContainer `` |
| `` _cpOEM `` → `` via.effect.script.ObjectEffectManager `` | `` Private `` | `` /app.PlayerEffectController/fields/_cpOEM `` |
| `` _cpOEM2 `` → `` via.effect.script.ObjectEffectManager2 `` | `` Private `` | `` /app.PlayerEffectController/fields/_cpOEM2 `` |

## `` app.EffectID_Common ``

类型 `` /app.EffectID_Common ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getTypeID(app.EffectID_Common.ID) `` → `` app.EffectID_Common.TYPE_ID `` | 静态 · 同址 3 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Common/methods/getTypeID15523 `` |
| `` getCategoryID(app.EffectID_Common.ID) `` → `` app.EffectID_Common.CATEGORY_ID `` | 静态 · 同址 3 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Common/methods/getCategoryID15524 `` |
| `` getElementID(app.EffectID_Common.ID) `` → `` app.EffectID_Common.ELEMENT_ID `` | 静态 · 同址 7 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EffectID_Common/methods/getElementID15525 `` |

## `` app.EffectID_Common.TYPE_ID ``

类型 `` /app.EffectID_Common.TYPE_ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL `` → `` app.EffectID_Common.TYPE_ID `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.TYPE_ID/fields/PL `` |
| `` EM `` → `` app.EffectID_Common.TYPE_ID `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.TYPE_ID/fields/EM `` |

## `` app.EffectID_Common.CATEGORY_ID ``

类型 `` /app.EffectID_Common.CATEGORY_ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL_WP00 `` → `` app.EffectID_Common.CATEGORY_ID `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.CATEGORY_ID/fields/PL_WP00 `` |
| `` PL_WP08 `` → `` app.EffectID_Common.CATEGORY_ID `` = `` 14 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.CATEGORY_ID/fields/PL_WP08 `` |
| `` PL_WP09 `` → `` app.EffectID_Common.CATEGORY_ID `` = `` 15 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.CATEGORY_ID/fields/PL_WP09 `` |
| `` PL_WP10 `` → `` app.EffectID_Common.CATEGORY_ID `` = `` 16 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.CATEGORY_ID/fields/PL_WP10 `` |
| `` PL_WP11 `` → `` app.EffectID_Common.CATEGORY_ID `` = `` 17 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.CATEGORY_ID/fields/PL_WP11 `` |

## `` app.EffectID_Common.ID ``

类型 `` /app.EffectID_Common.ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PL_WP00_CHARGE_1 `` → `` app.EffectID_Common.ID `` = `` 33947714 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP00_CHARGE_1 `` |
| `` PL_WP00_CHARGE_2 `` → `` app.EffectID_Common.ID `` = `` 33947715 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP00_CHARGE_2 `` |
| `` PL_WP00_CHARGE_3 `` → `` app.EffectID_Common.ID `` = `` 33947716 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP00_CHARGE_3 `` |
| `` PL_WP08_AWAKE_DRAGON `` → `` app.EffectID_Common.ID `` = `` 34472114 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_AWAKE_DRAGON `` |
| `` PL_WP08_AWAKE_ELEM_FIRE `` → `` app.EffectID_Common.ID `` = `` 34472109 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_AWAKE_ELEM_FIRE `` |
| `` PL_WP08_AWAKE_ELEM_WATER `` → `` app.EffectID_Common.ID `` = `` 34472110 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_AWAKE_ELEM_WATER `` |
| `` PL_WP08_AWAKE_ELEM_ELEC `` → `` app.EffectID_Common.ID `` = `` 34472111 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_AWAKE_ELEM_ELEC `` |
| `` PL_WP08_AWAKE_ELEM_ICE `` → `` app.EffectID_Common.ID `` = `` 34472112 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_AWAKE_ELEM_ICE `` |
| `` PL_WP08_AWAKE_ELEM_DRAGON `` → `` app.EffectID_Common.ID `` = `` 34472113 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_AWAKE_ELEM_DRAGON `` |
| `` PL_WP08_COMPRESS_CHARGE_ELEM_FIRE `` → `` app.EffectID_Common.ID `` = `` 34472145 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_COMPRESS_CHARGE_ELEM_FIRE `` |
| `` PL_WP08_COMPRESS_CHARGE_ELEM_WATER `` → `` app.EffectID_Common.ID `` = `` 34472146 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_COMPRESS_CHARGE_ELEM_WATER `` |
| `` PL_WP08_COMPRESS_CHARGE_ELEM_ELEC `` → `` app.EffectID_Common.ID `` = `` 34472147 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_COMPRESS_CHARGE_ELEM_ELEC `` |
| `` PL_WP08_COMPRESS_CHARGE_ELEM_ICE `` → `` app.EffectID_Common.ID `` = `` 34472148 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_COMPRESS_CHARGE_ELEM_ICE `` |
| `` PL_WP08_COMPRESS_CHARGE_ELEM_DRAGON `` → `` app.EffectID_Common.ID `` = `` 34472149 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_COMPRESS_CHARGE_ELEM_DRAGON `` |
| `` PL_WP08_DISCHARGE_ELEM_FIRE `` → `` app.EffectID_Common.ID `` = `` 34472121 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_ELEM_FIRE `` |
| `` PL_WP08_DISCHARGE_ELEM_WATER `` → `` app.EffectID_Common.ID `` = `` 34472122 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_ELEM_WATER `` |
| `` PL_WP08_DISCHARGE_ELEM_ELEC `` → `` app.EffectID_Common.ID `` = `` 34472123 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_ELEM_ELEC `` |
| `` PL_WP08_DISCHARGE_ELEM_ICE `` → `` app.EffectID_Common.ID `` = `` 34472124 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_ELEM_ICE `` |
| `` PL_WP08_DISCHARGE_ELEM_DRAGON `` → `` app.EffectID_Common.ID `` = `` 34472125 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_ELEM_DRAGON `` |
| `` PL_WP08_DISCHARGE_HIT_ELEM_FIRE `` → `` app.EffectID_Common.ID `` = `` 34472133 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_HIT_ELEM_FIRE `` |
| `` PL_WP08_DISCHARGE_HIT_ELEM_WATER `` → `` app.EffectID_Common.ID `` = `` 34472134 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_HIT_ELEM_WATER `` |
| `` PL_WP08_DISCHARGE_HIT_ELEM_ELEC `` → `` app.EffectID_Common.ID `` = `` 34472135 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_HIT_ELEM_ELEC `` |
| `` PL_WP08_DISCHARGE_HIT_ELEM_ICE `` → `` app.EffectID_Common.ID `` = `` 34472136 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_HIT_ELEM_ICE `` |
| `` PL_WP08_DISCHARGE_HIT_ELEM_DRAGON `` → `` app.EffectID_Common.ID `` = `` 34472137 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP08_DISCHARGE_HIT_ELEM_DRAGON `` |
| `` PL_WP09_SWORD_ENHANCED_FIRE `` → `` app.EffectID_Common.ID `` = `` 34537695 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP09_SWORD_ENHANCED_FIRE `` |
| `` PL_WP09_SWORD_ENHANCED_WATER `` → `` app.EffectID_Common.ID `` = `` 34537696 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP09_SWORD_ENHANCED_WATER `` |
| `` PL_WP09_SWORD_ENHANCED_ELEC `` → `` app.EffectID_Common.ID `` = `` 34537697 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP09_SWORD_ENHANCED_ELEC `` |
| `` PL_WP09_SWORD_ENHANCED_ICE `` → `` app.EffectID_Common.ID `` = `` 34537698 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP09_SWORD_ENHANCED_ICE `` |
| `` PL_WP09_SWORD_ENHANCED_DRAGON `` → `` app.EffectID_Common.ID `` = `` 34537699 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP09_SWORD_ENHANCED_DRAGON `` |
| `` PL_WP10_CHARGE_KEEP `` → `` app.EffectID_Common.ID `` = `` 34603261 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP10_CHARGE_KEEP `` |
| `` PL_WP10_CHARGE_KEEP_WP `` → `` app.EffectID_Common.ID `` = `` 34603262 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP10_CHARGE_KEEP_WP `` |
| `` PL_WP11_CHARGE_LV1 `` → `` app.EffectID_Common.ID `` = `` 34668806 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP11_CHARGE_LV1 `` |
| `` PL_WP11_CHARGE_LV2 `` → `` app.EffectID_Common.ID `` = `` 34668807 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP11_CHARGE_LV2 `` |
| `` PL_WP11_CHARGE_LV3 `` → `` app.EffectID_Common.ID `` = `` 34668808 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP11_CHARGE_LV3 `` |
| `` PL_WP11_CHARGE_LV4 `` → `` app.EffectID_Common.ID `` = `` 34668809 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EffectID_Common.ID/fields/PL_WP11_CHARGE_LV4 `` |

## `` app.EPVExpertCommon ``

类型 `` /app.EPVExpertCommon ``　父类 `` via.effect.script.EPVExpert`1<app.EPVExpertCommonData> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertCommon/methods/playEffect17877 `` |
| `` playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertCommon/methods/playEffectLoop17878 `` |
| `` getPlayElements(app.EffectID_Common.ID, via.GameObject, System.UInt32, System.Collections.Generic.List`1<app.EPVExpertCommonData.Element>) `` → `` System.Boolean `` | 实例 · 同址 1 · P4 `` ByRef `` · `` Out `` · `` Private \| HideBySig `` | `` /app.EPVExpertCommon/methods/getPlayElements17876 `` |
| `` getRequestInfo(System.Collections.Generic.List`1<app.EPVExpertCommonData.Element>, via.GameObject, via.GameObject, app.cEffectOverwriteParams, System.UInt32, app.EPVExpertCommon.cRequestInfoBack) `` → `` System.Collections.Generic.IEnumerable`1<via.effect.script.EffectManager.RequestInfo> `` | 实例 · 同址 1 · P6 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /app.EPVExpertCommon/methods/getRequestInfo17879 `` |
| `` updateParam(via.effect.script.CreatedEffectContainer, app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject) `` → `` System.Boolean `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.EPVExpertCommon/methods/updateParam17880 `` |

## `` app.EPVExpertCommonData.Element ``

类型 `` /app.EPVExpertCommonData.Element ``　父类 `` app.EPVExpertDataElement ``　标志 `` NestedPublic \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_ElementID() `` → `` app.EffectID_Common.ELEMENT_ID `` | 实例 · 同址 19 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertCommonData.Element/methods/get_ElementID17176 `` |
| `` get_LoopEnd() `` → `` System.Int32 `` | 实例 · 同址 19 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.EPVExpertCommonData.Element/methods/get_LoopEnd17178 `` |

## `` app.AppEffectController ``

类型 `` /app.AppEffectController ``　父类 `` app.AppBehavior ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_CpEffectPlayer() `` → `` via.effect.EffectPlayer `` | 实例 · 同址 37 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.AppEffectController/methods/get_CpEffectPlayer741306 `` |
| `` get_CalculatedAlpha() `` → `` System.Single `` | 实例 · 同址 4 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.AppEffectController/methods/get_CalculatedAlpha741308 `` |
| `` requestExternalAlpha(System.Single) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.AppEffectController/methods/requestExternalAlpha741313 `` |

## `` via.effect.script.EffectSingleton`1<via.effect.script.EffectManager> ``

类型 `` /via.effect.script.EffectSingleton`1<via.effect.script.EffectManager> ``　父类 `` via.Behavior ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` via.effect.script.EffectManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectSingleton`1<via.effect.script.EffectManager>/methods/get_Instance4956 `` |
| `` isCreated() `` → `` System.Boolean `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /via.effect.script.EffectSingleton`1<via.effect.script.EffectManager>/methods/isCreated4967 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` via.effect.script.EffectManager `` | `` Family \| Static `` | `` /via.effect.script.EffectSingleton`1<via.effect.script.EffectManager>/fields/_Instance `` |

## `` via.effect.script.EffectManager ``

类型 `` /via.effect.script.EffectManager ``　父类 `` via.effect.script.EffectSingleton`1<via.effect.script.EffectManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` createEffectAutoDestroy(via.effect.script.EffectManager.CreateEffectParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.EffectManager/methods/createEffectAutoDestroy9106 `` |
| `` createEffectAutoDestroy(via.GameObject, via.effect.ProviderData, via.vec3, via.Quaternion, via.GameObject, System.String, via.effect.ExternParameter[]) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.EffectManager/methods/createEffectAutoDestroy9107 `` |
| `` createEffectAutoDestroy(via.GameObject, System.Collections.Generic.IEnumerable`1<via.effect.script.EffectManager.RequestInfo>, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.EffectManager/methods/createEffectAutoDestroy9110 `` |
| `` createEffectInternal(via.GameObject, via.effect.ProviderData, via.vec3, via.Quaternion, via.GameObject, System.String, System.Collections.Generic.IEnumerable`1<via.effect.ExternParameter>, via.GameObject, System.Collections.Generic.IEnumerable`1<System.String>, via.effect.script.EffectManager.LODInfo, System.String, System.Boolean, via.effect.script.EffectManager.RequestParam, System.Collections.Generic.IEnumerable`1<via.effect.GroupParameter>, via.effect.script.EPVCollisionHelper.EPVCastRayResult) `` → `` via.GameObject[] `` | 静态 · 同址 1 · P7 `` Optional \| HasDefault ``，P8 `` Optional \| HasDefault ``，P9 `` Optional \| HasDefault ``，P10 `` Optional \| HasDefault ``，P11 `` Optional \| HasDefault ``，P12 `` Optional \| HasDefault ``，P13 `` Optional \| HasDefault ``，P14 `` Optional \| HasDefault ``，P15 `` Optional \| HasDefault `` · `` Private \| Static \| HideBySig `` | `` /via.effect.script.EffectManager/methods/createEffectInternal9138 `` |
| `` createEffectInternal(via.GameObject, via.effect.script.EffectManager.RequestInfo) `` → `` via.GameObject[] `` | 静态 · 同址 1 · `` Private \| Static \| HideBySig `` | `` /via.effect.script.EffectManager/methods/createEffectInternal9140 `` |
| `` get_requestParamType() `` → `` via.effect.script.EffectManager.RequestParamComposeType `` | 实例 · 同址 47 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectManager/methods/get_requestParamType9094 `` |

## `` via.effect.script.EffectManager.RequestInfo ``

类型 `` /via.effect.script.EffectManager.RequestInfo ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_RequestParam() `` → `` via.effect.script.EffectManager.RequestParam `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectManager.RequestInfo/methods/get_RequestParam8872 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Owner `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/Owner `` |
| `` HitObject `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/HitObject `` |
| `` FollowTarget `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/FollowTarget `` |
| `` FollowJoint `` → `` System.String `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/FollowJoint `` |
| `` Data `` → `` via.effect.ProviderData `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/Data `` |
| `` GroupName `` → `` System.Collections.Generic.List`1<System.String> `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/GroupName `` |
| `` GroupParams `` → `` System.Collections.Generic.List`1<via.effect.GroupParameter> `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/GroupParams `` |
| `` Pos `` → `` via.vec3 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/Pos `` |
| `` OWParam `` → `` via.effect.script.EffectManager.RequestOverwriteParam `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/OWParam `` |
| `` AddParam `` → `` via.effect.script.EffectManager.RequestAdditionalParam `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestInfo/fields/AddParam `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` RequestParam `` | getter `` get_RequestParam `` · setter `` set_RequestParam `` | `` /via.effect.script.EffectManager.RequestInfo/properties/RequestParam `` |

## `` via.effect.script.EffectManager.RequestParam ``

类型 `` /via.effect.script.EffectManager.RequestParam ``　父类 `` System.Object ``　标志 `` NestedPublic \| Abstract \| BeforeFieldInit \| LocalHeap ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Scale `` → `` via.vec3 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestParam/fields/Scale `` |
| `` UniformScale `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestParam/fields/UniformScale `` |
| `` BaseScale `` → `` via.vec3 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestParam/fields/BaseScale `` |
| `` ScaleRandom `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestParam/fields/ScaleRandom `` |

## `` via.effect.script.EffectManager.RequestAdditionalParam ``

类型 `` /via.effect.script.EffectManager.RequestAdditionalParam ``　父类 `` via.effect.script.EffectManager.RequestParam ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` AdditionalScale `` → `` via.vec3 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestAdditionalParam/fields/AdditionalScale `` |
| `` AdditionalUniformScale `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.EffectManager.RequestAdditionalParam/fields/AdditionalUniformScale `` |

## `` via.effect.script.EffectManager.RequestOverwriteParam ``

类型 `` /via.effect.script.EffectManager.RequestOverwriteParam ``　父类 `` via.effect.script.EffectManager.RequestParam ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

## `` via.effect.script.EffectManager.RequestParamComposeType ``

类型 `` /via.effect.script.EffectManager.RequestParamComposeType ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Overwrite `` → `` via.effect.script.EffectManager.RequestParamComposeType `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.script.EffectManager.RequestParamComposeType/fields/Overwrite `` |
| `` Additional `` → `` via.effect.script.EffectManager.RequestParamComposeType `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.script.EffectManager.RequestParamComposeType/fields/Additional `` |

## `` via.effect.script.EffectManager.WwiseTriggerInfo ``

类型 `` /via.effect.script.EffectManager.WwiseTriggerInfo ``　父类 `` System.Object ``　标志 `` NestedPublic \| Abstract \| BeforeFieldInit \| LocalHeap ``

## `` via.effect.ProviderData ``

类型 `` /via.effect.ProviderData ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| NativeType \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Valid() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.ProviderData/methods/get_Valid5154 `` |
| `` getResourcesCount() `` → `` System.UInt64 `` | 实例 · 同址 1385 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.ProviderData/methods/getResourcesCount5150 `` |

## `` via.effect.script.EPVExpertBase ``

类型 `` /via.effect.script.EPVExpertBase ``　父类 `` via.effect.script.EPVBase ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_owner() `` → `` via.GameObject `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVExpertBase/methods/get_owner16352 `` |

## `` via.effect.script.EPVStandardData.Element ``

类型 `` /via.effect.script.EPVStandardData.Element ``　父类 `` via.effect.script.EPVDataElement ``　标志 `` NestedPublic \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_id() `` → `` System.UInt32 `` | 实例 · 同址 36 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVStandardData.Element/methods/get_id6358 `` |
| `` get_scale() `` → `` via.vec3 `` | 实例 · 同址 34 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVStandardData.Element/methods/get_scale6383 `` |
| `` get_maskEnable() `` → `` System.Boolean `` | 实例 · 同址 8 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVStandardData.Element/methods/get_maskEnable6411 `` |
| `` get_maskBit() `` → `` System.UInt32 `` | 实例 · 同址 11 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVStandardData.Element/methods/get_maskBit6412 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` ID `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVStandardData.Element/fields/ID `` |
| `` Scale `` → `` via.vec3 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVStandardData.Element/fields/Scale `` |

## `` via.effect.script.EPVDataElement ``

类型 `` /via.effect.script.EPVDataElement ``　父类 `` via.effect.ProviderData ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_owner() `` → `` via.GameObject `` | 实例 · 同址 1459 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVDataElement/methods/get_owner5910 `` |
| `` get_triggerId() `` → `` System.UInt32 `` | 实例 · 同址 6 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /via.effect.script.EPVDataElement/methods/get_triggerId5903 `` |
| `` get_stopTriggerId() `` → `` System.UInt32 `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /via.effect.script.EPVDataElement/methods/get_stopTriggerId5905 `` |
| `` get_soundPlayTrigger() `` → `` System.String `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /via.effect.script.EPVDataElement/methods/get_soundPlayTrigger5901 `` |
| `` get_soundStopTrigger() `` → `` System.String `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /via.effect.script.EPVDataElement/methods/get_soundStopTrigger5902 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` GUID `` → `` System.Guid `` | `` Family \| ExposeMember `` | `` /via.effect.script.EPVDataElement/fields/GUID `` |
| `` TriggerId `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataElement/fields/TriggerId `` |
| `` StopTriggerId `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataElement/fields/StopTriggerId `` |

## `` via.effect.script.CreatedEffectContainer ``

类型 `` /via.effect.script.CreatedEffectContainer ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getSerialNo() `` → `` System.Int32 `` | 实例 · 同址 43 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.CreatedEffectContainer/methods/getSerialNo8110 `` |
| `` getOwner() `` → `` via.GameObject `` | 实例 · 同址 1459 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.CreatedEffectContainer/methods/getOwner8109 `` |
| `` get_Owner() `` → `` via.GameObject `` | 实例 · 同址 1459 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_Owner8059 `` |
| `` getEPVDataElement() `` → `` System.Collections.Generic.List`1<via.effect.script.EPVDataElement> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.CreatedEffectContainer/methods/getEPVDataElement8131 `` |
| `` getAllPlayers() `` → `` System.Collections.Generic.List`1<via.effect.EffectPlayer> `` | 实例 · 同址 785 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.CreatedEffectContainer/methods/getAllPlayers8128 `` |
| `` getPlayers(via.effect.ProviderData) `` → `` System.Collections.Generic.List`1<via.effect.EffectPlayer> `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/getPlayers8127 `` |
| `` getEffectNum() `` → `` System.Int32 `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/getEffectNum8088 `` |
| `` getFollowTarget(System.Int32) `` → `` via.GameObject `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/getFollowTarget8090 `` |
| `` get_isDisposing() `` → `` System.Boolean `` | 实例 · 同址 28 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isDisposing8065 `` |
| `` get_isFinished() `` → `` System.Boolean `` | 实例 · 同址 15 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isFinished8060 `` |
| `` get_isReadyResource() `` → `` System.Boolean `` | 实例 · 同址 6 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isReadyResource8074 `` |
| `` get_isLoopEffect() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_isLoopEffect8073 `` |
| `` get_WwiseTriggerInfo() `` → `` via.effect.script.EffectManager.WwiseTriggerInfo `` | 实例 · 同址 413 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.CreatedEffectContainer/methods/get_WwiseTriggerInfo8075 `` |
| `` stopSound(via.effect.ProviderData, System.Collections.Generic.List`1<via.effect.EffectPlayer>) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/stopSound8115 `` |
| `` setScale(via.vec3) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/setScale8150 `` |
| `` setUniformScale(System.Single) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/setUniformScale8151 `` |
| `` commandSetScale(via.effect.script.CreatedEffectContainer.RequestCommand) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/commandSetScale8178 `` |
| `` commandSetUniformScale(via.effect.script.CreatedEffectContainer.RequestCommand) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /via.effect.script.CreatedEffectContainer/methods/commandSetUniformScale8179 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` SerialNo `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.CreatedEffectContainer/fields/SerialNo `` |
| `` Creator `` → `` via.GameObject `` | `` Private `` | `` /via.effect.script.CreatedEffectContainer/fields/Creator `` |
| `` CreatedEffects `` → `` System.Collections.Generic.Dictionary`2<via.effect.ProviderData,System.Collections.Generic.List`1<via.effect.EffectPlayer>> `` | `` Private `` | `` /via.effect.script.CreatedEffectContainer/fields/CreatedEffects `` |
| `` Request `` → `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer.RequestCommand> `` | `` Private `` | `` /via.effect.script.CreatedEffectContainer/fields/Request `` |
| `` wwiseTriggerInfo `` → `` via.effect.script.EffectManager.WwiseTriggerInfo `` | `` Private `` | `` /via.effect.script.CreatedEffectContainer/fields/wwiseTriggerInfo `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` WwiseTriggerInfo `` | getter `` get_WwiseTriggerInfo `` · setter `` set_WwiseTriggerInfo `` | `` /via.effect.script.CreatedEffectContainer/properties/WwiseTriggerInfo `` |

## `` via.effect.script.CreatedEffectContainer.RequestCommand ``

类型 `` /via.effect.script.CreatedEffectContainer.RequestCommand ``　父类 `` System.ValueType ``　标志 `` Public \| NestedPublic \| SequentialLayout \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` command `` → `` via.effect.script.CreatedEffectContainer.RequestCommand.Command `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.CreatedEffectContainer.RequestCommand/fields/command `` |
| `` ParamF `` → `` System.Single `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.CreatedEffectContainer.RequestCommand/fields/ParamF `` |
| `` ParamVec3 `` → `` via.vec3 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.CreatedEffectContainer.RequestCommand/fields/ParamVec3 `` |
| `` TargetData `` → `` via.effect.ProviderData `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.CreatedEffectContainer.RequestCommand/fields/TargetData `` |

## `` via.effect.script.CreatedEffectContainer.RequestCommand.Command ``

类型 `` /via.effect.script.CreatedEffectContainer.RequestCommand.Command ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` SetScale `` → `` via.effect.script.CreatedEffectContainer.RequestCommand.Command `` = `` 14 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.script.CreatedEffectContainer.RequestCommand.Command/fields/SetScale `` |
| `` SetUniformScale `` → `` via.effect.script.CreatedEffectContainer.RequestCommand.Command `` = `` 15 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.script.CreatedEffectContainer.RequestCommand.Command/fields/SetUniformScale `` |

## `` via.effect.EffectPlayer ``

类型 `` /via.effect.EffectPlayer ``　父类 `` via.effect.PlayerBase ``　标志 `` Public \| BeforeFieldInit \| NativeType \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_ResourcePath() `` → `` System.String `` | 实例 · 同址 16 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_ResourcePath4736 `` |
| `` get_EmitterInstanceNum() `` → `` System.UInt32 `` | 实例 · 同址 20 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_EmitterInstanceNum4753 `` |
| `` get_State() `` → `` via.effect.PlayerState `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_State4754 `` |
| `` get_Running() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_Running4780 `` |
| `` get_Looped() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_Looped4775 `` |
| `` get_ReadyResource() `` → `` System.Boolean `` | 实例 · 同址 3 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_ReadyResource4781 `` |
| `` get_EmitMaskBit() `` → `` System.UInt32 `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_EmitMaskBit4755 `` |
| `` set_EmitMaskBit(System.UInt32) `` → `` System.Void `` | 实例 · 同址 4 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/set_EmitMaskBit4756 `` |
| `` get_GroupEnabled() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_GroupEnabled4761 `` |
| `` get_Color() `` → `` via.Color `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.EffectPlayer/methods/get_Color4785 `` |

## `` via.effect.PlayerState ``

类型 `` /via.effect.PlayerState ``　父类 `` System.Enum ``　标志 `` Public \| Sealed \| LocalHeap \| NativeType \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Idle `` → `` via.effect.PlayerState `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/Idle `` |
| `` Start `` → `` via.effect.PlayerState `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/Start `` |
| `` Running `` → `` via.effect.PlayerState `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/Running `` |
| `` Finish `` → `` via.effect.PlayerState `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/Finish `` |
| `` Finished `` → `` via.effect.PlayerState `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/Finished `` |
| `` ForceStop `` → `` via.effect.PlayerState `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/ForceStop `` |
| `` Restart `` → `` via.effect.PlayerState `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.effect.PlayerState/fields/Restart `` |

## `` via.effect.script.ObjectEffectManager ``

类型 `` /via.effect.script.ObjectEffectManager ``　父类 `` via.effect.script.ObjectEffectManagerBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` requestEffect(via.effect.script.RequestEffectArgContext) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740740 `` |
| `` requestEffect(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740741 `` |
| `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740742 `` |
| `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.mat4, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault ``，P7 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740743 `` |
| `` requestEffect(via.effect.script.RequestEffectParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffect740797 `` |
| `` requestEffectInternal(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo, via.effect.script.EffectManager.RequestParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/requestEffectInternal740796 `` |
| `` registerCreatedEffectDataList(via.effect.script.CreatedEffectContainer, System.Int32, System.UInt32, System.UInt32) `` → `` System.Void `` | 实例 · 同址 2 · `` Private \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/registerCreatedEffectDataList740748 `` |
| `` getCreatedEffectFromEffectID(via.effect.script.EffectID) `` → `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer> `` | 实例 · 同址 2 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/getCreatedEffectFromEffectID740768 `` |
| `` getCurrentGameObject() `` → `` via.GameObject `` | 实例 · 同址 65 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager/methods/getCurrentGameObject740779 `` |

## `` via.effect.script.ObjectEffectManager2 ``

类型 `` /via.effect.script.ObjectEffectManager2 ``　父类 `` via.effect.script.ObjectEffectManagerBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` requestEffect(via.effect.script.RequestEffectArgContext) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20540 `` |
| `` requestEffect(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20541 `` |
| `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20542 `` |
| `` requestEffect(via.effect.script.EffectID, via.vec3, via.Quaternion, via.mat4, via.GameObject, System.String, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P5 `` Optional \| HasDefault ``，P6 `` Optional \| HasDefault ``，P7 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20543 `` |
| `` requestEffect(via.effect.script.RequestEffectParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffect20597 `` |
| `` requestEffectInternal(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo, via.effect.script.EffectManager.RequestParam) `` → `` via.effect.script.CreatedEffectContainer `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` Private \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/requestEffectInternal20596 `` |
| `` registerCreatedEffectDataList(via.effect.script.CreatedEffectContainer, System.Int32, System.UInt32, System.UInt32) `` → `` System.Void `` | 实例 · 同址 2 · `` Private \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/registerCreatedEffectDataList20548 `` |
| `` getCreatedEffectFromEffectID(via.effect.script.EffectID) `` → `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer> `` | 实例 · 同址 2 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/getCreatedEffectFromEffectID20568 `` |
| `` getCurrentGameObject() `` → `` via.GameObject `` | 实例 · 同址 69 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /via.effect.script.ObjectEffectManager2/methods/getCurrentGameObject20579 `` |

## `` via.effect.script.ObjectEffectManagerBase ``

类型 `` /via.effect.script.ObjectEffectManagerBase ``　父类 `` via.Behavior ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_EventWwiseTrigger() `` → `` via.effect.script.ObjectEffectManagerBase.Handle_WwiseTrigger `` | 实例 · 同址 460 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.ObjectEffectManagerBase/methods/get_EventWwiseTrigger19938 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` CreatedEffectDataList `` → `` System.Collections.Generic.List`1<via.effect.script.ObjectEffectManagerBase.CreatedEffectData> `` | `` Family `` | `` /via.effect.script.ObjectEffectManagerBase/fields/CreatedEffectDataList `` |

## `` via.effect.script.ObjectEffectManagerBase.CreatedEffectData ``

类型 `` /via.effect.script.ObjectEffectManagerBase.CreatedEffectData ``　父类 `` System.Object ``　标志 `` NestedFamily \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` id `` → `` via.effect.script.EffectID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.ObjectEffectManagerBase.CreatedEffectData/fields/id `` |
| `` list `` → `` System.Collections.Generic.List`1<via.effect.script.CreatedEffectContainer> `` | `` FamANDAssem \| Family `` | `` /via.effect.script.ObjectEffectManagerBase.CreatedEffectData/fields/list `` |

## `` via.effect.script.ObjectEffectManagerBase.Handle_WwiseTrigger ``

类型 `` /via.effect.script.ObjectEffectManagerBase.Handle_WwiseTrigger ``　父类 `` System.MulticastDelegate ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Invoke(via.GameObject, System.Collections.Generic.List`1<via.effect.EffectPlayer>, via.effect.script.EffectManager.WwiseTriggerInfo) `` → `` System.Void `` | 实例 · 同址 5 · `` FamANDAssem \| Family \| Virtual \| HideBySig \| NewSlot `` | `` /via.effect.script.ObjectEffectManagerBase.Handle_WwiseTrigger/methods/Invoke18792 `` |

## `` via.effect.script.RequestEffectArgContext ``

类型 `` /via.effect.script.RequestEffectArgContext ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` EffectId `` → `` via.effect.script.EffectID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectArgContext/fields/EffectId `` |
| `` FollowTarget `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectArgContext/fields/FollowTarget `` |
| `` Element `` → `` via.effect.script.EPVDataElement `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectArgContext/fields/Element `` |
| `` WwiseTriggerInfo `` → `` via.effect.script.EffectManager.WwiseTriggerInfo `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectArgContext/fields/WwiseTriggerInfo `` |

## `` via.effect.script.RequestEffectParam ``

类型 `` /via.effect.script.RequestEffectParam ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _EffectId `` → `` via.effect.script.EffectID `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectParam/fields/_EffectId `` |
| `` _ExternalIndex `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectParam/fields/_ExternalIndex `` |
| `` _FollowTarget `` → `` via.GameObject `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectParam/fields/_FollowTarget `` |
| `` _WwiseTriggerInfo `` → `` via.effect.script.EffectManager.WwiseTriggerInfo `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /via.effect.script.RequestEffectParam/fields/_WwiseTriggerInfo `` |

## `` via.effect.script.EffectID ``

类型 `` /via.effect.script.EffectID ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_isValid() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_isValid10494 `` |
| `` get_dataContainerIndex() `` → `` System.Int32 `` | 实例 · 同址 1714 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_dataContainerIndex10495 `` |
| `` get_containerID() `` → `` System.UInt32 `` | 实例 · 同址 804 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_containerID10496 `` |
| `` get_elementID() `` → `` System.UInt32 `` | 实例 · 同址 1385 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_elementID10497 `` |
| `` get_isContainerIDOnly() `` → `` System.Boolean `` | 实例 · 同址 48 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_isContainerIDOnly10499 `` |
| `` get_isDataContainerIndexOnly() `` → `` System.Boolean `` | 实例 · 同址 146 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_isDataContainerIndexOnly10498 `` |
| `` get_isElementIDOnly() `` → `` System.Boolean `` | 实例 · 同址 31 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EffectID/methods/get_isElementIDOnly10500 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DataContainerIndex `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EffectID/fields/DataContainerIndex `` |
| `` ContainerID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EffectID/fields/ContainerID `` |
| `` ElementID `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EffectID/fields/ElementID `` |

## `` via.effect.script.EPVDataContainer.StandardDataSetting ``

类型 `` /via.effect.script.EPVDataContainer.StandardDataSetting ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_id() `` → `` System.UInt32 `` | 实例 · 同址 808 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVDataContainer.StandardDataSetting/methods/get_id740376 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` ID `` → `` System.UInt32 `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataContainer.StandardDataSetting/fields/ID `` |
| `` Data `` → `` via.Prefab `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataContainer.StandardDataSetting/fields/Data `` |

## `` via.effect.script.EPVDataContainer.ExpertDataSetting ``

类型 `` /via.effect.script.EPVDataContainer.ExpertDataSetting ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_data() `` → `` via.Prefab `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /via.effect.script.EPVDataContainer.ExpertDataSetting/methods/get_data740268 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Data `` → `` via.Prefab `` | `` Private \| ExposeMember `` | `` /via.effect.script.EPVDataContainer.ExpertDataSetting/fields/Data `` |
