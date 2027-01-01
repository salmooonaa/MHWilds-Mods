# Phase 0 · 自选烹饪随机猫饭技能

`MHWilds_CustomRandomMealSkills`　建议先查清同一餐里两个随机技能槽如何进入结算，再确定只改技能的时机。**抽选行同时携带技能、体力、耐力、攻击、防御和抗性。如果直接换整行，其他数值也可能改变。** 目前没有证据证明任一选中的技能组合已能安全生效。

本机标题 `1.043.00.0`、Steam Build `26623353`、REF `f9bd6498`。第三方 build-data 的文件版本 `1.43.0.0` 与本机程序一致，来源构建号及 REF 修订仍未知。以下结果来自 `refs/il2cpp_dump.json` 的只读 Python 索引，SHA-256 前缀 `a971d6954a6bfcab`。先检索 `Meal`、`Food`、`Cooking`、`Dining`，再反查 `app.cMealEffect`、`app.MealDef` 及抽选行的参数、返回值和字段类型。调用顺序、表内行值和作用对象须在本机另证。

[完整重载与字段](evidence/meal.md)对应[选取清单](selection/meal.json)。已逐项核对 78 个类型、171 条方法声明、286 个字段和 15 个属性。176 个形参的原始名字均为空，下文只按位置描述。无 `params` 的声明暂记为 `()`，需实机核对参数个数。数字为导出方法 ID，例如 `/app.cMealEffect/methods/addRandomTableParam493819`。不得用第三方地址直接定位本机方法。

## 两个入口和完整配方

| 核验对象 | 已查到的声明 | 现场要区分的情况 |
|---|---|---|
| 便携烤肉架 | `app.PlayerCommonAction.cUseItemBonfire.guiEventAction(app.gui_action_message.cGUIActionMessageBaseToPl) → System.Void`（1076243），`app.PlayerCommonAction.cBonfireCooking.guiEventAction(app.gui_action_message.cGUIActionMessageBaseToPl) → System.Void`（1076311） | 观察事件实际类型是否为 `app.gui_action_message.cDecideCookingMenu`，关联菜单 ID，单独对照只烤肉、取消、未确认 |
| 帐篷与菜单来源 | `app.cGUISystemModuleOpenTentMenu.stackTentMenuOpen(app.FacilityMenu.TYPE) → System.Void`（689175），`app.GUI090001Accessor.openCommonMenu(app.FacilityMenu.TYPE, app.FacilityMenu.CATEGORY) → System.Void`（659406），另有五参重载 659396 | 读取 `app.GUI090001._CurrentMenu`。枚举 `OUTDOOR_COOKING=5`、`TENT=0`、`TEMPORARY_TENT=7`、`SIMPLE_TENT=8`、`DINING_MENU=26`，另有 `CATEGORY.DINING=3`。用录像场景映射，不预判枚举与两入口一一对应 |
| 选材与确认 | `app.GUI090200PartsMainList.setPortableFoodType(app.MealDef.PORTABLE_FOOD, System.Boolean) → System.Void`（713121），`setAddFood(app.MealDef.SLOT_TYPE, System.Int32, System.Boolean) → System.Void`（713122），`getCurrentMealData() → app.cMealMySetUse`（713115），`getCurrentMealEffect(System.Boolean) → app.cMealEffect`（713114） | 对照更换基础食材、追加食材、佐料和回退。比对 `execute()`（713113）、`<execute>b__85_1(System.Int32)`（713128）与最终结算，查明布尔参数是否区分预览和正式抽取 |
| 原生套餐和其他菜单 | `app.GUI090200.executeMyset(app.cMealMySetUse, app.cMealEffect) → System.Void`（713064），`app.GUI090203PartsMainList.getCurrentMealEffect(System.Boolean) → app.cMealEffect`（713169） | 原生套餐可能先生成餐效再进入确认。需往前追 `GUI090200PartsMysetList`、`GUI090200PartsMysetContents`。另查 `GUI090203PartsMainList.execute()`（713168），不凭 UI 编号认定入口。排除登记套餐、只看预览及大厅菜单 `GUI090204` |

`app.MealDef.SLOT_TYPE` 的 `BASE_FOOD=0, ADD_00=1, ADD_01=2, SLOT_NUM=3` 描述食材槽。随机技能槽的顺序另查。主列表 `<_AddFoodsIndex>k__BackingField` 是 `System.Int32[]`，而 `app.cMealMySetUse.AddFoods` 是 `app.ItemDef.ID[]`。对照 `app.MealUtil.getFoodDataFromItemId(app.ItemDef.ID) → app.user_data.FoodData.cData`（1202742）及 `getFoodDataIndexFromItemId(app.ItemDef.ID) → System.Int32`（1202743），禁止混用索引和道具 ID。

完整配方应能同时还原有效的 `PortableFoodType`、两项实际选择及各自食材行。确认 `isEnableSlot`、可用食材表 `getAddFoodsTable` 和实机有效位置。基础类型 `TYPE_00…02` 的普通值为 0…2，固定值为 1…3。道具 `ID.NONE=0`、`ID_Fixed.NONE=1`。基础类型和道具普通枚举的 `INVALID` 在 JSON 中均为 4294967295，按 `value__` 的 `System.Int32` 解释为 −1。切换配方、菜单、Mod 预设或取消时废弃上餐关联，确认前再次读取。缺料和来源未明时放行。

## 单例与游戏表

1. `app.FacilityManager` 的闭合泛型父类 ``ace.GAElement`1<app.FacilityManager>`` 声明静态 `get_Instance() → app.FacilityManager`（1013196）与 `_Instance`。通过 `get_Dining() → app.FacilityDining`（1013959）定位 `_SettingData: app.user_data.FacilityDiningSetting`。需在两入口验证对象可用、切图后重新取得并核对类型。
2. 设置对象的 `_MealData`、`_FoodData`、`_MealSkill`、`_MealSkillRandomTable` 分别指向主餐、食材、技能和随机表。采用各表 `getValues()` 对照当前配方。主餐行 `app.user_data.MealData.cData` 有 `_MealSkill: app.MealDef.SKILL_Fixed[]`，食材行 `app.user_data.FoodData.cData` 有 `_MealSkill: app.MealDef.SKILL_Fixed`。两者都含 `_RandomTable: app.MealDef.RANDOM_SKILL_TBL_Fixed[]`、`_Time` 和数值加成。逐项追踪哪些行贡献两项固有技能及两项随机技能，不能先把数组索引固定为技能槽。
3. `app.user_data.MealSkillRandomTable.getValues()`（459719）返回 ``System.Collections.Generic.List`1<app.user_data.MealSkillRandomTable.cData>``。每行有 `_Index`、`_RandomTable`、`_RandomValue: System.Int32`、固定 `_MealSkill` 及普通 `MealSkill` 属性。还需对照 `_Health`、`_Stamina`、`_Attack`、`_Defence`、`_AttrResist`。JSON 无本餐实际行值，未证明 `_RandomValue` 是直接权重。另查 `_FoodSelectData` 的猎人等级与数值字段是否参与。
4. 将 `_MealDataLifeArea`、`_MealDataLobby` 的结果作为对照。它们也有随机表，必须由本餐来源和表内可达性排除村落独占技能。若某技能两处均可达，不能仅因村落也出现就屏蔽。

## 候选抽选链及风险

以下是按类型连接的候选观察点。方法 ID 只用于查证，同一对象上是否嵌套、实际先后及调用次数均待探针验证。

| 导出 ID | 完整原型与返回值 | 证伪重点 |
|---|---|---|
| 493813、493818 | `app.cMealEffect.copyFrom(app.user_data.MealData.cData, System.Boolean) → System.Void`，`app.cMealEffect.addParam(app.user_data.FoodData.cData, System.Boolean) → System.Void` | 记录本次基础行、每项食材、布尔值和原生固有技能。其余四个 `copyFrom` 重载分别接收生活区、大厅、已有餐效及网络数据，须区分正向构造与结果复制 |
| 493819 | `app.cMealEffect.addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed) → System.Void` | 记录该餐真实调用次序、表号、前后技能及两组标志，检查同一表多次进入、无效表和重复预览 |
| 1202745 | ``app.MealUtil.getMealSkillRandomTableData(app.MealDef.RANDOM_SKILL_TBL_Fixed, System.Func`2<app.user_data.MealSkillRandomTable.cData,System.Boolean>) → app.user_data.MealSkillRandomTable.cData`` | 静态方法。只看原生调用的表号、委托和返回行，禁止额外调用获取样本 |
| 1202758、493827 | `app.MealUtil.<>c__DisplayClass6_0.<getMealSkillRandomTableData>b__0(app.user_data.MealSkillRandomTable.cData) → System.Boolean`，`app.cMealEffect.<addRandomTableParam>b__42_0(app.user_data.MealSkillRandomTable.cData) → System.Boolean` | 前者捕获 `tableId` 和 `isEnableDataFunc`。对照同表、异表、已选同技能、与固有技能或同类互斥的行，区分两层过滤。尚未发现可单独证明互斥组的字段 |
| 1202754 | `app.MealUtil.<>c.<getMealSkillRandomTableData>b__6_1(app.user_data.MealSkillRandomTable.cData) → System.Int32` | 整数返回可能参与权重计算，地址共享，先不挂。若无法查明该值用途、归一化或重抽规则，不能声称满足单锁条件概率 |
| 493820、493821 | `app.cMealEffect.addRandomData(app.user_data.MealSkillRandomTable.cData) → System.Void`，`app.cMealEffect.addSkill(app.MealDef.SKILL) → System.Void` | 对照随机行和实际加入的技能。若固有技能也经过 `addSkill`，必须凭相同餐效对象与随机调用范围区分，不靠全局计次 |
| 1013462、493886 | `app.FacilityDining.execute(app.cMealEffect, System.Int32) → System.Void`，`app.cHunterMealEffect.setMealEffect(app.cMealEffect, System.Boolean) → System.Void` | 用于核对提交、复制及猎人生效。后者布尔参数有 `Optional / HasDefault`，意义及默认值待核。另观察 `executeLifeArea`、`executeLobby` 和 `setNetMealEffect` 排除其他来源 |

**共享地址检查。** 按全索引 1,970,966 条 `methods` 的 `function` 分组，清单中 116 条仅出现一次，40 条与其他声明共用，15 条为零。上表除 1202754 外各条均为非零且单一声明，仍可能遇到内联或本机构建差异。1202754 的地址共 6 条声明，随机行 `get_RandomValue()` 共 185 条，`FacilityManager.get_Dining()` 共 471 条，避免挂接这些通用地址。`app.FacilityUtil.lotRandomData` 的 15 条原型均为零地址，含一个 `!!0` 开放泛型和猫饭实例 1184999。其列表、布尔委托和整数委托仅供追查抽法。

## 技能 ID、显示和条件概率

- [本机枚举](Phase0-枚举证据.md)与导出对照后，普通随机表 `TBL0…7` 为 0…7，固定表为 1、2、4、5、6、7、8、9，固定表 `MAX=3`。普通 `SKILL_003…041` 为 1…39，固定值分别为 4…39 和 41…43，`NONE=0`、`MAX=40`。禁止按 `MAX` 截断合法固定值，也不能将全部枚举作为可选池。
- `app.MealDef.getSKILLFromFixed(app.MealDef.SKILL_Fixed, app.MealDef.SKILL) → System.Boolean`（372401）及逆向 `getFixedFromSKILL(app.MealDef.SKILL, app.MealDef.SKILL_Fixed) → System.Boolean`（372402）第二参均为 `Out / ByRef`。优先核对行上已转换的 `MealSkill`，按需要验证转换回值、`isValid` 及 `Data`。再用 `app.MealDef.Name(app.MealDef.SKILL) → System.Guid`（372407）和 `app.MessageUtil.getMealSkillName(app.MealDef.SKILL) → System.Guid`（1203078）对照，经 `via.gui.message.get(System.Guid) → System.String` 或 `get(System.Guid, via.Language) → System.String` 获取显示名。简中枚举实际拼作 `SimplelifiedChinese=13`。本次未取得技能中文文本，需比对状态页。
- 固定本餐来源、三食材及约束。按原生抽取顺序记录每次可选行、过滤、权重、重复行和失败重抽，把所有通往同一最终有序技能对的路径概率相加为矩阵 `P(a,b)`，第一槽为行，第二槽为列。若第二槽依赖第一槽，则按每个首槽结果重新计算第二步分母。只锁第一槽 `x` 时按 `P(x,b) / 第 x 行之和` 抽第二槽，只锁第二槽 `y` 时按 `P(a,y) / 第 y 列之和` 抽第一槽。分母为零则保持原版。双锁仅当 `P(x,y)>0` 且无冲突时接受，禁止交换。双随机完整走原版。
- 两个下拉框各含“保持原版随机”。按可达行列显示选项，以核实过的 ID 和槽位保存多套 JSON 预设。换料、切换预设及用餐前重新检查。发现失效 ID、重复、固有技能冲突、同类互斥或原生顺序不可达时说明原因，本餐回退并保存原预设。禁止用均匀抽样、重跑整餐或经验频次替代原生概率。

## 只读联调与实施门槛

1. 先在两入口分别观察完整三食材、缺一项、换料和取消。记录入口、菜单阶段、局部对象关联号、食材和原始表号。先只追 `getCurrentMealEffect`、`addRandomTableParam`、`addRandomData`、`execute`、`setMealEffect`，核实命中范围后再缩小到过滤与技能添加。对照村落、大厅、原生套餐、存读档和状态预览。若预览和结算分属不同对象，必须查清复制关系。收集有限日志，保留原参数及返回值。
2. 从 ``ace.GAElement`1<app.PlayerManager>.get_Instance()`` 与 `app.PlayerManager.getMasterPlayer()` 追到 `app.cPlayerManageInfo.get_Character()`、`app.HunterCharacter.get_HunterStatus()`、`app.cHunterStatus.get_MealEffect()`，核实是否与本地猎人结算对象相同。检查 `_SkillEnum`、`SkillFlag` 和实际拼写 `SkillEnabeFlag`，对照 `getSkill(System.Int32)`、`isActiveSkill(app.MealDef.SKILL)`、`app.GUI080000SkillPageBase.setupMealSkill(app.cMealEffect)`。静态字段 `SKILL_NUM`、`SKILL_NUM_MAX`、`ADD_FOOD_NUM` 均未给出运行时值。须核对数组长度、槽序、隐藏或失效项。
3. 获得探针确认后优先验证在原生抽选完成、提交前，仅替换已确认的两项随机技能并保持两套标志一致的可行性。若第一槽的改变会影响第二次抽选或附加数值，不得提前改写。对照同一餐原始结果的体耐、攻防、各抗性、持续时间与两项固有技能。用 `app.ItemUtil.getItemNum(app.ItemDef.ID, app.ItemUtil.STOCK_TYPE) → System.Int16`（732964）分查 `POUCH=0`、`BOX=1`，核对原生库存消耗。不得改共享行、存档或网络包。若技能与其他数值无法分离，报告证据并继续查证。
4. 后续验收在两个入口分别覆盖双随机、两种单锁、按序双锁，另测只能占同一槽、只有对调可行、旧预设失效及重启恢复。对照猎人状态页与物品库存，验证 `Reset scripts` 后无重复登记及残留餐次。当前只完成静态检索，未运行探针、未验证抽选概率和实机效果。
