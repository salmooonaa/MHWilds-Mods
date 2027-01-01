# MHWilds_CustomRandomMealSkills

《怪物猎人：荒野》**自选烹饪随机猫饭技能** Mod（严格限定游戏原生合法范围）。

## 核心机制
在游戏里正常使用便携烤肉架或营地帐篷自己做饭时，玩家选择 3 种食材（基础食材 + 追加食材 + 佐料），吃完后原本会获得：
- 基础属性提升（体力/耐力/攻防/抗性）与正常时长
- 食材对应的 2 个自选技能
- **2 个随机抽取的餐食技能**

本 Mod **完全保留原版做饭流程、食材消耗与前两项结算**，仅拦截这 **2 个随机技能槽位** 的抽取，让你可以在 REFramework 菜单中预先从游戏原生合法的 `MealSkillRandomTable` 随机池中自由指定这两个技能（也可任一槽位设为「保持原版随机」）。

## 特性
- **动态读取游戏原生合法随机表**：自动从 `VariousDataManager` 读取全部 `MealData`、`FoodData` 和 `MealSkillRandomTable` 数据及游戏原生中文技能名/说明。
- **支持严格模式**：默认严格校验所选技能是否属于当前所选食材触发的原生随机表（并自动排重，不与食材自带技能或另一槽位重复）；若不匹配则安全回退原版随机并在菜单提示原因。
- **多套预设持久化**：支持保存与一键切换常用双槽位预设（配置存储在 `reframework/data/mhws_custom_random_meal_skills.json`）。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `.zip` 压缩包拖入 **Fluffy Mod Manager** 窗口并启用即可。
