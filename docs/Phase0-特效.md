# Phase 0 · 属性武器攻击特效

`MHWilds_ReduceElementalVFX`　**保留 Lua 路线 A。** 优先从具体命中和武器效果向下核对播放实例。缩放、主副层和循环均有候选接口。仍需证明一次请求能否只作用于本机猎人的目标视觉层，以及关闭粒子后能否保持攻击和命中音效。暂不进入资产路线。

本机标题 `1.043.00.0`，文件版本 `1.43.0.0`，Steam Build `26623353`，REF `f9bd6498`，TDB 81。以下方法、字段来自用户指定的第三方 build-data，文件版本吻合，导出者 Build ID、REF 修订未证实。仅枚举另有[本机输出](Phase0-枚举证据.md)交叉核对。未运行游戏探针。

Python 已对本地索引反查 `HitInfo`、`EffectID_Hit.ID`、`EffectID_Common.ID`、`RequestInfo`、`CreatedEffectContainer`、`EffectID` 的调用候选、父类与同址声明。[完整重载与字段](evidence/vfx.md)列出[选取清单](selection/vfx.json)中的 115 个声明类型、234 条方法、302 个字段、18 个属性及原件指针。下文编号是导出方法 ID，例如 `/app.EnemyDef.Effect/methods/getHitEffectID1106629`，不按地址或 ID 在本机安装 Hook。

## 1　先判断谁命中了什么

| 优先观察的声明与导出 ID | 原型及返回类型 | 要验证的事实 |
|---|---|---|
| `app.cEnemyStockDamage.mcEnemyHitMarkManager` · 616518 | `playHitMarkEffect(app.cEnemyStockDamage.cCalcDamage, app.HitInfo) → System.Void` | 实例方法。实际攻击者、命中序号、物理与属性结果能否和下面的选效及播放在同次调用内对应 |
| `app.EnemyDef.Effect` · 1106629 | `getHitEffectID(app.HitDef.HIT_EFFECT_TYPE_PL, app.HitDef.ATTR, System.Boolean) → app.EffectID_Hit.ID` | 静态方法。第三参标记可选，名字、默认值、语义未给出。记录实值与真实返回值，不另调用重算 |
| `app.cEffectController` · 18713 | `playEffectCore(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) → via.effect.script.CreatedEffectContainer` | 与 `playEffect`、`playEffectRefResident` 的 Hit 重载对照，核实请求的发起对象、附着对象及返回容器 |
| `app.EPVExpertHit` · 16748 | `playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject) → via.effect.script.CreatedEffectContainer` | 与 18713 同形、声明类不同。两处第四参均可选，不能按位置推定其中一个 GameObject 必为攻击者 |

这四个入口各自在第三方导出中只找到一条同址声明。先观察 616518、1106629、16748，按缺口补 18713，不把类型相容直接画成已证实的调用链。`getHitEffectID` 另有第二参分别为 `app.Hit.HIT_RESPONSE`、`app.Hit.CRITICAL_TYPE`、`app.EnemyDef.CONDITION` 的三个双参重载，用作物理、会心、异常对照。`mcAnimalHitMarkManager` 616523、`mcShellCallEffect` 264629、`mcShellPlGun` 265362、`mcShellPlWp11Arrow` 552271 分别排查其他受击对象、弹和箭的分支。训练目标是否走怪物流程须先观察。

**本地来源需交叉确认。** `app.PlayerManager`、`app.MasterFieldManager`、`app.AppEffectManager` 均有对应的 ``ace.GAElement`1<T>`` 闭合父类及静态 `_Instance`、`get_Instance()`。`via.effect.script.EffectManager` 的父类为 ``via.effect.script.EffectSingleton`1<via.effect.script.EffectManager>``，也含这两项及 `isCreated()`。逐一验证实例是否实际可取、是否和回调对象一致、切图后是否失效。两个 `ObjectEffectManager` 变体的共同基类派生自 `via.Behavior`，按组件追踪，不预设为全局单例。

1. 取 `PlayerManager.getMasterPlayer()`、`getMasterPlayerInfo()` 对照 `app.cPlayerManageInfo.get_CharacterValid()` 和 `get_Character()`。以 `HunterCharacter.get_IsUserControl()`、`cHunterStatus.get_IsNpc()` 和 `PlayerManager.isUserControlPlayer(via.GameObject)` 核验本机角色。`get_IsMaster()` 单独记录，不以房主身份代替本机操作者。
2. 以 `HitInfo.getActualAttackOwner()`、`get_AttackOwner()`、`get_AttackObj()`、`get_DamageOwner()` 区分猎人、武器、弹体与目标。`cCalcDamage.Common.Attacker` 为 `app.TARGET_ACCESS_KEY`，`Category` 中 `PLAYER=0`、`ENEMY=1`、`OTOMO=2`、`NPC=5`。`TargetAccessKeyUtil.getHunterCharacter(app.TARGET_ACCESS_KEY)` 的参数为 `In / ByRef`，在本机证实传参前只对照原始键。无法归属或两路矛盾时放行。
3. 关联 `HunterCharacter.get_WeaponType()`、`get_WeaponID()`、`get_Weapon()`、`get_SubWeapon()` 和 `Weapon.get_Hunter()`。主、副动作分别经 `CharacterBase.get_BaseActionController()`、`get_SubActionController()` 读 `ace.cActionController.get_CurrentActionID()`，保留 `ace.ACTION_ID` 的有效性、类别、索引。弹体应保留发射时来源和武器信息，切武器后的当前状态不能单独判定旧弹。
4. `HitInfo.get_AttackData()` 返回 `app.cAttackParamBase`，检查 `_AttackAttr`、`_AttackCond`、`_AttrValue`。仅在实际为 `app.cAttackParamPl` 时再读 `_WeaponType`、`_HitEffectType`、`_IsReserveShellHit`、`_HitEffectOverwriteConnectID` 和 `_DisableHitEffect`。`cCalcDamage.Physical`、`Element` 只读作对照，程序不修改伤害、碰撞和攻击参数。

## 2　分开记录武器属性、命中特效和引擎容器

| 本机 `Enums_Internal.hpp` 行号与类型 | 火 | 水 | 雷 | 冰 | 龙 |
|---|---:|---:|---:|---:|---:|
| 52869 · `app.WeaponDef.ATTR` | 1 | 2 | 4 | 3 | 5 |
| 181637 · `app.HitDef.ATTR` | 1 | 2 | 3 | 4 | 5 |
| 197309–197313 · `app.EffectID_Hit.ID` 的 `PL_SLASH_*` | 16842759 | 16842760 | 16842762 | 16842761 | 16842763 |
| 173091–173095 · `app.EffectID_Common.ID` 的 `PL_WP08_AWAKE_ELEM_*` | 34472109 | 34472110 | 34472111 | 34472112 | 34472113 |
| 173141–173145 · 同表 `PL_WP09_SWORD_ENHANCED_*` | 34537695 | 34537696 | 34537697 | 34537698 | 34537699 |

雷、冰必须按各自类型映射。对照 `app.WeaponDef.hitAttrToWpAttr(app.HitDef.ATTR)` 和 `wpAttrToHitAttr(app.WeaponDef.ATTR)`。`app.cHunterAttackPower._WeaponAttrType` 及 `WeaponDef.Attribute`、`SubAttribute` 可标注装备基线。弹种、双属性、瓶和临时附魔以当次命中及请求为准。`HitDef.HIT_EFFECT_TYPE_PL.PARRY=18` 与 `EffectID_Hit.CATEGORY_ID.PL_PARRY=6` 也不能互换。命中表 `TYPE_ID.PL=1`，通用表 `TYPE_ID.PL=2`。

[六种玩家命中类别的 30 个五属性值](Phase0-枚举证据.md)全部与本机一致。`PL_SLASH_FIRE` 在 `ELEMENT_ID` 为 7，在 `ELEMENT_ID_Fixed` 为 839826011。`PL_SLASH_NON_ATTR=16842770`、`PL_SLASH_CRITICAL=16842757` 是对照项。`HitDef.HIT_EFFECT_DISABLE_TYPE` 把 `PHYSICAL=0`、`ELEMENT=1`、`CONDITION=2` 分列，可对照原生标志。它们是枚举值，不能直接当发射遮罩。异常状态单独分类。

| 层次 | 实际可观察项 | 核对方式 |
|---|---|---|
| 玩法请求 | 上面的 Hit 或 Common 完整枚举 ID，`app.EPVExpertHitData.Element.get_ElementID()`、`get_Sub()`、`get_ConnectPlayID()` | 按类型名加原值记录。核对 `ConnectID`、主副标志、实际播放资源。主副武器与主副特效层分开处理 |
| 标准对象请求 | `via.effect.script.ObjectEffectManager` 和 `ObjectEffectManager2` 各有五个 `requestEffect` 重载，另有 740796、20596 两个 `requestEffectInternal` | 可直接取 `via.effect.script.EffectID`，也可能在 `RequestEffectArgContext.EffectId`、`RequestEffectParam._EffectId` 中。先核实有效性、部分 ID 标志，再分别读 `get_dataContainerIndex() → System.Int32`、`get_containerID() → System.UInt32`、`get_elementID() → System.UInt32` |
| 已创建实例 | `ObjectEffectManagerBase.CreatedEffectDataList` 的每项有 `id` 和容器 `list`，`CreatedEffectContainer` 有 `SerialNo`、`Creator`、`getEPVDataElement()`、`getPlayers(via.effect.ProviderData)` | 当次对象身份与序号共同关联。`getSerialNo()`、`UInt64` 循环键、`HitID`、`ConnectID` 都不能填入 Container ID。读取播放器 `ResourcePath`、`Looped`、`State`、`EmitterInstanceNum` 验证归属 |

两种 `requestEffectInternal(via.effect.script.EffectID, via.GameObject, System.Int32, via.effect.script.EffectManager.WwiseTriggerInfo, via.effect.script.EffectManager.RequestParam)` 均返回 `via.effect.script.CreatedEffectContainer`。要检验专家命中链是否经过这两个组件。`EPVDataContainer.StandardDataSetting` 有 `ID`，`ExpertDataSetting` 仅见 `Data`。若只观察到专家请求，在创建后按同一实例反查登记列表并对照 `getCreatedEffectFromEffectID`。不能唯一关联时明确记缺失、保留补查任务，不能拼装虚构 ID 或宣称抓包已完整。

## 3　识别请求与实例边界

以下两个入口供上层记录不足时短时抽样。前者为实例方法，后者为静态方法，不能共用同一实参偏移。编号 9110 的末参可选，9140 返回对象数组。

```text
via.effect.script.EffectManager.createEffectAutoDestroy(via.GameObject, System.Collections.Generic.IEnumerable`1<via.effect.script.EffectManager.RequestInfo>, via.effect.script.EffectManager.WwiseTriggerInfo) → via.effect.script.CreatedEffectContainer
via.effect.script.EffectManager.createEffectInternal(via.GameObject, via.effect.script.EffectManager.RequestInfo) → via.GameObject[]
```

`app.EPVExpertHit.getRequestInfo` 16749 的返回类型与前者第二参吻合，另有生成的迭代器和 `MoveNext`。不能为了打印而额外遍历原序列。观察自然消费时的 `RequestInfo.Owner / HitObject / FollowTarget / Data / OWParam / AddParam`。若 `Data` 的动态类型为 `app.EPVExpertHitData.Element`，可沿父类读取 `EPVStandardData.Element.ID`、`Scale` 和 `EPVDataElement` 的播放、停止触发信息。以实际对象和原始请求核对，禁改共享模板。

**共址与参数风险。** 对本索引全部 `methods` 比较 `function`，选中 234 条方法有 95 条共址，119 条缺 `params` 键，后者仅记作零参候选。所有方法须在本机核对声明类、实例或静态、参数、返回和实际触发。重点排除以下误判。

- `getPlayElements` 16746 的第 2 参、17876 的第 4 参是 `Out / ByRef` 列表。`makeRequsetParams` 16747 的第 5、6 参为 `Out / ByRef` 的 `System.Int32`、`System.Boolean`。只能在原调用成功返回且已核对引用表示时读。导出中的拼写保持原样。
- ``app.EPVExpertHitBase`1<app.EPVExpertHitData>.setupRequestInfo`` 16645 第一参为 `ByRef`，与伤害类型的 17005 共址。`applayOverwriteParams` 16751 与伤害分支 17012 共址。不在这些泛型共享入口全局改值。
- `cHunterEffect.playWpEffectLoop` 286901 与 `playArrowEffectLoop` 286907 共址。两个对象管理器的 `registerCreatedEffectDataList` 740748、20548 也共址。`getSerialNo` 同址 43 条，`get_Owner` 同址 1459 条。优先只读具体对象，不钩公共访问器。

本次 25 组相关枚举共 1546 项，1483 项原值一致，63 项按底层有符号宽度换算一致。`.local/enum-diff.tsv` 中 `via.effect.*` 有 119 组、4133 项本机枚举缺少对应的第三方声明，包括 `via.effect.detail.EmitterParticleType`、`ParticleUpdate3D` 等。缺项中没有 `via.effect.script.*`，本选集声明及成员类型未直接引用缺项。尚无依据按底层粒子类型统一过滤。

## 4　武器附魔、蓄力和四种模式

`app.cHunterEffect.playWpEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams)` 286899 返回 `via.effect.script.CreatedEffectContainer`。对照 `app.EPVExpertCommon.playEffect` 17877、`playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)` 17878 及 `updateParam` 17880。分别确认起效、续播、收刀、换武器和销毁。`UInt64` 循环键保留完整精度。

- `app.Wp08Def.getEffectID_Bin(app.Wp08Def.BIN_TYPE, app.WeaponDef.ATTR)` 返回的值类型有 `_SwordAwakeLoop`、`_CompressCharge`、`_DischargeLoop`、`_DischargeHit`，字段均为 `app.EffectID_Common.ID`。`PL_WP08_DISCHARGE_HIT_ELEM_FIRE=34472133` 说明仅检查 Hit 表可能漏项。`PL_WP08_AWAKE_ELEM_DRAGON=34472113` 和 `PL_WP08_AWAKE_DRAGON=34472114` 也需分开测试。
- `app.Wp09Def.getEffectID_Bin(app.Wp09Def.BIN_TYPE, app.WeaponDef.ATTR)` 的结果含 `_SwordEnhancedLoop`。用附魔起止与无附魔对照验证。`cHunterWp00Handling.callChargeEffect()` 511720、`cHunterWp10Handling.updateChargeEffect()` 327835、`cHunterWp11Handling.callChargeEffect()` 552215 供不同武器对照。`PlayerEffectController._ChargeLevel` 的类型为 `app.Wp00Def.CHARGE_LEVEL`，不能外推为所有武器。其他武器沿通用请求和组件链捕获，不限于所列样本。

| 模式 | 路线 A 候选与放行条件 |
|---|---|
| 尺寸 0%～100% | 先观察 `cEffectOverwriteParams.Scale / IsUpdateScale`、请求的 `BaseScale / Scale / UniformScale`，区分 `Overwrite=0` 和 `Additional=1`。实例候选是 `CreatedEffectContainer.setUniformScale(System.Single)` 8151、`setScale(via.vec3)` 8150。核实绝对值或倍率、指令生效帧、原值和重用。只选一层处理，避免每帧重复相乘。100% 走原流程，0% 单独验证是否隐藏或触发默认值 |
| 按频率节流 | 每个已确认的本地来源、武器、属性与视觉层独立计时，以毫秒显示最小间隔和当前值。用实际请求数与实际发射数验证，保留首击。对照多段与同帧多层，不能跳过整个命中、伤害或声音回调 |
| 屏蔽次要爆发层 | 核对 `get_Sub()`、`ExRangeTrack_HitEffectSub`、`ConnectID` 与画面。仅在已证明属于单次请求且无音效联动时评估 `set_DisableSub(System.Boolean)`，保留原生主层和原本已关闭的标志 |
| 仅关闭属性命中粒子 | 先分出五属性命中条目，再按实际播放器、资源及组确认粒子是否能和物理反馈、常驻光效、预警独立控制。`set_EmitMaskBit` 还有其他业务共址，现有掩码也涉及血液、色觉与距离裁剪，不猜位。混合实例不可整组终止。`requestExternalAlpha` 只能单独核对可见度，不代替尺寸或发射控制 |

`EPVDataElement.get_triggerId() / get_stopTriggerId()`、`CreatedEffectContainer.get_WwiseTriggerInfo()`、`stopSound` 以及对象管理器的 `EventWwiseTrigger` 提示音效可能随实例联动。探针只记录有无触发及对应关系，不更改音频。空触发信息也须用相同动作有声对照复核。

## 5　Phase 4 的实机确认点

在前三项通过后，先只读核对 `MasterFieldManager.get_CurrentStage()` 与 `FieldUtil.isTrainingStage(app.FieldDef.STAGE)`，用 `PorterUtil.isInTrainingArea()` 及实际进出训练场对照。日志开关独立，默认关闭，区域不明时停止捕获。拟用限长环形缓冲、本地序号和相对时间记录武器、动作、命中序号、来源、枚举及关联容器。回调按线程和嵌套区分，延迟请求根据实际对象关联，不凭时间相近归因。只保留必要标量，切图、换武器、失效或重载时清理关联。

先用同招空挥与命中、无属性与冰雷武器、蓄力起止、附魔切换检查来源及层次，再补火水龙、远程、他人和怪物对照。回传短日志与同镜头有声片段，确认对象、参数、时机和范围后才实施。[联调设计](Phase0-联调设计.md)列有完整对照。正式版还须验证四模式、附魔与蓄力独立开关、端点、关闭恢复、实战预警、音效及关闭日志后的多轮帧时间。

若专家请求无法关联 Container ID，或尺寸、次要层、纯粒子与声音仍不能独立控制，先报告对应实测和未满足项。只有静态与运行时证据共同证明 Lua 不足，且用户明确同意，才可进入路线 B。实时调节能力如有损失须另行确认。
