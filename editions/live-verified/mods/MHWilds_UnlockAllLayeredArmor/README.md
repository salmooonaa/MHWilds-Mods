# MHWilds_UnlockAllLayeredArmor

通过**非破坏性运行时 Hook**，无需制作对应原装备即可在外观装备（幻化）界面浏览、试穿并穿戴全部合法的：
- **猎人防具外观**（头/身/腕/腰/脚）
- **随从艾露猫防具与武器外观**
- **猎人武器外观**

## 核心特性
- **不改写存档标志位**：所有解锁判定均在运行时内存中拦截，不会向存档永久写入未解锁位；卸载或禁用 Mod 后存档保持干净。
- **自动过滤无效/未实装 ID**：启动时直接从游戏原生数据表（`OuterArmorData`、`OtomoOuterArmorData`、`OuterWeaponData`）构建合法白名单，排除空白或 `#Rejected#` 占位条目。
- **防止切区/读档被回退**：同步拦截 `cOuterArmorSet::checkUnowned` 与 `cOtOuterArmorSet::checkUnowned`，确保穿戴未制作原装备的外观后切区、进图或重进游戏不会被强行脱下。
- **分项独立开关**：可在 REFramework 菜单中单独开关猎人防具、随从外观与猎人武器外观。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `.zip` 压缩包拖入 **Fluffy Mod Manager** 窗口并启用即可。
