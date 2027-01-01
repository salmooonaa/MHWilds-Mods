# 本机枚举与需要区分的数值

2026-12-31，标题版本 `1.043.00.0`，Steam Build `26623353`，REF `f9bd6498`，TDB 81。首次打开开发菜单时，REF 的 [populate_enums](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/tools/ObjectExplorer.cpp#L4677-L4722) 从本机 EnumList 输出 `refs/Enums_Internal.hpp`。本次日志记载 11,123 组，Python 已读到 11,123 组、156,463 项。游戏原件和项目副本 SHA-256 均为 `afa496f989803665b27e1a7a422061a929544c3fa0a71f5f95a2adb9b86585bf`。

下表的行号均指这份头文件，类型名将 C++ 命名空间的 `::` 写成 `.` 便于检索。它只证明本次运行中存在这些枚举值。每个实际读写位置使用哪个类型、能否取得单例及方法签名，还要核对同构建 JSON 和运行时行为。

## 1　血量

| 行 | 枚举 | 本版值与判别方法 |
|---:|---|---|
| 94790 | `app.EnemyDef.DIFFICULTY_RANDOM_TYPE` | `HEALTH=0`、`ATTACK=1`、`MAX=2`。优先反查此类型的输入参数，以相同怪物的攻击分支作对照 |
| 129821 | `app.EnemyDef.DIFFICULTY_RANDOM_RANGE_TYPE` | `RANGE_0…RANGE_3=0…3`。尚不代表四个血量档或高低次序，须按实际配置还原正权重选项 |
| 58978 | `app.net_session_manager.SESSION_TYPE` | `NONE=0`、`LOBBY=1`、`QUEST=2`、`LINK=3`、`MEMORIES=4`、`LOCAL=5`、`MAX=6`。大厅与任务明确分开。此值本身不能证明本机是任务房主 |
| 23910 | `app.net_quest_session.cCreateQuestSessionInfo.MULTIPLAY_SETTING` | `PLAYER_WITH_NPC=0`、`PLAYER_ONLY=1`、`NPC_ONLY=2`。创建设置不能代替实际参与人数、支援倍率或权限 |
| 75774 | `app.QuestDef.QUEST_TYPE` | 狩猎、讨伐、捕获、采集、搬运、斗技、连续讨伐、特殊依次为 0…7，`MAX=8`。与任务星级单独核对 |

## 2　猎人幻化

| 行 | 枚举 | 本版值与判别方法 |
|---:|---|---|
| 10216、76444 | `app.ArmorDef.ARMOR_PARTS`、`app.EquipDef.EQUIP_INDEX` | 头、身、臂、腰、腿在前者为 0…4，在后者为 1…5。前者的 `SLINGER=5` 和后者的 `WEAPON=0` 要单独识别 |
| 63801、125920 | `app.GUI080200HunterOuterEquipList.FilterType`、`AlphaBetaFilterType` | 前者 `ALL=0, TYPE1=1, TYPE2=2, ONESET=3, MAX=4`，后者 `ALL=0, ALPHA=1, BETA=2, MAX=3`。列表筛选值不能作为穿戴许可 |
| 99984、127252 | `app.DLC_ITEM_TYPE`、`app.DLC_ITEM_STATE` | `OUTER_ARMOR=4`、`OTOMO_OUTER_ARMOR=5`、`OUTER_WEAPON=23`。状态含 `INVALID=-1`、`NOT_AVAILABLE=0`、`AVAILABLE=1`。保留原生所有权与可用性判断 |

## 3　猫饭

| 行 | 枚举 | 本版值与判别方法 |
|---:|---|---|
| 66133 | `app.MealDef.SLOT_TYPE` | `BASE_FOOD=0, ADD_00=1, ADD_01=2, SLOT_NUM=3`。只提示食材位置，不能据此认定两个随机技能的顺序 |
| 20827、74484 | `app.MealDef.RANDOM_SKILL_TBL` 与同名 `_Fixed` | 普通表 `INVALID=-1, TBL0…TBL7=0…7, MAX=8`。固定表 `INVALID=0`，八个表号依次为 1、2、4、5、6、7、8、9，`MAX=3`。不能按整数区间遍历 |
| 107260、132844 | `app.MealDef.SKILL` 与同名 `_Fixed` | 普通表 `NONE=0, SKILL_003…SKILL_041=1…39, MAX=40`。固定表中 `SKILL_003=4, SKILL_038=39, MAX=40, SKILL_039=41, SKILL_040=42, SKILL_041=43`。用本版转换及抽选表判断合法性，不能直接以枚举全集作为自炊技能池 |

## 4　命中特效

`app.WeaponDef.ATTR`（52869）给出 `NONE=0, FIRE=1, WATER=2, ICE=3, ELEC=4, DRAGON=5, POISON=6, PARALYSE=7, SLEEP=8, BLAST=9`。以下是 `app.EffectID_Hit.ID`（197301）的五属性命名项，保留原始数值便于对照抓取结果。尚未确定与运行时请求、容器或子层的映射。

| 前缀 | FIRE | WATER | ICE | ELEC | DRAGON |
|---|---:|---:|---:|---:|---:|
| PL_SLASH | 16842759 | 16842760 | 16842761 | 16842762 | 16842763 |
| PL_BLOW | 16908319 | 16908320 | 16908321 | 16908322 | 16908323 |
| PL_STAB | 16973879 | 16973880 | 16973881 | 16973882 | 16973883 |
| PL_SHOT | 17039439 | 17039440 | 17039441 | 17039442 | 17039443 |
| PL_ARROW | 17104999 | 17105000 | 17105001 | 17105002 | 17105003 |
| PL_PARRY | 17170559 | 17170560 | 17170561 | 17170562 | 17170563 |

同名条目在不同枚举里数值不同。例如 `PL_SLASH_FIRE` 在 `ELEMENT_ID`（10046）为 7，在 `ELEMENT_ID_Fixed`（143579）为 839826011，在 `ID` 中为 16842759。另有 `TYPE_ID`（50843）的 `PL=1, EM=2` 和 `CATEGORY_ID`（37289）的六种玩家类别及两种怪物类别。仅凭这些枚举不足以定位本地猎人、常驻光效、次要爆发层或 Container ID。
