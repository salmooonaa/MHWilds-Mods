# MHWilds_UnlockAllLayeredArmor

通过**作用域限定的运行时 Hook**，无需制作对应原装备即可在外观装备（幻化）界面浏览、试穿并穿戴常规非 DLC 的：
- **猎人防具外观**（头/身/腕/腰/脚，按部位与性别款式分别核验）
- **随从艾露猫防具与武器外观**
- **猎人武器外观**

## 核心特性与安全边界
- **保留付费 DLC 与未知条目原生判定**：
  - 构建白名单时自动读取游戏 `VariousDataManager._Setting._DlcLinkData` 下的 `_OuterArmor`、`_OtomoOuterArmor`、`_OuterWeapon` 三张 DLC 关联表并全部排除；
  - 每次放行前额外核验实时 `GUIManager.DLC` 服务已就绪且 `isDlcItem == false` / `getDlcItemState == INVALID`；付费 DLC、DLC 服务未就绪或归属未知的条目一律保留游戏原生所有权判定。
  - `cOuterArmorSet.checkUnowned` 与 `cOtOuterArmorSet.checkUnowned` 不再整段跳过原函数，仅在原生检查内部按当前角色放行已核实的常规非 DLC 条目，未授权 DLC 或非法项仍由游戏原生处理。
- **严格确认作用域与持久化位集恢复/脏保存拦截**：
  - 猎人防具（`cOuterArmorParam.set`）、随从防具（`cOtOuterArmorSet.setPart`）与随从武器（`OtOuterWeaponCurrent`）均**零持有位集写入**，且直接槽位回退写入**严格限定于用户明确确认作用域**（`GUI080200HunterOuterEquipList.decide/callbackDecide`、`GUI080200OtomoOuterEquipList.decide/callbackDecide`、`GUI080200OtomoOverview.<callbackDecide>b__11_0`），浏览、预览、取消、读档与作用域外调用均不触发写入，并在 PRE/POST 复核当前存档槽与目标对象一致性；
  - 猎人武器外观列表（`OuterWeaponEquipBoxInfo.setupEquipList` / `GUI080200EquipBoxController.decide`）仅对已核实的常规非 DLC 且原位明确为 `false` 的条目做临时位翻转；所有翻转位在置位前即登记到模块级持久化恢复队列，还原失败时**不丢弃恢复记录**，立刻熔断并在 `re.on_frame`、`re.on_script_reset`、`cEquipParam.setupBeforeSave*`、`cOuterWeaponFlagParam.setupBeforeSave` 及保存请求前持续重试还原；若保存触发时仍存在未恢复的临时位，将拦截该次脏保存并红字告警。
- **存档与卸载说明**：本 Mod 不会向持有位集永久写入未解锁位；但你当前穿戴的外观槽位（如 `_OuterArmorCurrent`）会由游戏按常规保存，禁用或卸载 Mod 后游戏原生 `checkUnowned` 可能会将未制作的穿搭脱下。建议启用前备份存档并在卸载前切回已拥有的外观。
- **字体与语言**：缺中文字体时默认英文，菜单支持手动切换语言。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `MHWilds_UnlockAllLayeredArmor_v1.0.6.zip` 拖入 **Fluffy Mod Manager** 窗口并启用即可。
