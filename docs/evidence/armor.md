# 外观幻化 · 导出原型与成员

共 57 个声明类型，68 条方法，142 个字段，12 个属性。方法中 11 条与其他声明共用地址，2 条没有有效入口。

从[候选清单](../selection/armor.json)逐个精确查找并展开同名重载。同址数统计整个第三方 JSON 的 methods，含自身。即使只有一条，也要在本机排查桩函数、内联及实际调用情况。不把同址、抽象、零地址、未实例化泛型或未核准的引用参数直接用作全局 Hook。

所有原型按导出顺序列出参数类型。P1 起的补充信息只列原件非空的参数名、修饰和标志。无 params 键时按零参候选显示。字段默认值保留导出原数，枚举符号位见本机比对。属性读写器是裸名。各行末列均为相对 JSON 根的 RFC 6901 指针。

来源为第三方 build-data，解压后 SHA-256 为 `` a971d6954a6bfcabb69a076668888b7d2587596aa95bca94897bd3ff0d68a59f ``。实际导出者的 Build ID、REF 修订未确认。

## `` ace.GAElement`1<ace.SaveDataManagerBase> ``

类型 `` /ace.GAElement`1<ace.SaveDataManagerBase> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` ace.SaveDataManagerBase `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<ace.SaveDataManagerBase>/methods/get_Instance663246 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` ace.SaveDataManagerBase `` | `` Private \| Static `` | `` /ace.GAElement`1<ace.SaveDataManagerBase>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<ace.SaveDataManagerBase>/properties/Instance `` |

## `` ace.GAElement`1<ace.GUIManagerBase> ``

类型 `` /ace.GAElement`1<ace.GUIManagerBase> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` ace.GUIManagerBase `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<ace.GUIManagerBase>/methods/get_Instance226862 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` ace.GUIManagerBase `` | `` Private \| Static `` | `` /ace.GAElement`1<ace.GUIManagerBase>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<ace.GUIManagerBase>/properties/Instance `` |

## `` ace.GAElement`1<app.VariousDataManager> ``

类型 `` /ace.GAElement`1<app.VariousDataManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.VariousDataManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.VariousDataManager>/methods/get_Instance1014514 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.VariousDataManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.VariousDataManager>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<app.VariousDataManager>/properties/Instance `` |

## `` ace.GAElement`1<app.NetworkManager> ``

类型 `` /ace.GAElement`1<app.NetworkManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.NetworkManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.NetworkManager>/methods/get_Instance761938 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.NetworkManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.NetworkManager>/fields/_Instance `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Instance `` | getter `` get_Instance `` · setter `` set_Instance `` | `` /ace.GAElement`1<app.NetworkManager>/properties/Instance `` |

## `` ace.SaveDataManagerBase ``

类型 `` /ace.SaveDataManagerBase ``　父类 `` ace.GAElement`1<ace.SaveDataManagerBase> ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

## `` ace.GUIManagerBase`2<app.GUIID.ID,app.GUIFunc.TYPE> ``

类型 `` /ace.GUIManagerBase`2<app.GUIID.ID,app.GUIFunc.TYPE> ``　父类 `` ace.GUIManagerBase ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

## `` ace.GUIManagerBase ``

类型 `` /ace.GUIManagerBase ``　父类 `` ace.GAElement`1<ace.GUIManagerBase> ``　标志 `` Public \| Abstract \| BeforeFieldInit \| NativeCtor ``

## `` app.SaveDataManager ``

类型 `` /app.SaveDataManager ``　父类 `` ace.SaveDataManagerBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getCurrentUserSaveData() `` → `` app.savedata.cUserSaveParam `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.SaveDataManager/methods/getCurrentUserSaveData667794 `` |
| `` get_IsSaveLoadFlowRunning() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.SaveDataManager/methods/get_IsSaveLoadFlowRunning667816 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` CurrentUserDataIndex `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.SaveDataManager/fields/CurrentUserDataIndex `` |

## `` app.savedata.cUserSaveParam ``

类型 `` /app.savedata.cUserSaveParam ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Equip() `` → `` app.savedata.cEquipParam `` | 实例 · 同址 236 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.savedata.cUserSaveParam/methods/get_Equip507609 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Equip `` → `` app.savedata.cEquipParam `` | `` Private \| ExposeMember `` | `` /app.savedata.cUserSaveParam/fields/_Equip `` |

## `` app.savedata.cEquipParam ``

类型 `` /app.savedata.cEquipParam ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getOuterArmorFlag(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/getOuterArmorFlag502340 `` |
| `` getOuterArmorFlagIndex(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Int32 `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/getOuterArmorFlagIndex502342 `` |
| `` canUnlockOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/canUnlockOuterArmor502339 `` |
| `` unlockOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/unlockOuterArmor502337 `` |
| `` unlockOuterArmor(app.user_data.OuterArmorData.cData, app.CharacterDef.GENDER) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/unlockOuterArmor502338 `` |
| `` setOuterArmorFlag(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/setOuterArmorFlag502341 `` |
| `` updateOuterArmorSameSeriesFlag() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.savedata.cEquipParam/methods/updateOuterArmorSameSeriesFlag502386 `` |
| `` setupForContinue() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cEquipParam/methods/setupForContinue502385 `` |
| `` setupAfterLoad() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Virtual \| HideBySig `` | `` /app.savedata.cEquipParam/methods/setupAfterLoad502298 `` |
| `` setupBeforeSave() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Virtual \| HideBySig `` | `` /app.savedata.cEquipParam/methods/setupBeforeSave502297 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _OuterArmorFlags `` → `` ace.Bitset `` | `` Private \| ExposeMember `` | `` /app.savedata.cEquipParam/fields/_OuterArmorFlags `` |
| `` _OuterArmorCurrent `` → `` app.savedata.cOuterArmorSet `` | `` Private \| ExposeMember `` | `` /app.savedata.cEquipParam/fields/_OuterArmorCurrent `` |
| `` _AppearanceMySet `` → `` app.savedata.cAppearanceMySet[] `` | `` Private \| ExposeMember `` | `` /app.savedata.cEquipParam/fields/_AppearanceMySet `` |
| `` _ArmorMaleFlagParam `` → `` app.savedata.cArmorGenderFlagParam `` | `` Private \| ExposeMember `` | `` /app.savedata.cEquipParam/fields/_ArmorMaleFlagParam `` |
| `` _ArmorFemaleFlagParam `` → `` app.savedata.cArmorGenderFlagParam `` | `` Private \| ExposeMember `` | `` /app.savedata.cEquipParam/fields/_ArmorFemaleFlagParam `` |
| `` OUTER_ARMOR_FLAG_COUNT `` → `` System.UInt32 `` = `` 2400 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.savedata.cEquipParam/fields/OUTER_ARMOR_FLAG_COUNT `` |

## `` app.savedata.cArmorGenderFlagParam ``

类型 `` /app.savedata.cArmorGenderFlagParam ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _ArmorCreatedParam `` → `` app.savedata.cArmorFlagParam `` | `` Private \| ExposeMember `` | `` /app.savedata.cArmorGenderFlagParam/fields/_ArmorCreatedParam `` |
| `` _ArmorCheckedParam `` → `` app.savedata.cArmorFlagParam `` | `` Private \| ExposeMember `` | `` /app.savedata.cArmorGenderFlagParam/fields/_ArmorCheckedParam `` |

## `` app.savedata.cOuterArmorParam ``

类型 `` /app.savedata.cOuterArmorParam ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isMatch(app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cOuterArmorParam/methods/isMatch445535 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Series `` → `` app.ArmorDef.SERIES `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.savedata.cOuterArmorParam/fields/Series `` |
| `` Gender `` → `` app.CharacterDef.GENDER `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.savedata.cOuterArmorParam/fields/Gender `` |
| `` Series_INIT_VALUE `` → `` app.ArmorDef.SERIES `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.savedata.cOuterArmorParam/fields/Series_INIT_VALUE `` |
| `` Gender_INIT_VALUE `` → `` app.CharacterDef.GENDER `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.savedata.cOuterArmorParam/fields/Gender_INIT_VALUE `` |

## `` app.savedata.cOuterArmorSet ``

类型 `` /app.savedata.cOuterArmorSet ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getPart(app.ArmorDef.ARMOR_PARTS) `` → `` app.savedata.cOuterArmorParam `` | 实例 · 同址 23 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cOuterArmorSet/methods/getPart499226 `` |
| `` checkUnowned(ace.Bitset, System.Boolean, System.Int32) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault ``，P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cOuterArmorSet/methods/checkUnowned499227 `` |
| `` checkDlcEquipment(System.Int32) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cOuterArmorSet/methods/checkDlcEquipment499228 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` OUTER_ARMOR_SLOTS `` → `` System.UInt32 `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.savedata.cOuterArmorSet/fields/OUTER_ARMOR_SLOTS `` |
| `` _Armor `` → `` app.savedata.cOuterArmorParam[] `` | `` Private \| ExposeMember `` | `` /app.savedata.cOuterArmorSet/fields/_Armor `` |

## `` app.savedata.cAppearanceMySet ``

类型 `` /app.savedata.cAppearanceMySet ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` checkUnowned(System.Boolean) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cAppearanceMySet/methods/checkUnowned501624 `` |
| `` load() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cAppearanceMySet/methods/load501623 `` |
| `` save() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cAppearanceMySet/methods/save501621 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _OuterArmor `` → `` app.savedata.cOuterArmorSet `` | `` Private \| ExposeMember `` | `` /app.savedata.cAppearanceMySet/fields/_OuterArmor `` |
| `` _UnsetFlags `` → `` ace.Bitset `` | `` Private \| ExposeMember `` | `` /app.savedata.cAppearanceMySet/fields/_UnsetFlags `` |

## `` app.EquipUtil ``

类型 `` /app.EquipUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32) `` → `` System.Boolean `` | 静态 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/isHaveOuterArmor1183725 `` |
| `` isMatchOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER, System.Int32) `` → `` System.Boolean `` | 静态 · 同址 1 · P4 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/isMatchOuterArmor1183729 `` |
| `` setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) `` → `` System.Void `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/setCurrentOuterArmor1183724 `` |
| `` setCurrentOuterArmorInvalid(app.ArmorDef.ARMOR_PARTS) `` → `` System.Void `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/setCurrentOuterArmorInvalid1183727 `` |
| `` getCurrentOuterArmorSaveData(app.ArmorDef.ARMOR_PARTS, System.Int32) `` → `` app.savedata.cOuterArmorParam `` | 静态 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.EquipUtil/methods/getCurrentOuterArmorSaveData1183728 `` |

## `` app.ArmorUtil ``

类型 `` /app.ArmorUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getIsCreatedArmor(app.user_data.ArmorData.cData, app.CharacterDef.GENDER) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorUtil/methods/getIsCreatedArmor1121178 `` |
| `` isOneSetCurrentOuterArmor() `` → `` System.Boolean `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorUtil/methods/isOneSetCurrentOuterArmor1121189 `` |

## `` app.VariousDataManager ``

类型 `` /app.VariousDataManager ``　父类 `` ace.GAElement`1<app.VariousDataManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Setting() `` → `` app.user_data.VariousDataManagerSetting `` | 实例 · 同址 573 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.VariousDataManager/methods/get_Setting1014593 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Setting `` → `` app.user_data.VariousDataManagerSetting `` | `` Private \| ExposeMember `` | `` /app.VariousDataManager/fields/_Setting `` |

## `` app.user_data.VariousDataManagerSetting ``

类型 `` /app.user_data.VariousDataManagerSetting ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_EquipDatas() `` → `` app.user_data.EquipDataSetting `` | 实例 · 同址 76 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.VariousDataManagerSetting/methods/get_EquipDatas486626 `` |
| `` get_DlcLinkData() `` → `` app.user_data.DlcLinkData `` | 实例 · 同址 3 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.VariousDataManagerSetting/methods/get_DlcLinkData486706 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _EquipDatas `` → `` app.user_data.EquipDataSetting `` | `` Private \| ExposeMember `` | `` /app.user_data.VariousDataManagerSetting/fields/_EquipDatas `` |
| `` _DlcLinkData `` → `` app.user_data.DlcLinkData `` | `` Private \| ExposeMember `` | `` /app.user_data.VariousDataManagerSetting/fields/_DlcLinkData `` |

## `` app.user_data.EquipDataSetting ``

类型 `` /app.user_data.EquipDataSetting ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_OuterArmorData() `` → `` app.user_data.OuterArmorData `` | 实例 · 同址 76 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.EquipDataSetting/methods/get_OuterArmorData425364 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _OuterArmorData `` → `` app.user_data.OuterArmorData `` | `` Private \| ExposeMember `` | `` /app.user_data.EquipDataSetting/fields/_OuterArmorData `` |
| `` OuterArmorDataIndex `` → `` System.Int32[][] `` | `` FamANDAssem \| Family `` | `` /app.user_data.EquipDataSetting/fields/OuterArmorDataIndex `` |
| `` _ArmorSeriesData `` → `` app.user_data.ArmorSeriesData `` | `` Private \| ExposeMember `` | `` /app.user_data.EquipDataSetting/fields/_ArmorSeriesData `` |
| `` ArmorSeriesSameModelTable `` → `` System.Int32[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.user_data.EquipDataSetting/fields/ArmorSeriesSameModelTable `` |

## `` app.user_data.OuterArmorData ``

类型 `` /app.user_data.OuterArmorData ``　父类 `` ace.user_data.ExcelUserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValues() `` → `` System.Collections.Generic.List`1<app.user_data.OuterArmorData.cData> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.OuterArmorData/methods/getValues289846 `` |

## `` app.user_data.OuterArmorData.cData ``

类型 `` /app.user_data.OuterArmorData.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_Index `` |
| `` _Series `` → `` app.ArmorDef.SERIES_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_Series `` |
| `` _PartsType `` → `` app.ArmorDef.ARMOR_PARTS_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_PartsType `` |
| `` _NameMale `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_NameMale `` |
| `` _NameFemale `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_NameFemale `` |
| `` _DataValue `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.OuterArmorData.cData/fields/_DataValue `` |

## `` app.user_data.ArmorSeriesData.cData ``

类型 `` /app.user_data.ArmorSeriesData.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Series `` → `` app.ArmorDef.SERIES_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_Series `` |
| `` _IsOneSet `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_IsOneSet `` |
| `` _ModelVariety `` → `` app.ArmorDef.MODEL_VARIETY_Serializable `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_ModelVariety `` |
| `` _ModId `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_ModId `` |
| `` _ModSubMaleId `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_ModSubMaleId `` |
| `` _ModSubFemaleId `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.ArmorSeriesData.cData/fields/_ModSubFemaleId `` |

## `` app.ArmorDef ``

类型 `` /app.ArmorDef ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Data(app.ArmorDef.SERIES) `` → `` app.user_data.ArmorSeriesData.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorDef/methods/Data289890 `` |
| `` Data(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES) `` → `` app.user_data.ArmorData.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorDef/methods/Data289891 `` |
| `` OuterArmorData(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES) `` → `` app.user_data.OuterArmorData.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorDef/methods/OuterArmorData289892 `` |
| `` IsOneSet(app.ArmorDef.SERIES) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorDef/methods/IsOneSet289889 `` |
| `` ModelVariety(app.ArmorDef.SERIES) `` → `` app.ArmorDef.MODEL_VARIETY `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorDef/methods/ModelVariety289881 `` |
| `` getSERIESFromFixed(app.ArmorDef.SERIES_Fixed, app.ArmorDef.SERIES) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ArmorDef/methods/getSERIESFromFixed289865 `` |

## `` app.ArmorDef.SERIES_Serializable ``

类型 `` /app.ArmorDef.SERIES_Serializable ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` tryGetEnum(app.ArmorDef.SERIES) `` → `` System.Boolean `` | 实例 · 同址 1 · P1 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /app.ArmorDef.SERIES_Serializable/methods/tryGetEnum289316 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Value `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.ArmorDef.SERIES_Serializable/fields/_Value `` |

## `` app.ArmorDef.ARMOR_PARTS_Serializable ``

类型 `` /app.ArmorDef.ARMOR_PARTS_Serializable ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` tryGetEnum(app.ArmorDef.ARMOR_PARTS) `` → `` System.Boolean `` | 实例 · 同址 2 · P1 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Final \| Virtual \| HideBySig \| NewSlot `` | `` /app.ArmorDef.ARMOR_PARTS_Serializable/methods/tryGetEnum289695 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Value `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.ArmorDef.ARMOR_PARTS_Serializable/fields/_Value `` |

## `` app.GUI080200 ``

类型 `` /app.GUI080200 ``　父类 `` app.EquipGUIBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` openHunterOuterEquipList(app.ArmorDef.ARMOR_PARTS, System.Action`3<app.ArmorDef.ARMOR_PARTS,app.ArmorDef.SERIES,app.CharacterDef.GENDER>) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI080200/methods/openHunterOuterEquipList682090 `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _HunterOuterEquipList `` | getter `` get__HunterOuterEquipList `` · setter `` set__HunterOuterEquipList `` | `` /app.GUI080200/properties/_HunterOuterEquipList `` |
| `` _HunterOverview `` | getter `` get__HunterOverview `` · setter `` set__HunterOverview `` | `` /app.GUI080200/properties/_HunterOverview `` |
| `` _EquipPreviewParts `` | getter `` get__EquipPreviewParts `` · setter `` set__EquipPreviewParts `` | `` /app.GUI080200/properties/_EquipPreviewParts `` |

## `` app.GUI080200HunterOuterEquipList ``

类型 `` /app.GUI080200HunterOuterEquipList ``　父类 `` app.cGUIArmorSeriesListParts ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setupArmorSeriesCore() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/setupArmorSeriesCore681760 `` |
| `` addDispInfo(app.cGUIArmorSeriesListParts.ListDispInfo) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/addDispInfo681761 `` |
| `` isVisibleItem(app.cGUIArmorSeriesListParts.ListDispInfo, app.ArmorDef.ARMOR_PARTS) `` → `` System.Boolean `` | 实例 · 同址 1 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/isVisibleItem681763 `` |
| `` updatePreview() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/updatePreview681748 `` |
| `` callbackCancel(via.gui.Control, via.gui.SelectItem, System.UInt32) `` → `` System.Void `` | 实例 · 同址 1 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/callbackCancel681756 `` |
| `` callbackDecide(via.gui.Control, via.gui.SelectItem, System.UInt32) `` → `` System.Void `` | 实例 · 同址 1 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/callbackDecide681758 `` |
| `` decide(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI080200HunterOuterEquipList/methods/decide681759 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _ActivateSourcePart `` → `` app.ArmorDef.ARMOR_PARTS `` | `` Private `` | `` /app.GUI080200HunterOuterEquipList/fields/_ActivateSourcePart `` |
| `` _CurrentFilterType `` → `` app.GUI080200HunterOuterEquipList.FilterType `` | `` Private \| ExposeMember `` | `` /app.GUI080200HunterOuterEquipList/fields/_CurrentFilterType `` |
| `` _CurrentFilterAlphaBetaType `` → `` app.GUI080200HunterOuterEquipList.AlphaBetaFilterType `` | `` Private \| ExposeMember `` | `` /app.GUI080200HunterOuterEquipList/fields/_CurrentFilterAlphaBetaType `` |
| `` _DecideCallback `` → `` System.Action`3<app.ArmorDef.ARMOR_PARTS,app.ArmorDef.SERIES,app.CharacterDef.GENDER> `` | `` Private `` | `` /app.GUI080200HunterOuterEquipList/fields/_DecideCallback `` |
| `` _IsPreviewAllowed `` → `` System.Boolean `` | `` Private `` | `` /app.GUI080200HunterOuterEquipList/fields/_IsPreviewAllowed `` |

## `` app.cGUIArmorSeriesListParts ``

类型 `` /app.cGUIArmorSeriesListParts ``　父类 `` app.EquipGUIPartsBase ``　标志 `` Public \| Abstract \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setupArmorSeriesCore() `` → `` System.Void `` | 实例 · 无有效入口 · 未导出 params，需核对零参；缺少有效函数地址 · `` Family \| Virtual \| HideBySig \| NewSlot \| Abstract `` | `` /app.cGUIArmorSeriesListParts/methods/setupArmorSeriesCore680443 `` |
| `` isVisibleItem(app.cGUIArmorSeriesListParts.ListDispInfo, app.ArmorDef.ARMOR_PARTS) `` → `` System.Boolean `` | 实例 · 无有效入口 · 缺少有效函数地址 · `` Family \| Virtual \| HideBySig \| NewSlot \| Abstract `` | `` /app.cGUIArmorSeriesListParts/methods/isVisibleItem680450 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _DispInfoList `` → `` System.Collections.Generic.List`1<app.cGUIArmorSeriesListParts.ListDispInfo> `` | `` Family `` | `` /app.cGUIArmorSeriesListParts/fields/_DispInfoList `` |
| `` _DispPartsList `` → `` app.ArmorDef.ARMOR_PARTS[] `` | `` Family \| Static `` | `` /app.cGUIArmorSeriesListParts/fields/_DispPartsList `` |

## `` app.cGUIArmorSeriesListParts.ListDispInfo ``

类型 `` /app.cGUIArmorSeriesListParts.ListDispInfo ``　父类 `` System.Object ``　标志 `` NestedFamily \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <Series>k__BackingField `` → `` app.ArmorDef.SERIES `` | `` Private `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/fields/<Series>k__BackingField `` |
| `` <Gender>k__BackingField `` → `` app.CharacterDef.GENDER `` | `` Private `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/fields/<Gender>k__BackingField `` |
| `` <Type>k__BackingField `` → `` app.cGUIArmorSeriesListParts.ListRowDispType `` | `` Private `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/fields/<Type>k__BackingField `` |
| `` <IsBothGender>k__BackingField `` → `` System.Boolean `` | `` Private `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/fields/<IsBothGender>k__BackingField `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Series `` | getter `` get_Series `` · setter `` set_Series `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/properties/Series `` |
| `` Gender `` | getter `` get_Gender `` · setter `` set_Gender `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/properties/Gender `` |
| `` Type `` | getter `` get_Type `` · setter `` set_Type `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/properties/Type `` |
| `` IsBothGender `` | getter `` get_IsBothGender `` · setter `` set_IsBothGender `` | `` /app.cGUIArmorSeriesListParts.ListDispInfo/properties/IsBothGender `` |

## `` via.gui.Control ``

类型 `` /via.gui.Control ``　父类 `` via.gui.TransformObject ``　标志 `` Public \| BeforeFieldInit \| NativeType \| NativeCtor ``

## `` via.gui.SelectItem ``

类型 `` /via.gui.SelectItem ``　父类 `` via.gui.Control ``　标志 `` Public \| BeforeFieldInit \| NativeType \| NativeCtor \| ManagedVTable ``

## `` app.cGUIEquipPreviewParts ``

类型 `` /app.cGUIEquipPreviewParts ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setOuterArmor(app.user_data.OuterArmorData.cData, app.CharacterDef.GENDER, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUIEquipPreviewParts/methods/setOuterArmor680757 `` |

## `` app.cEquipPreviewController ``

类型 `` /app.cEquipPreviewController ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setOuterArmor(app.user_data.OuterArmorData.cData, app.CharacterDef.GENDER, app.characteredit.Definition.PHYSIQUE_STYLE) `` → `` System.Void `` | 实例 · 同址 1 · P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cEquipPreviewController/methods/setOuterArmor680705 `` |

## `` app.GUI080200HunterOverview ``

类型 `` /app.GUI080200HunterOverview ``　父类 `` app.EquipAppearanceHunterOverviewPartsBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` sendEquipDecideToPl() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI080200HunterOverview/methods/sendEquipDecideToPl681635 `` |

## `` app.GUIManager ``

类型 `` /app.GUIManager ``　父类 `` ace.GUIManagerBase`2<app.GUIID.ID,app.GUIFunc.TYPE> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_DLC() `` → `` app.cGUISystemModuleDlc `` | 实例 · 同址 26 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.GUIManager/methods/get_DLC687542 `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DLC `` | getter `` get_DLC `` · setter `` set_DLC `` | `` /app.GUIManager/properties/DLC `` |

## `` app.cGUISystemModuleDlc ``

类型 `` /app.cGUISystemModuleDlc ``　父类 `` ace.cGUISystemModuleBase`2<app.GUIID.ID,app.GUIFunc.TYPE> ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isDlcItem(app.DLC_ITEM_TYPE, System.Int32) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleDlc/methods/isDlcItem669740 `` |
| `` getDlcItemState(app.DLC_ITEM_TYPE, System.Int32) `` → `` app.DLC_ITEM_STATE `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleDlc/methods/getDlcItemState669741 `` |
| `` getDlcItemState(app.DLC_ITEM_TYPE, app.WeaponDef.TYPE, app.WeaponDef.OuterWeaponId) `` → `` app.DLC_ITEM_STATE `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleDlc/methods/getDlcItemState669742 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Links `` → `` System.Collections.Generic.Dictionary`2[[System.Int32, System.Private.CoreLib, Version=1.0.0.0, Culture=neutral, PublicKeyToken=null],[app.dlc.DlcProductId.ID[], System.Private.CoreLib, Version=1.0.0.0, Culture=neutral, PublicKeyToken=null]][] `` | `` Private `` | `` /app.cGUISystemModuleDlc/fields/_Links `` |

## `` app.user_data.DlcLinkData ``

类型 `` /app.user_data.DlcLinkData ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_OuterArmor() `` → `` app.user_data.DlcLinkDataOuterArmor `` | 实例 · 同址 648 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.DlcLinkData/methods/get_OuterArmor484139 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _OuterArmor `` → `` app.user_data.DlcLinkDataOuterArmor `` | `` Private \| ExposeMember `` | `` /app.user_data.DlcLinkData/fields/_OuterArmor `` |

## `` app.user_data.DlcLinkDataOuterArmor ``

类型 `` /app.user_data.DlcLinkDataOuterArmor ``　父类 `` ace.user_data.ExcelUserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValues() `` → `` System.Collections.Generic.List`1<app.user_data.DlcLinkDataOuterArmor.cData> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.DlcLinkDataOuterArmor/methods/getValues481906 `` |

## `` app.user_data.DlcLinkDataOuterArmor.cData ``

类型 `` /app.user_data.DlcLinkDataOuterArmor.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _ArmorSeries_Fixed `` → `` app.ArmorDef.SERIES_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.DlcLinkDataOuterArmor.cData/fields/_ArmorSeries_Fixed `` |
| `` _DlcProductId_Fixed `` → `` app.dlc.DlcProductId.ID_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.DlcLinkDataOuterArmor.cData/fields/_DlcProductId_Fixed `` |

## `` app.dlc.DlcProductId ``

类型 `` /app.dlc.DlcProductId ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getIDFromFixed(app.dlc.DlcProductId.ID_Fixed, app.dlc.DlcProductId.ID) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.dlc.DlcProductId/methods/getIDFromFixed226922 `` |

## `` app.NetworkManager ``

类型 `` /app.NetworkManager ``　父类 `` ace.GAElement`1<app.NetworkManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_DlcService() `` → `` app.dlc.DlcService `` | 实例 · 同址 67 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.NetworkManager/methods/get_DlcService766806 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _DlcService `` → `` app.dlc.DlcService `` | `` Private \| ExposeMember `` | `` /app.NetworkManager/fields/_DlcService `` |

## `` app.dlc.DlcService ``

类型 `` /app.dlc.DlcService ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isDlcCheckCompleted() `` → `` System.Boolean `` | 实例 · 同址 2 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.dlc.DlcService/methods/isDlcCheckCompleted765055 `` |
| `` isAvailable(app.dlc.DlcProductId.ID) `` → `` System.Boolean `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.dlc.DlcService/methods/isAvailable765053 `` |
| `` isAvailableDLC(app.dlc.DlcProductId.ID) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.dlc.DlcService/methods/isAvailableDLC765050 `` |

## `` app.ArmorDef.ARMOR_PARTS ``

类型 `` /app.ArmorDef.ARMOR_PARTS ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ArmorDef.ARMOR_PARTS/fields/value__ `` |
| `` HELM `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/HELM `` |
| `` BODY `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/BODY `` |
| `` ARM `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/ARM `` |
| `` WAIST `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/WAIST `` |
| `` LEG `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/LEG `` |
| `` SLINGER `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/SLINGER `` |
| `` MAX `` → `` app.ArmorDef.ARMOR_PARTS `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS/fields/MAX `` |

## `` app.ArmorDef.ARMOR_PARTS_Fixed ``

类型 `` /app.ArmorDef.ARMOR_PARTS_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/value__ `` |
| `` HELM `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/HELM `` |
| `` BODY `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/BODY `` |
| `` ARM `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/ARM `` |
| `` WAIST `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/WAIST `` |
| `` LEG `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/LEG `` |
| `` SLINGER `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/SLINGER `` |
| `` MAX `` → `` app.ArmorDef.ARMOR_PARTS_Fixed `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.ARMOR_PARTS_Fixed/fields/MAX `` |

## `` app.characteredit.Definition.PHYSIQUE_STYLE ``

类型 `` /app.characteredit.Definition.PHYSIQUE_STYLE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/value__ `` |
| `` DEFAULT `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/DEFAULT `` |
| `` XY `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/XY `` |
| `` XX `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/XX `` |
| `` XY_NPC `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/XY_NPC `` |
| `` XX_NPC `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/XX_NPC `` |
| `` ELDER `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/ELDER `` |
| `` CHILD `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/CHILD `` |
| `` FELYNE `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/FELYNE `` |
| `` SEIKRET `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/SEIKRET `` |
| `` MORIVER `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/MORIVER `` |
| `` WYVERIAN_ELDER `` → `` app.characteredit.Definition.PHYSIQUE_STYLE `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.characteredit.Definition.PHYSIQUE_STYLE/fields/WYVERIAN_ELDER `` |

## `` app.EquipDef.EQUIP_INDEX ``

类型 `` /app.EquipDef.EQUIP_INDEX ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.EquipDef.EQUIP_INDEX/fields/value__ `` |
| `` WEAPON `` → `` app.EquipDef.EQUIP_INDEX `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EquipDef.EQUIP_INDEX/fields/WEAPON `` |
| `` HELM `` → `` app.EquipDef.EQUIP_INDEX `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EquipDef.EQUIP_INDEX/fields/HELM `` |
| `` BODY `` → `` app.EquipDef.EQUIP_INDEX `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EquipDef.EQUIP_INDEX/fields/BODY `` |
| `` ARM `` → `` app.EquipDef.EQUIP_INDEX `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EquipDef.EQUIP_INDEX/fields/ARM `` |
| `` WAIST `` → `` app.EquipDef.EQUIP_INDEX `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EquipDef.EQUIP_INDEX/fields/WAIST `` |
| `` LEG `` → `` app.EquipDef.EQUIP_INDEX `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.EquipDef.EQUIP_INDEX/fields/LEG `` |

## `` app.CharacterDef.GENDER ``

类型 `` /app.CharacterDef.GENDER ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.CharacterDef.GENDER/fields/value__ `` |
| `` MALE `` → `` app.CharacterDef.GENDER `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.CharacterDef.GENDER/fields/MALE `` |
| `` FEMALE `` → `` app.CharacterDef.GENDER `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.CharacterDef.GENDER/fields/FEMALE `` |
| `` NOTHING `` → `` app.CharacterDef.GENDER `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.CharacterDef.GENDER/fields/NOTHING `` |

## `` app.ArmorDef.MODEL_VARIETY ``

类型 `` /app.ArmorDef.MODEL_VARIETY ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ArmorDef.MODEL_VARIETY/fields/value__ `` |
| `` BOTH `` → `` app.ArmorDef.MODEL_VARIETY `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.MODEL_VARIETY/fields/BOTH `` |
| `` ONLY02 `` → `` app.ArmorDef.MODEL_VARIETY `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.MODEL_VARIETY/fields/ONLY02 `` |
| `` ONLY03 `` → `` app.ArmorDef.MODEL_VARIETY `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.MODEL_VARIETY/fields/ONLY03 `` |

## `` app.ArmorDef.SERIES ``

类型 `` /app.ArmorDef.SERIES ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ArmorDef.SERIES/fields/value__ `` |
| `` NONE `` → `` app.ArmorDef.SERIES `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES/fields/NONE `` |
| `` ID_009 `` → `` app.ArmorDef.SERIES `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES/fields/ID_009 `` |
| `` ID_011 `` → `` app.ArmorDef.SERIES `` = `` 11 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES/fields/ID_011 `` |
| `` ID_012 `` → `` app.ArmorDef.SERIES `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES/fields/ID_012 `` |
| `` ID_240 `` → `` app.ArmorDef.SERIES `` = `` 240 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES/fields/ID_240 `` |
| `` MAX `` → `` app.ArmorDef.SERIES `` = `` 241 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES/fields/MAX `` |

## `` app.ArmorDef.SERIES_Fixed ``

类型 `` /app.ArmorDef.SERIES_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ArmorDef.SERIES_Fixed/fields/value__ `` |
| `` NONE `` → `` app.ArmorDef.SERIES_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES_Fixed/fields/NONE `` |
| `` ID_009 `` → `` app.ArmorDef.SERIES_Fixed `` = `` 11 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES_Fixed/fields/ID_009 `` |
| `` ID_011 `` → `` app.ArmorDef.SERIES_Fixed `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES_Fixed/fields/ID_011 `` |
| `` ID_012 `` → `` app.ArmorDef.SERIES_Fixed `` = `` 1766304512 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES_Fixed/fields/ID_012 `` |
| `` ID_240 `` → `` app.ArmorDef.SERIES_Fixed `` = `` 10533 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES_Fixed/fields/ID_240 `` |
| `` MAX `` → `` app.ArmorDef.SERIES_Fixed `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ArmorDef.SERIES_Fixed/fields/MAX `` |

## `` app.GUI080200HunterOuterEquipList.FilterType ``

类型 `` /app.GUI080200HunterOuterEquipList.FilterType ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.GUI080200HunterOuterEquipList.FilterType/fields/value__ `` |
| `` ALL `` → `` app.GUI080200HunterOuterEquipList.FilterType `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.FilterType/fields/ALL `` |
| `` TYPE1 `` → `` app.GUI080200HunterOuterEquipList.FilterType `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.FilterType/fields/TYPE1 `` |
| `` TYPE2 `` → `` app.GUI080200HunterOuterEquipList.FilterType `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.FilterType/fields/TYPE2 `` |
| `` ONESET `` → `` app.GUI080200HunterOuterEquipList.FilterType `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.FilterType/fields/ONESET `` |
| `` MAX `` → `` app.GUI080200HunterOuterEquipList.FilterType `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.FilterType/fields/MAX `` |

## `` app.GUI080200HunterOuterEquipList.AlphaBetaFilterType ``

类型 `` /app.GUI080200HunterOuterEquipList.AlphaBetaFilterType ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.GUI080200HunterOuterEquipList.AlphaBetaFilterType/fields/value__ `` |
| `` ALL `` → `` app.GUI080200HunterOuterEquipList.AlphaBetaFilterType `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.AlphaBetaFilterType/fields/ALL `` |
| `` ALPHA `` → `` app.GUI080200HunterOuterEquipList.AlphaBetaFilterType `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.AlphaBetaFilterType/fields/ALPHA `` |
| `` BETA `` → `` app.GUI080200HunterOuterEquipList.AlphaBetaFilterType `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.AlphaBetaFilterType/fields/BETA `` |
| `` MAX `` → `` app.GUI080200HunterOuterEquipList.AlphaBetaFilterType `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI080200HunterOuterEquipList.AlphaBetaFilterType/fields/MAX `` |

## `` app.cGUIArmorSeriesListParts.ListRowDispType ``

类型 `` /app.cGUIArmorSeriesListParts.ListRowDispType ``　父类 `` System.Enum ``　标志 `` NestedFamily \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.cGUIArmorSeriesListParts.ListRowDispType/fields/value__ `` |
| `` EquipWithSeriesName `` → `` app.cGUIArmorSeriesListParts.ListRowDispType `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.cGUIArmorSeriesListParts.ListRowDispType/fields/EquipWithSeriesName `` |
| `` Equip `` → `` app.cGUIArmorSeriesListParts.ListRowDispType `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.cGUIArmorSeriesListParts.ListRowDispType/fields/Equip `` |

## `` app.DLC_ITEM_TYPE ``

类型 `` /app.DLC_ITEM_TYPE ``　父类 `` System.Enum ``　标志 `` Public \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.DLC_ITEM_TYPE/fields/value__ `` |
| `` OUTER_ARMOR `` → `` app.DLC_ITEM_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.DLC_ITEM_TYPE/fields/OUTER_ARMOR `` |
| `` OTOMO_OUTER_ARMOR `` → `` app.DLC_ITEM_TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.DLC_ITEM_TYPE/fields/OTOMO_OUTER_ARMOR `` |
| `` OUTER_WEAPON `` → `` app.DLC_ITEM_TYPE `` = `` 23 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.DLC_ITEM_TYPE/fields/OUTER_WEAPON `` |

## `` app.DLC_ITEM_STATE ``

类型 `` /app.DLC_ITEM_STATE ``　父类 `` System.Enum ``　标志 `` Public \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.DLC_ITEM_STATE/fields/value__ `` |
| `` INVALID `` → `` app.DLC_ITEM_STATE `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.DLC_ITEM_STATE/fields/INVALID `` |
| `` NOT_AVAILABLE `` → `` app.DLC_ITEM_STATE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.DLC_ITEM_STATE/fields/NOT_AVAILABLE `` |
| `` AVAILABLE `` → `` app.DLC_ITEM_STATE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.DLC_ITEM_STATE/fields/AVAILABLE `` |

## `` app.dlc.DlcProductId.ID ``

类型 `` /app.dlc.DlcProductId.ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.dlc.DlcProductId.ID/fields/value__ `` |
| `` MAX `` → `` app.dlc.DlcProductId.ID `` = `` 282 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.dlc.DlcProductId.ID/fields/MAX `` |

## `` app.dlc.DlcProductId.ID_Fixed ``

类型 `` /app.dlc.DlcProductId.ID_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.dlc.DlcProductId.ID_Fixed/fields/value__ `` |
| `` MAX `` → `` app.dlc.DlcProductId.ID_Fixed `` = `` 3402955968 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.dlc.DlcProductId.ID_Fixed/fields/MAX `` |
