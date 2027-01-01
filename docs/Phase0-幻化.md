# Phase 0 · 猎人防具幻化

`MHWilds_UnlockAllLayeredArmor`　建议先核对猎人外观列表在哪里排除了未制作条目，再决定运行时改动范围。**重进后保留穿搭、卸载无残留仍待实机证明。**

本机标题 `1.043.00.0`、Steam Build `26623353`、REF `f9bd6498`。以下声明来自第三方 `refs/il2cpp_dump.json`，SHA-256 前缀 `a971d6954a6bfcab`。作者标注的程序版本 `1.43.0.0` 与本机文件版本一致，其 Build ID 和 REF 修订未确认。

Python 已按 `OuterArmor`、`OuterEquip`、`checkUnowned`、`DlcItem` 等词检索本地索引，追查基类、成员类型和重载。[完整重载与字段](evidence/armor.md)对应[选取清单](selection/armor.json)，包括依赖及排除依据。下表数字是导出方法 ID，按 `/声明类型/methods/方法名加十进制ID` 定位，如 `/app.savedata.cEquipParam/methods/getOuterArmorFlag502340`。ID 和函数地址不用于本机定位。

## 第一轮只读探针的四个候选

| 声明类型与 ID | 原型及返回类型 | 要区分的行为 |
|---|---|---|
| `app.GUI080200HunterOuterEquipList` · 681760 | `setupArmorSeriesCore() → System.Void` | 具体列表建表窗口，比较前后显示行及筛选项 |
| 同上 · 681763 | `isVisibleItem(app.cGUIArmorSeriesListParts.ListDispInfo, app.ArmorDef.ARMOR_PARTS) → System.Boolean` | 按系列、款式、部位确认哪些行进入可见性判断 |
| `app.EquipUtil` · 1183725，静态 | `isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32) → System.Boolean` | 检查外观拥有判定是否被列表调用，末参可选，含义与默认值待查 |
| `app.savedata.cEquipParam` · 502340 | `getOuterArmorFlag(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) → System.Boolean` | 与原生标志对照，前两参数顺序与 1183725 相反 |

四个入口在导出中均无泛型参数，各有一个非零且未发现共享的函数地址。实机先核对声明类、参数个数与顺序、静态性、返回类型、函数有效性和共享情况。导出中参数名为空，`()` 表示未导出参数表，须复核零参。每次只观察自然触发的原调用，记录同一对象和操作的前后值，避免主动执行可能有副作用的校验。

- 原版分别选已制作、未制作、已解锁但未制作、已拥有及未拥有的 DLC 样本，缺少的样本标待测。切换全部、款式、整套与 α/β 筛选，记录 `_CurrentFilterType`、`_CurrentFilterAlphaBetaType`，以及 `ListDispInfo.Series / Gender / IsBothGender / Type`。对照 `_DispInfoList`、`_DispPartsList` 与原表。
- 若目标行根本未到 681763，追加观察 `addDispInfo(app.cGUIArmorSeriesListParts.ListDispInfo) → System.Void`（681761），查建表前的过滤。若 1183725 或 502340 仅在其他系统触发，不把它当列表入口。保留筛选条件、款式合并与整套规则，避免全局放行。
- 基类 `app.cGUIArmorSeriesListParts` 的同名两个虚方法 680443、680450 是抽象声明，函数地址为零。具体类对应虚表槽 27、32。共享地址也不能直接拦截，例如 `app.savedata.cUserSaveParam.get_Equip` 在全库有 236 条同址声明，`app.VariousDataManager.get_Setting` 有 573 条。管理器访问器仅用于读取。

## 对象来源与合法目录

单例线索来自下列已实例化基类的静态 `_Instance` 与 `get_Instance()`。前两项返回基类。须在本机 ObjectExplorer 核对单例分类、实际实例类型、就绪时段和切档后的失效情况。

| 管理器 | 基类与 getter ID | 只读路径 |
|---|---|---|
| `app.SaveDataManager` | ``ace.GAElement`1<ace.SaveDataManagerBase>`` · 663246 | `getCurrentUserSaveData()` → `app.savedata.cUserSaveParam._Equip`，核对当前角色及读写状态 |
| `app.GUIManager` | ``ace.GAElement`1<ace.GUIManagerBase>`` · 226862 | `DLC` → `app.cGUISystemModuleDlc` |
| `app.VariousDataManager` | ``ace.GAElement`1<app.VariousDataManager>`` · 1014514 | `_Setting` → `app.user_data.VariousDataManagerSetting._EquipDatas / _DlcLinkData` |
| `app.NetworkManager` | ``ace.GAElement`1<app.NetworkManager>`` · 761938 | `_DlcService` → `app.dlc.DlcService`，仅核对原生可用状态 |

1. 从 `app.user_data.EquipDataSetting._OuterArmorData` 取实际行。其 `getValues()` 返回闭合泛型 ``System.Collections.Generic.List`1<app.user_data.OuterArmorData.cData>``。按 `_Series`、`_PartsType`、`_NameMale`、`_NameFemale` 核对款式。前两项是可序列化包装，`tryGetEnum` 的参数带 `Out / ByRef`。部位转换函数还与 `app.HitDef.ATTR_Serializable.tryGetEnum` 共享地址。不可把包装内整数直接当运行时枚举。
2. 以静态 `app.ArmorDef.OuterArmorData(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES) → app.user_data.OuterArmorData.cData`（289892）为反查线索。按 `ArmorSeriesData.cData` 中的模型、款式与整套字段，结合 `ArmorSeriesSameModelTable` 和原生可选样本核对别名与占位。保留合法的外观专属行。原防具数据或制作记录缺失不能单独判无效。逐行登记纳入、排除及待查理由，未实装、异常或归属未明的行不放行。
3. 从 `app.user_data.DlcLinkData._OuterArmor` 追到 `DlcLinkDataOuterArmor.cData` 的 `_ArmorSeries_Fixed` 和 `_DlcProductId_Fixed`。转换函数 289865、226922 的第二参数均为 `Out / ByRef`。对照 `app.cGUISystemModuleDlc.isDlcItem(app.DLC_ITEM_TYPE, System.Int32) → System.Boolean`（669740）和 `getDlcItemState(app.DLC_ITEM_TYPE, System.Int32) → app.DLC_ITEM_STATE`（669741）。查明整数键的编码，禁止假定它等于系列号。另一重载 669742 使用武器类型和武器外观 ID，不参与防具判断。所有 DLC 判定保持原生，表项缺失、服务未就绪或证据冲突均维持原行为。

## 试穿、穿戴与重进

| 场景 | 追加观察点 | 如何判断 |
|---|---|---|
| 试穿与取消 | `app.cGUIEquipPreviewParts.setOuterArmor(app.user_data.OuterArmorData.cData, app.CharacterDef.GENDER, System.Boolean) → System.Void`（680757）。`app.cEquipPreviewController` 的同名方法 680705 第三参为 `app.characteredit.Definition.PHYSIQUE_STYLE` | 区分两个声明类。对照 `updatePreview`、`callbackCancel` 前后当前穿搭和组合，确认取消恢复 |
| 确认穿戴 | 列表 `callbackDecide(via.gui.Control, via.gui.SelectItem, System.UInt32) → System.Void`（681758）、`decide(System.Int32) → System.Void`（681759）、静态 `app.EquipUtil.setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER) → System.Void`（1183724） | 与 `_OuterArmorCurrent._Armor` 每部位的 `Series / Gender` 及进图实际模型对应。观察原调用，不主动写入 |
| 读档与组合 | `app.savedata.cOuterArmorSet.checkUnowned(ace.Bitset, System.Boolean, System.Int32) → System.Boolean`（499227）、`checkDlcEquipment(System.Int32) → System.Boolean`（499228）、`app.savedata.cAppearanceMySet.checkUnowned(System.Boolean) → System.Boolean`（501624） | 参数均标可选，默认值及返回极性未知。对照 `setupAfterLoad`、`setupForContinue`、应用组合前后是否清空部位或变更 `_UnsetFlags`。校验函数可能直接修改对象，不能由返回值推断消除副作用 |

`app.savedata.cEquipParam._OuterArmorFlags` 为 `ace.Bitset`。与制作、查看标志及 `_AppearanceMySet` 分开核对。`canUnlockOuterArmor`（502339）与 502340 同参数和返回类型，可能参与永久授予。禁止全局改判或主动调用 `unlockOuterArmor` 两个重载、`setOuterArmorFlag`、`updateOuterArmorSameSeriesFlag`。前后对照必须覆盖自动保存，任何意外解锁、无效引用或组合丢失都停止继续保存。若不能同时保证启用时重进穿戴和禁用、卸载后干净读档，报告证据并等确认。详见[联调设计](Phase0-联调设计.md)。

## 本机枚举交叉检查

Python 对比 `refs/Enums_Internal.hpp` 与导出中的字段类型、`Static | Literal` 和 `System.Int32` 底层值。按有符号 32 位还原后，下列 15 组共 1,132 个枚举常量的名称和数值全部相符。只证明这些枚举吻合，无法核定方法实现及实际表内容。

| 本机头文件起始行 | 枚举要点 |
|---|---|
| 10216、192175、76444 | `ARMOR_PARTS` 及其固定版头、身、臂、腰、腿为 0…4，`SLINGER=5`。`EQUIP_INDEX` 的五部位为 1…5，`WEAPON=0`。导出的 `OUTER_ARMOR_SLOTS=5` |
| 181063、28 | `SERIES` 与 `SERIES_Fixed` 均缺名称 `ID_010`。`ID_009` 分别为 10 与 11，`ID_012` 为 12 与 1766304512，`MAX` 为 241 与 10。不得按名称或区间生成目录 |
| 28690、47780、72108 | `GENDER` 的 `MALE=0, FEMALE=1, NOTHING=-1`。`MODEL_VARIETY` 的 `BOTH=0, ONLY02=1, ONLY03=2`。试穿的 `PHYSIQUE_STYLE` 另有 `DEFAULT=0, XY=1, XX=2` 等，不能互换 |
| 63801、125920、148900 | `FilterType` 的全部、两种款式、整套为 0…3。`AlphaBetaFilterType` 的全部、α、β 为 0…2。`ListRowDispType` 的 `EquipWithSeriesName=0, Equip=1` |
| 99984、127252、58314、73801 | `DLC_ITEM_TYPE` 的猎人防具、随从防具、武器外观为 4、5、23。`DLC_ITEM_STATE` 的 `INVALID=-1, NOT_AVAILABLE=0, AVAILABLE=1`。`DlcProductId.ID` 与固定版 `MAX` 为 282 与 −892011328，后者导出原值为 3402955968 |
