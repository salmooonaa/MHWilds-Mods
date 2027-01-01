# 随机猫饭技能 · 导出原型与成员

共 78 个声明类型，171 条方法，286 个字段，15 个属性。方法中 40 条与其他声明共用地址，15 条没有有效入口。

从[候选清单](../selection/meal.json)逐个精确查找并展开同名重载。同址数统计整个第三方 JSON 的 methods，含自身。即使只有一条，也要在本机排查桩函数、内联及实际调用情况。不把同址、抽象、零地址、未实例化泛型或未核准的引用参数直接用作全局 Hook。

所有原型按导出顺序列出参数类型。P1 起的补充信息只列原件非空的参数名、修饰和标志。无 params 键时按零参候选显示。字段默认值保留导出原数，枚举符号位见本机比对。属性读写器是裸名。各行末列均为相对 JSON 根的 RFC 6901 指针。

来源为第三方 build-data，解压后 SHA-256 为 `` a971d6954a6bfcabb69a076668888b7d2587596aa95bca94897bd3ff0d68a59f ``。实际导出者的 Build ID、REF 修订未确认。

## `` app.FacilityMenu.TYPE ``

类型 `` /app.FacilityMenu.TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.FacilityMenu.TYPE/fields/value__ `` |
| `` TENT `` → `` app.FacilityMenu.TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.FacilityMenu.TYPE/fields/TENT `` |
| `` OUTDOOR_COOKING `` → `` app.FacilityMenu.TYPE `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.FacilityMenu.TYPE/fields/OUTDOOR_COOKING `` |
| `` TEMPORARY_TENT `` → `` app.FacilityMenu.TYPE `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.FacilityMenu.TYPE/fields/TEMPORARY_TENT `` |
| `` SIMPLE_TENT `` → `` app.FacilityMenu.TYPE `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.FacilityMenu.TYPE/fields/SIMPLE_TENT `` |
| `` DINING_MENU `` → `` app.FacilityMenu.TYPE `` = `` 26 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.FacilityMenu.TYPE/fields/DINING_MENU `` |

## `` app.FacilityMenu.CATEGORY ``

类型 `` /app.FacilityMenu.CATEGORY ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` DINING `` → `` app.FacilityMenu.CATEGORY `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.FacilityMenu.CATEGORY/fields/DINING `` |

## `` app.GUIID.ID ``

类型 `` /app.GUIID.ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` UI090200 `` → `` app.GUIID.ID `` = `` 214 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUIID.ID/fields/UI090200 `` |
| `` UI090201 `` → `` app.GUIID.ID `` = `` 215 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUIID.ID/fields/UI090201 `` |
| `` UI090202 `` → `` app.GUIID.ID `` = `` 216 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUIID.ID/fields/UI090202 `` |
| `` UI090203 `` → `` app.GUIID.ID `` = `` 217 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUIID.ID/fields/UI090203 `` |
| `` UI090204 `` → `` app.GUIID.ID `` = `` 218 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUIID.ID/fields/UI090204 `` |
| `` UI090205 `` → `` app.GUIID.ID `` = `` 219 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUIID.ID/fields/UI090205 `` |

## `` app.cGUISystemModuleOpenTentMenu ``

类型 `` /app.cGUISystemModuleOpenTentMenu ``　父类 `` ace.cGUISystemModuleBase`2<app.GUIID.ID,app.GUIFunc.TYPE> ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` stackTentMenuOpen(app.FacilityMenu.TYPE) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleOpenTentMenu/methods/stackTentMenuOpen689175 `` |
| `` startTentMenuOpen() `` → `` System.Void `` | 实例 · 同址 5 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleOpenTentMenu/methods/startTentMenuOpen689174 `` |
| `` exitTent(app.FacilityMenu.TYPE) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cGUISystemModuleOpenTentMenu/methods/exitTent689180 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _StackTentMenu `` → `` app.FacilityMenu.TYPE `` | `` Private `` | `` /app.cGUISystemModuleOpenTentMenu/fields/_StackTentMenu `` |
| `` _Phase `` → `` app.cGUISystemModuleOpenTentMenu.PHASE `` | `` Private `` | `` /app.cGUISystemModuleOpenTentMenu/fields/_Phase `` |

## `` app.PlayerCommonAction.cUseItemBonfire ``

类型 `` /app.PlayerCommonAction.cUseItemBonfire ``　父类 `` app.cHunterBaseActionBase ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` doEnter() `` → `` ace.ActionDef.ENTER_RESULT `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.PlayerCommonAction.cUseItemBonfire/methods/doEnter1076240 `` |
| `` guiEventAction(app.gui_action_message.cGUIActionMessageBaseToPl) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.PlayerCommonAction.cUseItemBonfire/methods/guiEventAction1076243 `` |
| `` doExit() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.PlayerCommonAction.cUseItemBonfire/methods/doExit1076242 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Phase `` → `` app.PlayerCommonAction.cUseItemBonfire.PHASE `` | `` Private `` | `` /app.PlayerCommonAction.cUseItemBonfire/fields/_Phase `` |

## `` app.PlayerCommonAction.cBonfireCooking ``

类型 `` /app.PlayerCommonAction.cBonfireCooking ``　父类 `` app.cHunterBaseActionBase ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` doEnter() `` → `` ace.ActionDef.ENTER_RESULT `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.PlayerCommonAction.cBonfireCooking/methods/doEnter1076308 `` |
| `` guiEventAction(app.gui_action_message.cGUIActionMessageBaseToPl) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.PlayerCommonAction.cBonfireCooking/methods/guiEventAction1076311 `` |
| `` doExit() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.PlayerCommonAction.cBonfireCooking/methods/doExit1076310 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Phase `` → `` app.PlayerCommonAction.cBonfireCooking.PHASE `` | `` Private `` | `` /app.PlayerCommonAction.cBonfireCooking/fields/_Phase `` |

## `` app.gui_action_message.cDecideCookingMenu ``

类型 `` /app.gui_action_message.cDecideCookingMenu ``　父类 `` app.gui_action_message.cGUIActionMessageBaseToPl ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_MenuId() `` → `` app.Menu.ID `` | 实例 · 同址 1714 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.gui_action_message.cDecideCookingMenu/methods/get_MenuId1233519 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <MenuId>k__BackingField `` → `` app.Menu.ID `` | `` Private `` | `` /app.gui_action_message.cDecideCookingMenu/fields/<MenuId>k__BackingField `` |

## `` app.GUI090001Accessor ``

类型 `` /app.GUI090001Accessor ``　父类 `` app.cGUIAppAccessorBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` openCommonMenu(app.FacilityMenu.TYPE, System.Func`2<app.GUIDefApp.SHUTDOWN_TYPE,System.Boolean>, app.cNpcContext, System.Action`1<app.GUIDefApp.SHUTDOWN_TYPE>, app.GUIID.ID) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault ``，P3 `` Optional \| HasDefault ``，P4 `` Optional \| HasDefault ``，P5 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090001Accessor/methods/openCommonMenu659396 `` |
| `` openCommonMenu(app.FacilityMenu.TYPE, app.FacilityMenu.CATEGORY) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090001Accessor/methods/openCommonMenu659406 `` |
| `` reopenCommonMenu(app.FacilityMenu.TYPE) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090001Accessor/methods/reopenCommonMenu659398 `` |
| `` getCommonmenuInfo(app.FacilityMenu.TYPE) `` → `` app.GUI090001Accessor.MenuInfo `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090001Accessor/methods/getCommonmenuInfo659400 `` |

## `` app.GUI090001Accessor.MenuInfo ``

类型 `` /app.GUI090001Accessor.MenuInfo ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` FacilityMenuType `` → `` app.FacilityMenu.TYPE `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090001Accessor.MenuInfo/fields/FacilityMenuType `` |
| `` FacilityCategory `` → `` app.FacilityMenu.CATEGORY `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090001Accessor.MenuInfo/fields/FacilityCategory `` |
| `` IsDecided `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090001Accessor.MenuInfo/fields/IsDecided `` |

## `` app.GUI090001 ``

类型 `` /app.GUI090001 ``　父类 `` app.GUIBaseApp ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` openMenu(app.FacilityMenu.TYPE, System.Func`2<app.GUIDefApp.SHUTDOWN_TYPE,System.Boolean>, app.cNpcContext, System.Action`1<app.GUIDefApp.SHUTDOWN_TYPE>) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090001/methods/openMenu1195085 `` |
| `` executeMenu(app.user_data.FacilityMenuData.cBaseData) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090001/methods/executeMenu1195114 `` |
| `` requestDiningMenu() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090001/methods/requestDiningMenu1195099 `` |
| `` requestMealEffect() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090001/methods/requestMealEffect1195098 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _CurrentMenu `` → `` app.FacilityMenu.TYPE `` | `` Private `` | `` /app.GUI090001/fields/_CurrentMenu `` |
| `` _ExecuteMenu `` → `` app.user_data.FacilityMenuData.cBaseData `` | `` Private `` | `` /app.GUI090001/fields/_ExecuteMenu `` |

## `` app.user_data.FacilityMenuData.cBaseData ``

类型 `` /app.user_data.FacilityMenuData.cBaseData ``　父类 `` System.Object ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_MenuId() `` → `` app.Menu.ID `` | 实例 · 同址 804 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FacilityMenuData.cBaseData/methods/get_MenuId458443 `` |
| `` get_ExecuteType() `` → `` app.MenuDef.EXECUTE_TYPE `` | 实例 · 同址 435 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FacilityMenuData.cBaseData/methods/get_ExecuteType458445 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <MenuId>k__BackingField `` → `` app.Menu.ID `` | `` Private `` | `` /app.user_data.FacilityMenuData.cBaseData/fields/<MenuId>k__BackingField `` |
| `` <ExecuteType>k__BackingField `` → `` app.MenuDef.EXECUTE_TYPE `` | `` Private `` | `` /app.user_data.FacilityMenuData.cBaseData/fields/<ExecuteType>k__BackingField `` |

## `` app.GUI090200.MODE ``

类型 `` /app.GUI090200.MODE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MENU `` → `` app.GUI090200.MODE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090200.MODE/fields/MENU `` |
| `` MYSET `` → `` app.GUI090200.MODE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090200.MODE/fields/MYSET `` |

## `` app.GUI090200PartsMainList.SelectMode ``

类型 `` /app.GUI090200PartsMainList.SelectMode ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Normal `` → `` app.GUI090200PartsMainList.SelectMode `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090200PartsMainList.SelectMode/fields/Normal `` |
| `` RegisterMyset `` → `` app.GUI090200PartsMainList.SelectMode `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090200PartsMainList.SelectMode/fields/RegisterMyset `` |

## `` app.GUI090200 ``

类型 `` /app.GUI090200 ``　父类 `` app.GUIBaseApp ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` onOpen() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI090200/methods/onOpen713040 `` |
| `` executeMyset(app.cMealMySetUse, app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200/methods/executeMyset713064 `` |
| `` onClose() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Family \| Virtual \| HideBySig `` | `` /app.GUI090200/methods/onClose713041 `` |
| `` updateStatus() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200/methods/updateStatus713055 `` |
| `` updateStatus(app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200/methods/updateStatus713056 `` |
| `` registerMyset(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200/methods/registerMyset713062 `` |
| `` registerMyset() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200/methods/registerMyset713063 `` |
| `` rollbackFoods() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200/methods/rollbackFoods713049 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Executed `` → `` System.Boolean `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090200/fields/Executed `` |
| `` <_PartsMainList>k__BackingField `` → `` app.GUI090200PartsMainList `` | `` Private `` | `` /app.GUI090200/fields/<_PartsMainList>k__BackingField `` |
| `` <_Mode>k__BackingField `` → `` app.GUI090200.MODE `` | `` Private `` | `` /app.GUI090200/fields/<_Mode>k__BackingField `` |

## `` app.GUI090200PartsMainList ``

类型 `` /app.GUI090200PartsMainList ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setPortableFoodType(app.MealDef.PORTABLE_FOOD, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/setPortableFoodType713121 `` |
| `` setAddFood(app.MealDef.SLOT_TYPE, System.Int32, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/setAddFood713122 `` |
| `` rollbackFoods() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/rollbackFoods713112 `` |
| `` checkCanSelect(app.MealDef.SLOT_TYPE) `` → `` System.Boolean `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/checkCanSelect713108 `` |
| `` getCurrentMealData() `` → `` app.cMealMySetUse `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/getCurrentMealData713115 `` |
| `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/getCurrentMealEffect713114 `` |
| `` isRegisterMode() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/isRegisterMode713104 `` |
| `` isExecutable() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/isExecutable713110 `` |
| `` execute() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/execute713113 `` |
| `` <execute>b__85_1(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/<execute>b__85_1713128 `` |
| `` callbackCancel(via.gui.Control, via.gui.SelectItem, System.UInt32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMainList/methods/callbackCancel713116 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <_PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.GUI090200PartsMainList/fields/<_PortableFoodType>k__BackingField `` |
| `` <_AddFoodsIndex>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.GUI090200PartsMainList/fields/<_AddFoodsIndex>k__BackingField `` |
| `` <_SelectMode>k__BackingField `` → `` app.GUI090200PartsMainList.SelectMode `` | `` Private `` | `` /app.GUI090200PartsMainList/fields/<_SelectMode>k__BackingField `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _PortableFoodType `` | getter `` get__PortableFoodType `` · setter `` set__PortableFoodType `` | `` /app.GUI090200PartsMainList/properties/_PortableFoodType `` |
| `` _AddFoodsIndex `` | getter `` get__AddFoodsIndex `` · setter `` set__AddFoodsIndex `` | `` /app.GUI090200PartsMainList/properties/_AddFoodsIndex `` |

## `` app.GUI090200PartsFoodList ``

类型 `` /app.GUI090200PartsFoodList ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getCurrentEffect() `` → `` app.cMealEffect `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsFoodList/methods/getCurrentEffect712998 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <_SlotType>k__BackingField `` → `` app.MealDef.SLOT_TYPE `` | `` Private `` | `` /app.GUI090200PartsFoodList/fields/<_SlotType>k__BackingField `` |

## `` app.GUI090200PartsMysetList ``

类型 `` /app.GUI090200PartsMysetList ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMysetList/methods/getCurrentMealEffect712915 `` |
| `` get_MysetData() `` → `` app.cMealMySetUse `` | 实例 · 同址 16 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.GUI090200PartsMysetList/methods/get_MysetData712878 `` |
| `` decide(via.gui.SelectItem) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090200PartsMysetList/methods/decide712902 `` |

## `` app.GUI090200PartsMysetContents ``

类型 `` /app.GUI090200PartsMysetContents ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090200PartsMysetContents/methods/getCurrentMealEffect712946 `` |

## `` app.GUI090200.<>c__DisplayClass79_0 ``

类型 `` /app.GUI090200.<>c__DisplayClass79_0 ``　父类 `` System.Object ``　标志 `` Public \| NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <executeMyset>b__1(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| FamANDAssem \| HideBySig `` | `` /app.GUI090200.<>c__DisplayClass79_0/methods/<executeMyset>b__11195250 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` mealEffect `` → `` app.cMealEffect `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090200.<>c__DisplayClass79_0/fields/mealEffect `` |
| `` mysetData `` → `` app.cMealMySetUse `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI090200.<>c__DisplayClass79_0/fields/mysetData `` |

## `` app.GUI090203PartsMainList ``

类型 `` /app.GUI090203PartsMainList ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` execute() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/execute713168 `` |
| `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/getCurrentMealEffect713169 `` |
| `` selectAddFood() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/selectAddFood713163 `` |
| `` <execute>b__46_1(System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.GUI090203PartsMainList/methods/<execute>b__46_1713176 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <_PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_PortableFoodType>k__BackingField `` |
| `` <_AddFoodsIndex>k__BackingField `` → `` System.Int32[] `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_AddFoodsIndex>k__BackingField `` |
| `` <_AddFoodsNum>k__BackingField `` → `` System.Int32 `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_AddFoodsNum>k__BackingField `` |
| `` <_UseAddFoods>k__BackingField `` → `` System.Boolean `` | `` Private `` | `` /app.GUI090203PartsMainList/fields/<_UseAddFoods>k__BackingField `` |

## `` app.GUI090204 ``

类型 `` /app.GUI090204 ``　父类 `` app.GUIBaseApp ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setMenuData(app.user_data.MealDataLobby.cData) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090204/methods/setMenuData713405 `` |
| `` openMealSkill(app.user_data.MealDataLobby.cData) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090204/methods/openMealSkill713412 `` |

## `` app.GUI090204PartsMenuList ``

类型 `` /app.GUI090204PartsMenuList ``　父类 `` app.cGUIPartsBaseApp ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getCurrentMealEffect(System.Boolean) `` → `` app.cMealEffect `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090204PartsMenuList/methods/getCurrentMealEffect713196 `` |

## `` app.cMealMySetUse ``

类型 `` /app.cMealMySetUse ``　父类 `` System.Object ``　标志 `` Public \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_PortableFoodType() `` → `` app.MealDef.PORTABLE_FOOD `` | 实例 · 同址 808 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cMealMySetUse/methods/get_PortableFoodType712853 `` |
| `` get_AddFoods() `` → `` app.ItemDef.ID[] `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cMealMySetUse/methods/get_AddFoods712855 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.cMealMySetUse/fields/<PortableFoodType>k__BackingField `` |
| `` <AddFoods>k__BackingField `` → `` app.ItemDef.ID[] `` | `` Private `` | `` /app.cMealMySetUse/fields/<AddFoods>k__BackingField `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` PortableFoodType `` | getter `` get_PortableFoodType `` · setter `` set_PortableFoodType `` | `` /app.cMealMySetUse/properties/PortableFoodType `` |
| `` AddFoods `` | getter `` get_AddFoods `` · setter `` set_AddFoods `` | `` /app.cMealMySetUse/properties/AddFoods `` |

## `` ace.GAElement`1<app.FacilityManager> ``

类型 `` /ace.GAElement`1<app.FacilityManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.FacilityManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.FacilityManager>/methods/get_Instance1013196 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Instance `` → `` app.FacilityManager `` | `` Private \| Static `` | `` /ace.GAElement`1<app.FacilityManager>/fields/_Instance `` |

## `` app.FacilityManager ``

类型 `` /app.FacilityManager ``　父类 `` ace.GAElement`1<app.FacilityManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Dining() `` → `` app.FacilityDining `` | 实例 · 同址 471 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.FacilityManager/methods/get_Dining1013959 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <Dining>k__BackingField `` → `` app.FacilityDining `` | `` Private `` | `` /app.FacilityManager/fields/<Dining>k__BackingField `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Dining `` | getter `` get_Dining `` · setter `` set_Dining `` | `` /app.FacilityManager/properties/Dining `` |

## `` app.FacilityDining ``

类型 `` /app.FacilityDining ``　父类 `` app.FacilityBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` execute(app.cMealEffect, System.Int32) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/execute1013462 `` |
| `` executeLifeArea(app.FieldDef.STAGE) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/executeLifeArea1013452 `` |
| `` executeLobby(app.DiningDef.LOBBY_MENU_ID, app.ItemDef.ID) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/executeLobby1013493 `` |
| `` setMealEffectLifeArea(app.FieldDef.LIFE_AREA, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/setMealEffectLifeArea1013454 `` |
| `` setMealEffectLobby(app.DiningDef.LOBBY_MENU_ID) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/setMealEffectLobby1013455 `` |
| `` saveMealEffect() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.FacilityDining/methods/saveMealEffect1013464 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _SettingData `` → `` app.user_data.FacilityDiningSetting `` | `` Private `` | `` /app.FacilityDining/fields/_SettingData `` |
| `` <MealInfo>k__BackingField `` → `` app.cMealMySetUse `` | `` Private `` | `` /app.FacilityDining/fields/<MealInfo>k__BackingField `` |
| `` <_LifeAreaMealEffect>k__BackingField `` → `` app.cMealEffect `` | `` Private `` | `` /app.FacilityDining/fields/<_LifeAreaMealEffect>k__BackingField `` |
| `` _IsMealEffectSet `` → `` System.Boolean `` | `` Private `` | `` /app.FacilityDining/fields/_IsMealEffectSet `` |

## `` app.FacilityDining.<>c__DisplayClass65_0 ``

类型 `` /app.FacilityDining.<>c__DisplayClass65_0 ``　父类 `` System.Object ``　标志 `` Public \| NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <execute>g__end\|3() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` Private \| FamANDAssem \| HideBySig `` | `` /app.FacilityDining.<>c__DisplayClass65_0/methods/<execute>g__end\|31184480 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` level `` → `` System.Int32 `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.FacilityDining.<>c__DisplayClass65_0/fields/level `` |
| `` mealEffect `` → `` app.cMealEffect `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.FacilityDining.<>c__DisplayClass65_0/fields/mealEffect `` |

## `` app.user_data.FacilityDiningSetting ``

类型 `` /app.user_data.FacilityDiningSetting ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getAddFoodsTable(app.MealDef.SLOT_TYPE, app.MealDef.PORTABLE_FOOD) `` → `` app.ItemDef.ID[] `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.FacilityDiningSetting/methods/getAddFoodsTable459791 `` |
| `` get_FoodData() `` → `` app.user_data.FoodData `` | 实例 · 同址 1015 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FacilityDiningSetting/methods/get_FoodData459764 `` |
| `` get_MealData() `` → `` app.user_data.MealData `` | 实例 · 同址 1459 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FacilityDiningSetting/methods/get_MealData459763 `` |
| `` get_MealSkillData() `` → `` app.user_data.MealSkillData `` | 实例 · 同址 3086 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FacilityDiningSetting/methods/get_MealSkillData459762 `` |
| `` get_MealSkillRandomTable() `` → `` app.user_data.MealSkillRandomTable `` | 实例 · 同址 471 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FacilityDiningSetting/methods/get_MealSkillRandomTable459769 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _MealData `` → `` app.user_data.MealData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealData `` |
| `` _FoodData `` → `` app.user_data.FoodData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_FoodData `` |
| `` _MealSkill `` → `` app.user_data.MealSkillData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealSkill `` |
| `` _MealSkillRandomTable `` → `` app.user_data.MealSkillRandomTable `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealSkillRandomTable `` |
| `` _MealDataLifeArea `` → `` app.user_data.MealDataLifeArea `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealDataLifeArea `` |
| `` _MealDataLobby `` → `` app.user_data.MealDataLobby `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_MealDataLobby `` |
| `` _FoodSelectData `` → `` app.user_data.FoodSelectData `` | `` Private \| ExposeMember `` | `` /app.user_data.FacilityDiningSetting/fields/_FoodSelectData `` |

## `` app.user_data.FoodSelectData ``

类型 `` /app.user_data.FoodSelectData ``　父类 `` via.UserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getUseData(System.Int32) `` → `` app.user_data.FoodSelectData.Data `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.FoodSelectData/methods/getUseData459760 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Values `` → `` app.user_data.FoodSelectData.Data[] `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodSelectData/fields/Values `` |

## `` app.user_data.FoodSelectData.Data ``

类型 `` /app.user_data.FoodSelectData.Data ``　父类 `` System.Object ``　标志 `` NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _HunterRank `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodSelectData.Data/fields/_HunterRank `` |
| `` _Attack `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodSelectData.Data/fields/_Attack `` |
| `` _Defence `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodSelectData.Data/fields/_Defence `` |
| `` _AttrResist `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodSelectData.Data/fields/_AttrResist `` |

## `` app.user_data.FoodData ``

类型 `` /app.user_data.FoodData ``　父类 `` ace.user_data.ExcelUserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValues() `` → `` System.Collections.Generic.List`1<app.user_data.FoodData.cData> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.FoodData/methods/getValues458945 `` |
| `` getDataByIndex(System.Int32) `` → `` app.user_data.FoodData.cData `` | 实例 · 同址 351 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.FoodData/methods/getDataByIndex458947 `` |

## `` app.user_data.MealData ``

类型 `` /app.user_data.MealData ``　父类 `` ace.user_data.ExcelUserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValues() `` → `` System.Collections.Generic.List`1<app.user_data.MealData.cData> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.MealData/methods/getValues458815 `` |
| `` getDataByIndex(System.Int32) `` → `` app.user_data.MealData.cData `` | 实例 · 同址 351 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.MealData/methods/getDataByIndex458817 `` |

## `` app.user_data.MealSkillData ``

类型 `` /app.user_data.MealSkillData ``　父类 `` ace.user_data.ExcelUserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValues() `` → `` System.Collections.Generic.List`1<app.user_data.MealSkillData.cData> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.MealSkillData/methods/getValues372383 `` |
| `` getDataByFixedId(System.Int32) `` → `` app.user_data.MealSkillData.cData `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| Virtual \| HideBySig \| NewSlot `` | `` /app.user_data.MealSkillData/methods/getDataByFixedId372386 `` |

## `` app.user_data.MealSkillRandomTable ``

类型 `` /app.user_data.MealSkillRandomTable ``　父类 `` ace.user_data.ExcelUserData ``　标志 `` Public \| BeforeFieldInit \| Finalize \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getValues() `` → `` System.Collections.Generic.List`1<app.user_data.MealSkillRandomTable.cData> `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.MealSkillRandomTable/methods/getValues459719 `` |
| `` getDataByIndex(System.Int32) `` → `` app.user_data.MealSkillRandomTable.cData `` | 实例 · 同址 351 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.MealSkillRandomTable/methods/getDataByIndex459721 `` |
| `` getDataNum() `` → `` System.Int32 `` | 实例 · 同址 360 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.user_data.MealSkillRandomTable/methods/getDataNum459720 `` |

## `` app.user_data.MealData.cData ``

类型 `` /app.user_data.MealData.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_RandomTable() `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | 实例 · 同址 3086 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealData.cData/methods/get_RandomTable458701 `` |
| `` get_MealSkill() `` → `` app.MealDef.SKILL[] `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealData.cData/methods/get_MealSkill458699 `` |
| `` get_PortableFoodType() `` → `` app.MealDef.PORTABLE_FOOD `` | 实例 · 同址 166 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealData.cData/methods/get_PortableFoodType458691 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_Index `` |
| `` _PortableFoodType `` → `` app.MealDef.PORTABLE_FOOD_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_PortableFoodType `` |
| `` <PortableFoodType>k__BackingField `` → `` app.MealDef.PORTABLE_FOOD `` | `` Private `` | `` /app.user_data.MealData.cData/fields/<PortableFoodType>k__BackingField `` |
| `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_RandomTable `` |
| `` _MealSkill `` → `` app.MealDef.SKILL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_MealSkill `` |
| `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL[] `` | `` Private `` | `` /app.user_data.MealData.cData/fields/<MealSkill>k__BackingField `` |
| `` _Time `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_Time `` |
| `` _Health `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_Health `` |
| `` _Stamina `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_Stamina `` |
| `` _Attack `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_Attack `` |
| `` _Defence `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_Defence `` |
| `` _AttrResist `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealData.cData/fields/_AttrResist `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MealSkill `` | getter `` get_MealSkill `` · setter `` set_MealSkill `` | `` /app.user_data.MealData.cData/properties/MealSkill `` |
| `` PortableFoodType `` | getter `` get_PortableFoodType `` · setter `` set_PortableFoodType `` | `` /app.user_data.MealData.cData/properties/PortableFoodType `` |

## `` app.user_data.FoodData.cData ``

类型 `` /app.user_data.FoodData.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_RandomTable() `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FoodData.cData/methods/get_RandomTable458834 `` |
| `` get_MealSkill() `` → `` app.MealDef.SKILL `` | 实例 · 同址 254 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FoodData.cData/methods/get_MealSkill458832 `` |
| `` get_ItemId() `` → `` app.ItemDef.ID `` | 实例 · 同址 1385 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.FoodData.cData/methods/get_ItemId458824 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_Index `` |
| `` _ItemId `` → `` app.ItemDef.ID_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_ItemId `` |
| `` <ItemId>k__BackingField `` → `` app.ItemDef.ID `` | `` Private `` | `` /app.user_data.FoodData.cData/fields/<ItemId>k__BackingField `` |
| `` _IsMain `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_IsMain `` |
| `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_RandomTable `` |
| `` _MealSkill `` → `` app.MealDef.SKILL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_MealSkill `` |
| `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL `` | `` Private `` | `` /app.user_data.FoodData.cData/fields/<MealSkill>k__BackingField `` |
| `` _Time `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_Time `` |
| `` _Health `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_Health `` |
| `` _Stamina `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_Stamina `` |
| `` _Attack `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_Attack `` |
| `` _Defence `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_Defence `` |
| `` _AttrResist `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.FoodData.cData/fields/_AttrResist `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MealSkill `` | getter `` get_MealSkill `` · setter `` set_MealSkill `` | `` /app.user_data.FoodData.cData/properties/MealSkill `` |
| `` ItemId `` | getter `` get_ItemId `` · setter `` set_ItemId `` | `` /app.user_data.FoodData.cData/properties/ItemId `` |

## `` app.user_data.MealDataLifeArea.cData ``

类型 `` /app.user_data.MealDataLifeArea.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _LifeArea `` → `` app.FieldDef.LIFE_AREA_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLifeArea.cData/fields/_LifeArea `` |
| `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLifeArea.cData/fields/_RandomTable `` |
| `` _MealSkill `` → `` app.MealDef.SKILL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLifeArea.cData/fields/_MealSkill `` |
| `` _EffectiveMinutes `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLifeArea.cData/fields/_EffectiveMinutes `` |

## `` app.user_data.MealDataLobby.cData ``

类型 `` /app.user_data.MealDataLobby.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _LobbyDiningMenuId `` → `` app.DiningDef.LOBBY_MENU_ID_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLobby.cData/fields/_LobbyDiningMenuId `` |
| `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLobby.cData/fields/_RandomTable `` |
| `` _MealSkill `` → `` app.MealDef.SKILL_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLobby.cData/fields/_MealSkill `` |
| `` _Ticket `` → `` app.ItemDef.ID_Fixed[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealDataLobby.cData/fields/_Ticket `` |

## `` app.user_data.MealSkillData.cData ``

类型 `` /app.user_data.MealSkillData.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Name() `` → `` System.Guid `` | 实例 · 同址 100 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealSkillData.cData/methods/get_Name372394 `` |
| `` get_MealSkill() `` → `` app.MealDef.SKILL `` | 实例 · 同址 254 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealSkillData.cData/methods/get_MealSkill372392 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_Index `` |
| `` _MealSkill `` → `` app.MealDef.SKILL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_MealSkill `` |
| `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL `` | `` Private `` | `` /app.user_data.MealSkillData.cData/fields/<MealSkill>k__BackingField `` |
| `` _Name `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_Name `` |
| `` _Explain `` → `` System.Guid `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_Explain `` |
| `` _FreePram `` → `` System.Int32[] `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillData.cData/fields/_FreePram `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MealSkill `` | getter `` get_MealSkill `` · setter `` set_MealSkill `` | `` /app.user_data.MealSkillData.cData/properties/MealSkill `` |

## `` app.user_data.MealSkillRandomTable.cData ``

类型 `` /app.user_data.MealSkillRandomTable.cData ``　父类 `` ace.user_data.ExcelUserData.cData ``　标志 `` NestedPublic \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_RandomTable() `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` | 实例 · 同址 804 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealSkillRandomTable.cData/methods/get_RandomTable459602 `` |
| `` get_RandomValue() `` → `` System.Int32 `` | 实例 · 同址 185 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealSkillRandomTable.cData/methods/get_RandomValue459610 `` |
| `` get_MealSkill() `` → `` app.MealDef.SKILL `` | 实例 · 同址 1385 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.user_data.MealSkillRandomTable.cData/methods/get_MealSkill459603 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Index `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_Index `` |
| `` _RandomTable `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_RandomTable `` |
| `` _RandomValue `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_RandomValue `` |
| `` _MealSkill `` → `` app.MealDef.SKILL_Fixed `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_MealSkill `` |
| `` <MealSkill>k__BackingField `` → `` app.MealDef.SKILL `` | `` Private `` | `` /app.user_data.MealSkillRandomTable.cData/fields/<MealSkill>k__BackingField `` |
| `` _Health `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_Health `` |
| `` _Stamina `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_Stamina `` |
| `` _Attack `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_Attack `` |
| `` _Defence `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_Defence `` |
| `` _AttrResist `` → `` System.Int32 `` | `` Private \| ExposeMember `` | `` /app.user_data.MealSkillRandomTable.cData/fields/_AttrResist `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MealSkill `` | getter `` get_MealSkill `` · setter `` set_MealSkill `` | `` /app.user_data.MealSkillRandomTable.cData/properties/MealSkill `` |

## `` app.MealDef.SLOT_TYPE ``

类型 `` /app.MealDef.SLOT_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.SLOT_TYPE/fields/value__ `` |
| `` BASE_FOOD `` → `` app.MealDef.SLOT_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SLOT_TYPE/fields/BASE_FOOD `` |
| `` ADD_00 `` → `` app.MealDef.SLOT_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SLOT_TYPE/fields/ADD_00 `` |
| `` ADD_01 `` → `` app.MealDef.SLOT_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SLOT_TYPE/fields/ADD_01 `` |
| `` SLOT_NUM `` → `` app.MealDef.SLOT_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SLOT_TYPE/fields/SLOT_NUM `` |

## `` app.MealDef.PORTABLE_FOOD ``

类型 `` /app.MealDef.PORTABLE_FOOD ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.PORTABLE_FOOD/fields/value__ `` |
| `` INVALID `` → `` app.MealDef.PORTABLE_FOOD `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD/fields/INVALID `` |
| `` TYPE_00 `` → `` app.MealDef.PORTABLE_FOOD `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD/fields/TYPE_00 `` |
| `` TYPE_01 `` → `` app.MealDef.PORTABLE_FOOD `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD/fields/TYPE_01 `` |
| `` TYPE_02 `` → `` app.MealDef.PORTABLE_FOOD `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD/fields/TYPE_02 `` |
| `` MAX `` → `` app.MealDef.PORTABLE_FOOD `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD/fields/MAX `` |

## `` app.MealDef.RANDOM_SKILL_TBL ``

类型 `` /app.MealDef.RANDOM_SKILL_TBL ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/value__ `` |
| `` INVALID `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/INVALID `` |
| `` TBL0 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL0 `` |
| `` TBL1 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL1 `` |
| `` TBL2 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL2 `` |
| `` TBL3 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL3 `` |
| `` TBL4 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL4 `` |
| `` TBL5 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL5 `` |
| `` TBL6 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL6 `` |
| `` TBL7 `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/TBL7 `` |
| `` MAX `` → `` app.MealDef.RANDOM_SKILL_TBL `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL/fields/MAX `` |

## `` app.MealDef.SKILL ``

类型 `` /app.MealDef.SKILL ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.SKILL/fields/value__ `` |
| `` NONE `` → `` app.MealDef.SKILL `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/NONE `` |
| `` SKILL_003 `` → `` app.MealDef.SKILL `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_003 `` |
| `` SKILL_004 `` → `` app.MealDef.SKILL `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_004 `` |
| `` SKILL_005 `` → `` app.MealDef.SKILL `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_005 `` |
| `` SKILL_006 `` → `` app.MealDef.SKILL `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_006 `` |
| `` SKILL_007 `` → `` app.MealDef.SKILL `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_007 `` |
| `` SKILL_008 `` → `` app.MealDef.SKILL `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_008 `` |
| `` SKILL_009 `` → `` app.MealDef.SKILL `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_009 `` |
| `` SKILL_010 `` → `` app.MealDef.SKILL `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_010 `` |
| `` SKILL_011 `` → `` app.MealDef.SKILL `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_011 `` |
| `` SKILL_012 `` → `` app.MealDef.SKILL `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_012 `` |
| `` SKILL_013 `` → `` app.MealDef.SKILL `` = `` 11 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_013 `` |
| `` SKILL_014 `` → `` app.MealDef.SKILL `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_014 `` |
| `` SKILL_015 `` → `` app.MealDef.SKILL `` = `` 13 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_015 `` |
| `` SKILL_016 `` → `` app.MealDef.SKILL `` = `` 14 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_016 `` |
| `` SKILL_017 `` → `` app.MealDef.SKILL `` = `` 15 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_017 `` |
| `` SKILL_018 `` → `` app.MealDef.SKILL `` = `` 16 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_018 `` |
| `` SKILL_019 `` → `` app.MealDef.SKILL `` = `` 17 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_019 `` |
| `` SKILL_020 `` → `` app.MealDef.SKILL `` = `` 18 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_020 `` |
| `` SKILL_021 `` → `` app.MealDef.SKILL `` = `` 19 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_021 `` |
| `` SKILL_022 `` → `` app.MealDef.SKILL `` = `` 20 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_022 `` |
| `` SKILL_023 `` → `` app.MealDef.SKILL `` = `` 21 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_023 `` |
| `` SKILL_024 `` → `` app.MealDef.SKILL `` = `` 22 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_024 `` |
| `` SKILL_025 `` → `` app.MealDef.SKILL `` = `` 23 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_025 `` |
| `` SKILL_026 `` → `` app.MealDef.SKILL `` = `` 24 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_026 `` |
| `` SKILL_027 `` → `` app.MealDef.SKILL `` = `` 25 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_027 `` |
| `` SKILL_028 `` → `` app.MealDef.SKILL `` = `` 26 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_028 `` |
| `` SKILL_029 `` → `` app.MealDef.SKILL `` = `` 27 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_029 `` |
| `` SKILL_030 `` → `` app.MealDef.SKILL `` = `` 28 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_030 `` |
| `` SKILL_031 `` → `` app.MealDef.SKILL `` = `` 29 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_031 `` |
| `` SKILL_032 `` → `` app.MealDef.SKILL `` = `` 30 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_032 `` |
| `` SKILL_033 `` → `` app.MealDef.SKILL `` = `` 31 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_033 `` |
| `` SKILL_034 `` → `` app.MealDef.SKILL `` = `` 32 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_034 `` |
| `` SKILL_035 `` → `` app.MealDef.SKILL `` = `` 33 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_035 `` |
| `` SKILL_036 `` → `` app.MealDef.SKILL `` = `` 34 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_036 `` |
| `` SKILL_037 `` → `` app.MealDef.SKILL `` = `` 35 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_037 `` |
| `` SKILL_038 `` → `` app.MealDef.SKILL `` = `` 36 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_038 `` |
| `` SKILL_039 `` → `` app.MealDef.SKILL `` = `` 37 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_039 `` |
| `` SKILL_040 `` → `` app.MealDef.SKILL `` = `` 38 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_040 `` |
| `` SKILL_041 `` → `` app.MealDef.SKILL `` = `` 39 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/SKILL_041 `` |
| `` MAX `` → `` app.MealDef.SKILL `` = `` 40 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL/fields/MAX `` |

## `` app.ItemDef.ID ``

类型 `` /app.ItemDef.ID ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ItemDef.ID/fields/value__ `` |
| `` INVALID `` → `` app.ItemDef.ID `` = `` 4294967295 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemDef.ID/fields/INVALID `` |
| `` NONE `` → `` app.ItemDef.ID `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemDef.ID/fields/NONE `` |

## `` app.MealDef.PORTABLE_FOOD_Fixed ``

类型 `` /app.MealDef.PORTABLE_FOOD_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.PORTABLE_FOOD_Fixed/fields/value__ `` |
| `` INVALID `` → `` app.MealDef.PORTABLE_FOOD_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD_Fixed/fields/INVALID `` |
| `` TYPE_00 `` → `` app.MealDef.PORTABLE_FOOD_Fixed `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD_Fixed/fields/TYPE_00 `` |
| `` TYPE_01 `` → `` app.MealDef.PORTABLE_FOOD_Fixed `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD_Fixed/fields/TYPE_01 `` |
| `` TYPE_02 `` → `` app.MealDef.PORTABLE_FOOD_Fixed `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD_Fixed/fields/TYPE_02 `` |
| `` MAX `` → `` app.MealDef.PORTABLE_FOOD_Fixed `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.PORTABLE_FOOD_Fixed/fields/MAX `` |

## `` app.MealDef.RANDOM_SKILL_TBL_Fixed ``

类型 `` /app.MealDef.RANDOM_SKILL_TBL_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/value__ `` |
| `` INVALID `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/INVALID `` |
| `` TBL0 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL0 `` |
| `` TBL1 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL1 `` |
| `` TBL2 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL2 `` |
| `` TBL3 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL3 `` |
| `` TBL4 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL4 `` |
| `` TBL5 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL5 `` |
| `` TBL6 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL6 `` |
| `` TBL7 `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/TBL7 `` |
| `` MAX `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.RANDOM_SKILL_TBL_Fixed/fields/MAX `` |

## `` app.MealDef.SKILL_Fixed ``

类型 `` /app.MealDef.SKILL_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.MealDef.SKILL_Fixed/fields/value__ `` |
| `` NONE `` → `` app.MealDef.SKILL_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/NONE `` |
| `` SKILL_003 `` → `` app.MealDef.SKILL_Fixed `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_003 `` |
| `` SKILL_004 `` → `` app.MealDef.SKILL_Fixed `` = `` 5 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_004 `` |
| `` SKILL_005 `` → `` app.MealDef.SKILL_Fixed `` = `` 6 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_005 `` |
| `` SKILL_006 `` → `` app.MealDef.SKILL_Fixed `` = `` 7 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_006 `` |
| `` SKILL_007 `` → `` app.MealDef.SKILL_Fixed `` = `` 8 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_007 `` |
| `` SKILL_008 `` → `` app.MealDef.SKILL_Fixed `` = `` 9 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_008 `` |
| `` SKILL_009 `` → `` app.MealDef.SKILL_Fixed `` = `` 10 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_009 `` |
| `` SKILL_010 `` → `` app.MealDef.SKILL_Fixed `` = `` 11 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_010 `` |
| `` SKILL_011 `` → `` app.MealDef.SKILL_Fixed `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_011 `` |
| `` SKILL_012 `` → `` app.MealDef.SKILL_Fixed `` = `` 13 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_012 `` |
| `` SKILL_013 `` → `` app.MealDef.SKILL_Fixed `` = `` 14 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_013 `` |
| `` SKILL_014 `` → `` app.MealDef.SKILL_Fixed `` = `` 15 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_014 `` |
| `` SKILL_015 `` → `` app.MealDef.SKILL_Fixed `` = `` 16 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_015 `` |
| `` SKILL_016 `` → `` app.MealDef.SKILL_Fixed `` = `` 17 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_016 `` |
| `` SKILL_017 `` → `` app.MealDef.SKILL_Fixed `` = `` 18 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_017 `` |
| `` SKILL_018 `` → `` app.MealDef.SKILL_Fixed `` = `` 19 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_018 `` |
| `` SKILL_019 `` → `` app.MealDef.SKILL_Fixed `` = `` 20 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_019 `` |
| `` SKILL_020 `` → `` app.MealDef.SKILL_Fixed `` = `` 21 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_020 `` |
| `` SKILL_021 `` → `` app.MealDef.SKILL_Fixed `` = `` 22 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_021 `` |
| `` SKILL_022 `` → `` app.MealDef.SKILL_Fixed `` = `` 23 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_022 `` |
| `` SKILL_023 `` → `` app.MealDef.SKILL_Fixed `` = `` 24 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_023 `` |
| `` SKILL_024 `` → `` app.MealDef.SKILL_Fixed `` = `` 25 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_024 `` |
| `` SKILL_025 `` → `` app.MealDef.SKILL_Fixed `` = `` 26 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_025 `` |
| `` SKILL_026 `` → `` app.MealDef.SKILL_Fixed `` = `` 27 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_026 `` |
| `` SKILL_027 `` → `` app.MealDef.SKILL_Fixed `` = `` 28 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_027 `` |
| `` SKILL_028 `` → `` app.MealDef.SKILL_Fixed `` = `` 29 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_028 `` |
| `` SKILL_029 `` → `` app.MealDef.SKILL_Fixed `` = `` 30 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_029 `` |
| `` SKILL_030 `` → `` app.MealDef.SKILL_Fixed `` = `` 31 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_030 `` |
| `` SKILL_031 `` → `` app.MealDef.SKILL_Fixed `` = `` 32 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_031 `` |
| `` SKILL_032 `` → `` app.MealDef.SKILL_Fixed `` = `` 33 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_032 `` |
| `` SKILL_033 `` → `` app.MealDef.SKILL_Fixed `` = `` 34 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_033 `` |
| `` SKILL_034 `` → `` app.MealDef.SKILL_Fixed `` = `` 35 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_034 `` |
| `` SKILL_035 `` → `` app.MealDef.SKILL_Fixed `` = `` 36 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_035 `` |
| `` SKILL_036 `` → `` app.MealDef.SKILL_Fixed `` = `` 37 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_036 `` |
| `` SKILL_037 `` → `` app.MealDef.SKILL_Fixed `` = `` 38 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_037 `` |
| `` SKILL_038 `` → `` app.MealDef.SKILL_Fixed `` = `` 39 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_038 `` |
| `` SKILL_039 `` → `` app.MealDef.SKILL_Fixed `` = `` 41 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_039 `` |
| `` SKILL_040 `` → `` app.MealDef.SKILL_Fixed `` = `` 42 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_040 `` |
| `` SKILL_041 `` → `` app.MealDef.SKILL_Fixed `` = `` 43 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/SKILL_041 `` |
| `` MAX `` → `` app.MealDef.SKILL_Fixed `` = `` 40 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.MealDef.SKILL_Fixed/fields/MAX `` |

## `` app.ItemDef.ID_Fixed ``

类型 `` /app.ItemDef.ID_Fixed ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` value__ `` → `` System.Int32 `` | `` FamANDAssem \| Family \| SpecialName \| RTSpecialName \| ExposeMember `` | `` /app.ItemDef.ID_Fixed/fields/value__ `` |
| `` INVALID `` → `` app.ItemDef.ID_Fixed `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemDef.ID_Fixed/fields/INVALID `` |
| `` NONE `` → `` app.ItemDef.ID_Fixed `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemDef.ID_Fixed/fields/NONE `` |

## `` app.MealDef ``

类型 `` /app.MealDef ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getSKILLFromFixed(app.MealDef.SKILL_Fixed, app.MealDef.SKILL) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/getSKILLFromFixed372401 `` |
| `` getFixedFromSKILL(app.MealDef.SKILL, app.MealDef.SKILL_Fixed) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/getFixedFromSKILL372402 `` |
| `` getPORTABLE_FOODFromFixed(app.MealDef.PORTABLE_FOOD_Fixed, app.MealDef.PORTABLE_FOOD) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/getPORTABLE_FOODFromFixed372403 `` |
| `` getFixedFromPORTABLE_FOOD(app.MealDef.PORTABLE_FOOD, app.MealDef.PORTABLE_FOOD_Fixed) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/getFixedFromPORTABLE_FOOD372404 `` |
| `` isValid(app.MealDef.SKILL) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/isValid372411 `` |
| `` Name(app.MealDef.SKILL) `` → `` System.Guid `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/Name372407 `` |
| `` Explain(app.MealDef.SKILL) `` → `` System.Guid `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/Explain372408 `` |
| `` Data(app.MealDef.SKILL) `` → `` app.user_data.MealSkillData.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealDef/methods/Data372412 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` ADD_FOOD_NUM `` → `` System.Int32 `` | `` FamANDAssem \| Family \| Static `` | `` /app.MealDef/fields/ADD_FOOD_NUM `` |
| `` INVALID_FOOD_TYPE `` → `` System.Int32 `` | `` FamANDAssem \| Family \| Static `` | `` /app.MealDef/fields/INVALID_FOOD_TYPE `` |

## `` app.MealUtil ``

类型 `` /app.MealUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getMealSkillRandomTableData(app.MealDef.RANDOM_SKILL_TBL_Fixed, System.Func`2<app.user_data.MealSkillRandomTable.cData,System.Boolean>) `` → `` app.user_data.MealSkillRandomTable.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getMealSkillRandomTableData1202745 `` |
| `` getFoodDataFromItemId(app.ItemDef.ID) `` → `` app.user_data.FoodData.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getFoodDataFromItemId1202742 `` |
| `` getFoodDataIndexFromItemId(app.ItemDef.ID) `` → `` System.Int32 `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getFoodDataIndexFromItemId1202743 `` |
| `` isEnableSlot(app.MealDef.SLOT_TYPE) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/isEnableSlot1202740 `` |
| `` isEnableAddSlot(app.MealDef.SLOT_TYPE) `` → `` System.Boolean `` | 静态 · 同址 1 · `` Private \| Static \| HideBySig `` | `` /app.MealUtil/methods/isEnableAddSlot1202741 `` |
| `` getAddFood(app.MealDef.SLOT_TYPE, app.MealDef.PORTABLE_FOOD, System.Func`2<app.ItemDef.ID,System.Boolean>) `` → `` app.ItemDef.ID `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getAddFood1202744 `` |
| `` getMealDataLifeArea(app.FieldDef.LIFE_AREA) `` → `` app.user_data.MealDataLifeArea.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getMealDataLifeArea1202746 `` |
| `` getMealDataLobby(app.DiningDef.LOBBY_MENU_ID) `` → `` app.user_data.MealDataLobby.cData `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MealUtil/methods/getMealDataLobby1202747 `` |

## `` app.MealUtil.<>c__DisplayClass6_0 ``

类型 `` /app.MealUtil.<>c__DisplayClass6_0 ``　父类 `` System.Object ``　标志 `` Public \| NestedPublic \| Sealed \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <getMealSkillRandomTableData>b__0(app.user_data.MealSkillRandomTable.cData) `` → `` System.Boolean `` | 实例 · 同址 1 · `` Private \| FamANDAssem \| HideBySig `` | `` /app.MealUtil.<>c__DisplayClass6_0/methods/<getMealSkillRandomTableData>b__01202758 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isEnableDataFunc `` → `` System.Func`2<app.user_data.MealSkillRandomTable.cData,System.Boolean> `` | `` FamANDAssem \| Family `` | `` /app.MealUtil.<>c__DisplayClass6_0/fields/isEnableDataFunc `` |
| `` tableId `` → `` app.MealDef.RANDOM_SKILL_TBL_Fixed `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.MealUtil.<>c__DisplayClass6_0/fields/tableId `` |

## `` app.MealUtil.<>c ``

类型 `` /app.MealUtil.<>c ``　父类 `` System.Object ``　标志 `` Public \| NestedPublic \| Sealed \| Serializable \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <getMealSkillRandomTableData>b__6_1(app.user_data.MealSkillRandomTable.cData) `` → `` System.Int32 `` | 实例 · 同址 6 · `` Private \| FamANDAssem \| HideBySig `` | `` /app.MealUtil.<>c/methods/<getMealSkillRandomTableData>b__6_11202754 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <>9__6_1 `` → `` System.Func`2<app.user_data.MealSkillRandomTable.cData,System.Int32> `` | `` FamANDAssem \| Family \| Static `` | `` /app.MealUtil.<>c/fields/<>9__6_1 `` |

## `` app.FacilityUtil ``

类型 `` /app.FacilityUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` lotRandomData(System.Collections.Generic.List`1<!!0>, System.Func`2<!!0,System.Boolean>, System.Func`2<!!0,System.Int32>) `` → `` !!0 `` | 静态 · 无有效入口 · 未实例化泛型，SDK 查找会跳过；缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184982 `` |
| `` lotRandomData(System.Collections.Generic.List`1<System.ValueTuple`2<System.Int32,app.AccessoryJudgeUtil.ACCESSORY_RANK>>, System.Func`2<System.ValueTuple`2<System.Int32,app.AccessoryJudgeUtil.ACCESSORY_RANK>,System.Boolean>, System.Func`2<System.ValueTuple`2<System.Int32,app.AccessoryJudgeUtil.ACCESSORY_RANK>,System.Int32>) `` → `` System.ValueTuple`2<System.Int32,app.AccessoryJudgeUtil.ACCESSORY_RANK> `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184988 `` |
| `` lotRandomData(System.Collections.Generic.List`1<System.ValueTuple`2<System.Int32,app.EquipDef.ACCESSORY_ID>>, System.Func`2<System.ValueTuple`2<System.Int32,app.EquipDef.ACCESSORY_ID>,System.Boolean>, System.Func`2<System.ValueTuple`2<System.Int32,app.EquipDef.ACCESSORY_ID>,System.Int32>) `` → `` System.ValueTuple`2<System.Int32,app.EquipDef.ACCESSORY_ID> `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184989 `` |
| `` lotRandomData(System.Collections.Generic.List`1<System.ValueTuple`2<System.Int32,app.ItemDef.RARE>>, System.Func`2<System.ValueTuple`2<System.Int32,app.ItemDef.RARE>,System.Boolean>, System.Func`2<System.ValueTuple`2<System.Int32,app.ItemDef.RARE>,System.Int32>) `` → `` System.ValueTuple`2<System.Int32,app.ItemDef.RARE> `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184990 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.CollectionTable.cNumProbData>, System.Func`2<app.user_data.CollectionTable.cNumProbData,System.Boolean>, System.Func`2<app.user_data.CollectionTable.cNumProbData,System.Int32>) `` → `` app.user_data.CollectionTable.cNumProbData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184991 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.CollectionTable.cBonusProbData>, System.Func`2<app.user_data.CollectionTable.cBonusProbData,System.Boolean>, System.Func`2<app.user_data.CollectionTable.cBonusProbData,System.Int32>) `` → `` app.user_data.CollectionTable.cBonusProbData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184992 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.CollectionBonusItemData.cData>, System.Func`2<app.user_data.CollectionBonusItemData.cData,System.Boolean>, System.Func`2<app.user_data.CollectionBonusItemData.cData,System.Int32>) `` → `` app.user_data.CollectionBonusItemData.cData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184993 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.MealTimeDataLifeArea.TimeData>, System.Func`2<app.user_data.MealTimeDataLifeArea.TimeData,System.Boolean>, System.Func`2<app.user_data.MealTimeDataLifeArea.TimeData,System.Int32>) `` → `` app.user_data.MealTimeDataLifeArea.TimeData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184994 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.FoodSupply.cData>, System.Func`2<app.user_data.FoodSupply.cData,System.Boolean>, System.Func`2<app.user_data.FoodSupply.cData,System.Int32>) `` → `` app.user_data.FoodSupply.cData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184995 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.MoriverUtil.MoriverNum>, System.Func`2<app.MoriverUtil.MoriverNum,System.Boolean>, System.Func`2<app.MoriverUtil.MoriverNum,System.Int32>) `` → `` app.MoriverUtil.MoriverNum `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184996 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.PugeeItemData.cData>, System.Func`2<app.user_data.PugeeItemData.cData,System.Boolean>, System.Func`2<app.user_data.PugeeItemData.cData,System.Int32>) `` → `` app.user_data.PugeeItemData.cData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184997 `` |
| `` lotRandomData(System.Collections.Generic.List`1<System.Int32>, System.Func`2<System.Int32,System.Boolean>, System.Func`2<System.Int32,System.Int32>) `` → `` System.Int32 `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184998 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.MealSkillRandomTable.cData>, System.Func`2<app.user_data.MealSkillRandomTable.cData,System.Boolean>, System.Func`2<app.user_data.MealSkillRandomTable.cData,System.Int32>) `` → `` app.user_data.MealSkillRandomTable.cData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1184999 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.MoriverSwopData.cData>, System.Func`2<app.user_data.MoriverSwopData.cData,System.Boolean>, System.Func`2<app.user_data.MoriverSwopData.cData,System.Int32>) `` → `` app.user_data.MoriverSwopData.cData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1185000 `` |
| `` lotRandomData(System.Collections.Generic.List`1<app.user_data.MoriverSharingData.cData>, System.Func`2<app.user_data.MoriverSharingData.cData,System.Boolean>, System.Func`2<app.user_data.MoriverSharingData.cData,System.Int32>) `` → `` app.user_data.MoriverSharingData.cData `` | 静态 · 无有效入口 · 缺少有效函数地址 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.FacilityUtil/methods/lotRandomData1185001 `` |

## `` app.cMealEffect ``

类型 `` /app.cMealEffect ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` copyFrom(app.user_data.MealData.cData, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/copyFrom493813 `` |
| `` copyFrom(app.user_data.MealDataLifeArea.cData, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/copyFrom493814 `` |
| `` copyFrom(app.user_data.MealDataLobby.cData, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/copyFrom493815 `` |
| `` copyFrom(app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/copyFrom493816 `` |
| `` copyFrom(app.net_packet.cPlMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/copyFrom493817 `` |
| `` addParam(app.user_data.FoodData.cData, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/addParam493818 `` |
| `` addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cMealEffect/methods/addRandomTableParam493819 `` |
| `` <addRandomTableParam>b__42_0(app.user_data.MealSkillRandomTable.cData) `` → `` System.Boolean `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cMealEffect/methods/<addRandomTableParam>b__42_0493827 `` |
| `` addRandomData(app.user_data.MealSkillRandomTable.cData) `` → `` System.Void `` | 实例 · 同址 1 · `` Private \| HideBySig `` | `` /app.cMealEffect/methods/addRandomData493820 `` |
| `` addSkill(app.MealDef.SKILL) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/addSkill493821 `` |
| `` getSkill(System.Int32) `` → `` app.MealDef.SKILL `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/getSkill493803 `` |
| `` getDurationSec() `` → `` System.Single `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/getDurationSec493811 `` |
| `` get_SkillFlag() `` → `` ace.Bitset`1<app.MealDef.SKILL> `` | 实例 · 同址 3086 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cMealEffect/methods/get_SkillFlag493804 `` |
| `` get_SkillEnabeFlag() `` → `` ace.Bitset`1<app.MealDef.SKILL> `` | 实例 · 同址 1459 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cMealEffect/methods/get_SkillEnabeFlag493806 `` |
| `` applySaveParam(app.savedata.cMealEffectParam) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/applySaveParam493822 `` |
| `` resetMealSkill() `` → `` System.Void `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cMealEffect/methods/resetMealSkill493823 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` SKILL_NUM `` → `` System.Int32 `` | `` FamANDAssem \| Family \| Static `` | `` /app.cMealEffect/fields/SKILL_NUM `` |
| `` SKILL_NUM_MAX `` → `` System.Int32 `` | `` FamANDAssem \| Family \| Static `` | `` /app.cMealEffect/fields/SKILL_NUM_MAX `` |
| `` _SkillEnum `` → `` app.MealDef.SKILL[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.cMealEffect/fields/_SkillEnum `` |
| `` <SkillFlag>k__BackingField `` → `` ace.Bitset`1<app.MealDef.SKILL> `` | `` Private `` | `` /app.cMealEffect/fields/<SkillFlag>k__BackingField `` |
| `` <SkillEnabeFlag>k__BackingField `` → `` ace.Bitset`1<app.MealDef.SKILL> `` | `` Private `` | `` /app.cMealEffect/fields/<SkillEnabeFlag>k__BackingField `` |
| `` _MaxHealthAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_MaxHealthAdd `` |
| `` _MaxStaminaAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_MaxStaminaAdd `` |
| `` _AttackAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_AttackAdd `` |
| `` _DefenceAdd `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_DefenceAdd `` |
| `` _AttrResistAdd `` → `` System.Single[] `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_AttrResistAdd `` |
| `` _DurationTimer `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cMealEffect/fields/_DurationTimer `` |
| `` <DurationSec>k__BackingField `` → `` System.Single `` | `` Private `` | `` /app.cMealEffect/fields/<DurationSec>k__BackingField `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` SkillFlag `` | getter `` get_SkillFlag `` · setter `` set_SkillFlag `` | `` /app.cMealEffect/properties/SkillFlag `` |
| `` SkillEnabeFlag `` | getter `` get_SkillEnabeFlag `` · setter `` set_SkillEnabeFlag `` | `` /app.cMealEffect/properties/SkillEnabeFlag `` |
| `` DurationSec `` | getter `` get_DurationSec `` · setter `` set_DurationSec `` | `` /app.cMealEffect/properties/DurationSec `` |

## `` ace.Bitset`1<app.MealDef.SKILL> ``

类型 `` /ace.Bitset`1<app.MealDef.SKILL> ``　父类 `` ace.Bitset ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

## `` ace.Bitset ``

类型 `` /ace.Bitset ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` isOn(System.Int32) `` → `` System.Boolean `` | 实例 · 同址 4 · `` FamANDAssem \| Family \| HideBySig `` | `` /ace.Bitset/methods/isOn1400 `` |
| `` isOn(System.UInt32) `` → `` System.Boolean `` | 实例 · 同址 4 · `` FamANDAssem \| Family \| HideBySig `` | `` /ace.Bitset/methods/isOn1401 `` |
| `` get_Raw() `` → `` System.UInt32[] `` | 实例 · 同址 3398 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.Bitset/methods/get_Raw1389 `` |
| `` get_Length() `` → `` System.Int32 `` | 实例 · 同址 1385 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /ace.Bitset/methods/get_Length1388 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _Value `` → `` System.UInt32[] `` | `` Private \| ExposeMember `` | `` /ace.Bitset/fields/_Value `` |
| `` _MaxElement `` → `` System.Int32 `` | `` Family \| ExposeMember `` | `` /ace.Bitset/fields/_MaxElement `` |

## `` app.ItemDef ``

类型 `` /app.ItemDef ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getIDFromFixed(app.ItemDef.ID_Fixed, app.ItemDef.ID) `` → `` System.Boolean `` | 静态 · 同址 1 · P2 `` ByRef `` · `` Out `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ItemDef/methods/getIDFromFixed733018 `` |
| `` isValid(app.ItemDef.ID) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ItemDef/methods/isValid733054 `` |

## `` app.ItemUtil ``

类型 `` /app.ItemUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getItemNum(app.ItemDef.ID, app.ItemUtil.STOCK_TYPE) `` → `` System.Int16 `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.ItemUtil/methods/getItemNum732964 `` |

## `` app.ItemUtil.STOCK_TYPE ``

类型 `` /app.ItemUtil.STOCK_TYPE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` POUCH `` → `` app.ItemUtil.STOCK_TYPE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemUtil.STOCK_TYPE/fields/POUCH `` |
| `` BOX `` → `` app.ItemUtil.STOCK_TYPE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemUtil.STOCK_TYPE/fields/BOX `` |
| `` BOTH `` → `` app.ItemUtil.STOCK_TYPE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemUtil.STOCK_TYPE/fields/BOTH `` |
| `` BOTH_POUCH_BOX `` → `` app.ItemUtil.STOCK_TYPE `` = `` 3 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemUtil.STOCK_TYPE/fields/BOTH_POUCH_BOX `` |
| `` BOTH_BOX_POUCH `` → `` app.ItemUtil.STOCK_TYPE `` = `` 4 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.ItemUtil.STOCK_TYPE/fields/BOTH_BOX_POUCH `` |

## `` app.MessageUtil ``

类型 `` /app.MessageUtil ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getMealSkillName(app.MealDef.SKILL) `` → `` System.Guid `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MessageUtil/methods/getMealSkillName1203078 `` |
| `` getText(System.Guid, System.Int32) `` → `` System.String `` | 静态 · 同址 1 · P1 `` ByRef `` · `` In ``，P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MessageUtil/methods/getText1203049 `` |
| `` getText(System.Guid, via.Language, System.Int32) `` → `` System.String `` | 静态 · 同址 1 · P1 `` ByRef `` · `` In ``，P3 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /app.MessageUtil/methods/getText1203050 `` |

## `` via.gui.message ``

类型 `` /via.gui.message ``　父类 `` System.Object ``　标志 `` Public \| Abstract \| Sealed \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get(System.Guid) `` → `` System.String `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /via.gui.message/methods/get1001168 `` |
| `` get(System.Guid, via.Language) `` → `` System.String `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /via.gui.message/methods/get1001169 `` |
| `` isExistGuid(System.Guid) `` → `` System.Boolean `` | 静态 · 同址 1 · `` FamANDAssem \| Family \| Static \| HideBySig `` | `` /via.gui.message/methods/isExistGuid1001177 `` |

## `` via.Language ``

类型 `` /via.Language ``　父类 `` System.Enum ``　标志 `` Public \| Sealed \| LocalHeap \| NativeType \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` SimplelifiedChinese `` → `` via.Language `` = `` 13 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.Language/fields/SimplelifiedChinese `` |
| `` TransitionalChinese `` → `` via.Language `` = `` 12 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.Language/fields/TransitionalChinese `` |
| `` English `` → `` via.Language `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /via.Language/fields/English `` |

## `` ace.GAElement`1<app.PlayerManager> ``

类型 `` /ace.GAElement`1<app.PlayerManager> ``　父类 `` ace.GAElementBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Instance() `` → `` app.PlayerManager `` | 静态 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| Static \| HideBySig \| SpecialName `` | `` /ace.GAElement`1<app.PlayerManager>/methods/get_Instance439060 `` |

## `` app.PlayerManager ``

类型 `` /app.PlayerManager ``　父类 `` ace.GAElement`1<app.PlayerManager> ``　标志 `` Public \| BeforeFieldInit \| NativeCtor \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getMasterPlayer() `` → `` app.cPlayerManageInfo `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/getMasterPlayer446403 `` |
| `` getMasterPlayerInfo() `` → `` app.cPlayerManageInfo `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.PlayerManager/methods/getMasterPlayerInfo446404 `` |

## `` app.cPlayerManageInfo ``

类型 `` /app.cPlayerManageInfo ``　父类 `` System.Object ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_Character() `` → `` app.HunterCharacter `` | 实例 · 同址 2144 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cPlayerManageInfo/methods/get_Character525427 `` |

## `` app.HunterCharacter ``

类型 `` /app.HunterCharacter ``　父类 `` app.CharacterBase ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_HunterStatus() `` → `` app.cHunterStatus `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_HunterStatus730703 `` |
| `` get_IsMaster() `` → `` System.Boolean `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.HunterCharacter/methods/get_IsMaster730691 `` |

## `` app.cHunterStatus ``

类型 `` /app.cHunterStatus ``　父类 `` ace.cNonCycleTypeObject ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` get_MealEffect() `` → `` app.cHunterMealEffect `` | 实例 · 同址 473 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_MealEffect494262 `` |
| `` get_IsMaster() `` → `` System.Boolean `` | 实例 · 同址 17 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig \| SpecialName `` | `` /app.cHunterStatus/methods/get_IsMaster494268 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _MealEffect `` → `` app.cHunterMealEffect `` | `` Private \| ExposeMember `` | `` /app.cHunterStatus/fields/_MealEffect `` |

## `` app.cHunterMealEffect ``

类型 `` /app.cHunterMealEffect ``　父类 `` ace.cNonCycleTypeObject ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setMealEffect(app.cMealEffect, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterMealEffect/methods/setMealEffect493886 `` |
| `` setNetMealEffect(app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterMealEffect/methods/setNetMealEffect493897 `` |
| `` isActiveSkill(app.MealDef.SKILL) `` → `` System.Boolean `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.cHunterMealEffect/methods/isActiveSkill493898 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` _MealEffect `` → `` app.cMealEffect `` | `` Private \| ExposeMember `` | `` /app.cHunterMealEffect/fields/_MealEffect `` |
| `` <Status>k__BackingField `` → `` app.cHunterStatus `` | `` Private `` | `` /app.cHunterMealEffect/fields/<Status>k__BackingField `` |
| `` _IsEffectActive `` → `` System.Boolean `` | `` Private \| ExposeMember `` | `` /app.cHunterMealEffect/fields/_IsEffectActive `` |
| `` _DurationTimer `` → `` System.Single `` | `` Private \| ExposeMember `` | `` /app.cHunterMealEffect/fields/_DurationTimer `` |

| 属性 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` Status `` | getter `` get_Status `` · setter `` set_Status `` | `` /app.cHunterMealEffect/properties/Status `` |

## `` app.savedata.cDiningParam ``

类型 `` /app.savedata.cDiningParam ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` getMealEffect() `` → `` app.cMealEffect `` | 实例 · 同址 1 · 未导出 params，需核对零参 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cDiningParam/methods/getMealEffect502661 `` |
| `` setMealEffect(app.cMealEffect, System.Single) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.savedata.cDiningParam/methods/setMealEffect502659 `` |

## `` app.savedata.cMealEffectParam ``

类型 `` /app.savedata.cMealEffectParam ``　父类 `` ace.cSaveDataParam ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` SkillEnum `` → `` System.Int32[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.savedata.cMealEffectParam/fields/SkillEnum `` |

## `` app.net_packet.cPlMealEffect ``

类型 `` /app.net_packet.cPlMealEffect ``　父类 `` app.net_packet.cPlBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` MealSkill `` → `` System.Byte[] `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.net_packet.cPlMealEffect/fields/MealSkill `` |
| `` IsEnableMealSkill `` → `` System.Byte `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.net_packet.cPlMealEffect/fields/IsEnableMealSkill `` |

## `` app.GUI090201.MODE ``

类型 `` /app.GUI090201.MODE ``　父类 `` System.Enum ``　标志 `` NestedPublic \| Sealed \| LocalHeap \| ManagedVTable ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` RESULT `` → `` app.GUI090201.MODE `` = `` 0 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090201.MODE/fields/RESULT `` |
| `` CURRENT_STATUS `` → `` app.GUI090201.MODE `` = `` 1 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090201.MODE/fields/CURRENT_STATUS `` |
| `` DEMO `` → `` app.GUI090201.MODE `` = `` 2 `` | `` FamANDAssem \| Family \| Static \| Literal `` | `` /app.GUI090201.MODE/fields/DEMO `` |

## `` app.GUI090201 ``

类型 `` /app.GUI090201 ``　父类 `` app.GUIBaseApp ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setMealEffect(app.cMealEffect, System.Boolean) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090201/methods/setMealEffect825152 `` |
| `` setMode(app.GUI090201.MODE) `` → `` System.Void `` | 实例 · 同址 4 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090201/methods/setMode825154 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <_MealEffect>k__BackingField `` → `` app.cMealEffect `` | `` Private `` | `` /app.GUI090201/fields/<_MealEffect>k__BackingField `` |
| `` <_AddSkillList>k__BackingField `` → `` System.Collections.Generic.List`1<app.MealDef.SKILL> `` | `` Private `` | `` /app.GUI090201/fields/<_AddSkillList>k__BackingField `` |

## `` app.GUI090202 ``

类型 `` /app.GUI090202 ``　父类 `` app.GUIBaseApp ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setMealEffect(app.cMealEffect, app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · P2 `` Optional \| HasDefault `` · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI090202/methods/setMealEffect1195285 `` |

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` <_MealEffect>k__BackingField `` → `` app.cMealEffect `` | `` Private `` | `` /app.GUI090202/fields/<_MealEffect>k__BackingField `` |
| `` <_AddMealEffect>k__BackingField `` → `` app.cMealEffect `` | `` Private `` | `` /app.GUI090202/fields/<_AddMealEffect>k__BackingField `` |
| `` <_AddSkillList>k__BackingField `` → `` System.Collections.Generic.List`1<app.MealDef.SKILL> `` | `` Private `` | `` /app.GUI090202/fields/<_AddSkillList>k__BackingField `` |

## `` app.GUI080000 ``

类型 `` /app.GUI080000 ``　父类 `` app.GUIBaseApp ``　标志 `` Public \| BeforeFieldInit \| NativeCtor ``

| 字段 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` CurrentMealData `` → `` app.cMealEffect `` | `` FamANDAssem \| Family \| ExposeMember `` | `` /app.GUI080000/fields/CurrentMealData `` |

## `` app.GUI080000SkillPageBase ``

类型 `` /app.GUI080000SkillPageBase ``　父类 `` app.GUI080000PartsBase ``　标志 `` Public \| Abstract \| BeforeFieldInit \| LocalHeap ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setupMealSkill(app.cMealEffect) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI080000SkillPageBase/methods/setupMealSkill678702 `` |

## `` app.GUI080000MealSkillParts ``

类型 `` /app.GUI080000MealSkillParts ``　父类 `` app.GUI080000SkillPartsBase ``　标志 `` Public \| BeforeFieldInit \| LocalHeap \| ManagedVTable ``

| 方法 | 声明与核对信息 | JSON Pointer |
|---|---|---|
| `` setSkill(app.MealDef.SKILL) `` → `` System.Void `` | 实例 · 同址 1 · `` FamANDAssem \| Family \| HideBySig `` | `` /app.GUI080000MealSkillParts/methods/setSkill1194108 `` |
| `` setSkill(app.EquipDef.EquipSkillInfo) `` → `` System.Void `` | 实例 · 同址 28463 · `` FamANDAssem \| Family \| Virtual \| HideBySig `` | `` /app.GUI080000MealSkillParts/methods/setSkill1194109 `` |
| `` setSkill(app.EquipDef.EquipSkillInfo, app.EquipDef.EquipSkillInfo) `` → `` System.Void `` | 实例 · 同址 28463 · `` FamANDAssem \| Family \| Virtual \| HideBySig `` | `` /app.GUI080000MealSkillParts/methods/setSkill1194110 `` |
