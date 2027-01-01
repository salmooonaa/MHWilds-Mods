# Phase 3 · 自选烹饪随机猫饭技能

以下记录初版 0.1.0。后续变更见 [0.1.1 复查](0.1.1-复查.md)、[0.1.2 生效排查](0.1.2-实机生效排查.md)和 [0.1.3 连续模拟复查](0.1.3-连续模拟复查.md)。

2026-12-31，`MHWilds_CustomRandomMealSkills` v0.1.0，Windows Steam 标题 `1.043.00.0`、程序 `1.43.0.0`、Build `26623353`，REF Nightly 01482 `f9bd6498`，TDB 81。按最新要求转为静态核对、实现及离线复测，本阶段没有运行游戏、安装脚本或操作存档。

[独立 Lua 源码](../mods/MHWilds_CustomRandomMealSkills/reframework/autorun/MHWilds_CustomRandomMealSkills.lua) · [使用说明](../mods/MHWilds_CustomRandomMealSkills/README.md) · [可选只读探针与独立测试](Phase3-猫饭探针.md) · [Phase 0 候选](Phase0-猫饭.md) · [重载与证据指针](evidence/meal.md)

## 已补足的静态证据

用 Python 只读查询已解析的 `refs/il2cpp_dump.json`（SHA-256 前缀 `a971d6954a6bfcab`）。在本机 `MonsterHunterWilds.exe`（SHA-256 前缀 `b79938c457b4e3e2`）核对相应烹饪函数的分支、字段布局、调用关系和传参。下列方法 ID 对应第三方导出的 JSON 键。它们用于复查，脚本运行时只按类型和完整签名查找。第三方导出者的 Build ID 与 REF 修订仍未证实。

| 证据 | 本机核对结果与实现选择 |
|---|---|
| 主列表 713128、简易选择 713176、原生套餐 1195250 | 三个确认回调仅在确认结果为 0 且对应菜单有效时继续。均先填写 `app.FacilityDining.MealInfo`，再同步调用 `execute(app.cMealEffect, System.Int32)`（1013462），最后一个参数为有效追加项数。只在这个调用范围内、同线程、追加项恰为 2 时接受一次提交，额外校验确认前后基础类型与两项道具 ID 一致 |
| 713114、713169、712915、712946 | 四个 `getCurrentMealEffect(System.Boolean)` 用于读取临时选择。主列表、简易选择和套餐详情存放食材数组下标，套餐列表及正式 `MealInfo` 存放道具 ID。简易选择还检查 `_UseAddFoods`、`_AddFoodsNum`。套餐确认可以晚于原始抽选，故在提交点重新读表及预设 |
| 1014514、1202742、1202745、459719 | 按 `app.VariousDataManager` 的已闭合父类静态 `get_Instance()` 取得配置。依次为 `_Setting → _FacilitySetting → _FacilityDiningSetting`，对应字段 ID 373043、261914、257455。使用 `_MealData`、`_FoodData`、`_MealSkill`、`_MealSkillRandomTable`。随机表的 `getValues()` 依原数组顺序生成列表，脚本直接遍历继承的 `ace.user_data.ExcelUserData._Values`，保留顺序和重复行 |
| 493813、493818、493820、493821 | `copyFrom` 处理基础食材，每次 `addParam` 先加入食材自带技能，再依次处理非空随机表。正式回调传入开启抽选的标记。写入遵循首个空槽，且同时设置 `SkillFlag` 和 `SkillEnabeFlag`。两种添加路径均内联了部分操作，单挂 `addSkill` 或 `addRandomTableParam` 会漏。现实现要求基础食材无额外技能、两食材各有一个有效随机表号，以及原件的前四项顺序为固有 1、随机 1、固有 2、随机 2，余项为空 |
| 1202758、493827、1202754，及 1202745 调用的原生抽选逻辑 | 先匹配表号，再排除已写入的非零同 ID。读取 `_RandomValue` 累加正权重，零总和不选。32 位无符号随机值除以总权重取余，按原行顺序使用左闭右开的权重区间。没有发现独立的同类技能过滤字段。大小级别互斥作为本项目要求另加于最终组合 |
| 493816、493823、493821、493812、493811、493886 | 在独立 `app.cMealEffect` 上用 `copyFrom(app.cMealEffect)` 保留体耐、攻防、抗性和时间。此重载复制 `_DurationTimer`，遗漏非零 `DurationSec` 覆盖值，故按需调用 `setDurationSec(System.Single)` 补回。核对数组和标志对象独立后，在副本调用 `resetMealSkill()` 与 `addSkill`，复读全部技能、两套位集及各项数值。仅在核对通过后将副本放入本次 `execute` 的餐效实参，原函数和返回值保持原样 |

本机另外核对了 `app.MealDef.ADD_FOOD_NUM` 的初始化值为 2，以及村落 `executeLifeArea`、大厅 `executeLobby` 分支。脚本不接管玩家状态、扣料、读档、网络收包或其他用餐入口。游戏正常保存的既有餐效不会因停用此脚本而回滚。

## 概率和菜单

- 固定表枚举与普通枚举以符号名交叉映射。只列两食材各自能选到、技能表有效并有合法搭配的技能，保留游戏本身的显示名。优先通过 `via.gui.message.get(System.Guid, via.Language)` 取得中文，缺少文本时显示枚举名。未将村落表、第三方数值或外部图片打进包。
- 公开数据中按 [技能行](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/MHWS-in-json/natives/STM/GameDesign/Common/Facility/MealSkillData.user.3.json) 的名称 GUID 对照 [本地化条目](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/MHWS-in-json/natives/STM/GameDesign/Text/Excel_Equip/MealSkill.msg.23.json)，并对照 [Wilds Builds 的食材分类](https://wildsbuilds.com/wiki/meals/)。`SKILL_003/004`、`005/006`、`007/008`、`009/010`、`011/012` 分别对应五组小、大效果。本机的 `get_IsUnevenActive_S/L` 也能对照最后一组。公开资料只用于核对分类，可选池和实际权重一律取本次游戏表。
- 每次原生抽选的总权重记作 `W`。把 `2^32` 除以 `W` 得商 `q`、余数 `r`。每行区间 `[l,h)` 的原像数为 `q × (h − l) + max(0, min(h,r) − l)`。同 ID 的多个区间相加。第一步只排除已加入的固有 1，第二步按第一步候选分别排除固有 1、随机 1 和固有 2。两步原像数相乘后，再去掉非法、重复、与固有冲突或同组的有序对。
- 在每次抽取视为独立均匀 32 位输出的模型下，以上保留取余造成的细微差异。乘积和累计值用两个以 `2^32` 为基数的整数表示，最高位允许进位。只锁槽 1 取对应行，只锁槽 2 取对应列，按剩余质量抽取。抽选使用 Lua 自身随机数，无需额外调用游戏的抽选函数。实际引擎的跨次相关性未实测。
- 默认启用且双随机，保留原有抽取。双锁必须按序匹配。五套可改名预设使用技能符号名保存，冲突不改预设。切换食材或预设时重新判定，提交前重读表。UI 区分同槽竞争、仅反序可行、互斥、旧 ID 和表结构异常。

十个挂接点在完整索引中均只有一条同址声明，已核对本机相应入口。加载时再次检查声明类、静态性、参数和返回类型、非零入口、同类重复及占位。共享的字段 getter 和零地址泛型抽选方法都不挂接。按 [REF 的调用槽布局](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/HookManager.cpp#L242-L275) 和 [线程存储栈](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/ScriptRunner.hpp#L171-L201) 关联 pre/post。跨帧界面只留标量，提交时的副本引用由 REF 跟踪，post 解除临时持有，重载时清除作用域。

## 离线复测

从工作区根目录运行下列命令。

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/check_lua.py mods/MHWilds_CustomRandomMealSkills/reframework/autorun/MHWilds_CustomRandomMealSkills.lua tests/meal/meal_mock.lua
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest discover -s tests -p test_meal.py -v
```

Lua 5.4.3 语法检查通过。[8 项测试](../tests/test_meal.py)通过，含[模拟回调](../tests/meal/meal_mock.lua)。Python 独立按余数类计数，逐对比对 12 个合法结果的精确整数质量，两个方向单锁各抽样 50,000 次。另测三种确认路径的四种设置、跨线程和嵌套取消、缺料、旧预设与换料、表损坏、非技能数值变化、位集不符、重复加载与重置、配置损坏和写入失败。包清单、字体和许可已通过项目 `load_package` 校验。

**验证边界**　以上使用真实声明和模拟对象，未验证实机中十个挂接请求是否全部成功、每个 UI 入口是否按预期命中、中文显示、真实库存、猎人状态、跨场景对象寿命或 FMM 安装卸载。更新游戏或 REF 后应重新核对。脚本遇到缺失数据或不匹配会保留原生餐效。
