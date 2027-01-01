# Phase 2 · 猎人防具幻化

以下记录初版 0.1.0。后续变更见 [0.1.1 复查](0.1.1-复查.md)、[0.1.2 生效排查](0.1.2-实机生效排查.md)和 [0.1.3 连续模拟复查](0.1.3-连续模拟复查.md)。

[独立包源码与说明](../mods/MHWilds_UnlockAllLayeredArmor/README.md)　`0.1.0`。目标为标题 `1.043.00.0`、Steam Build `26623353`、REF Nightly 01482 `f9bd6498`、TDB 81。按最新要求只做静态核对和离线测试。未启动游戏、部署脚本或改动存档。

## 本机构建的调用关系

沿用[阶段零索引与枚举证据](Phase0-幻化.md)。第三方构建数据的程序版本相同，其 Build ID 和 REF 修订仍未知。本次用 Python 只读查询 SQLite，并用本机 `objdump` 核对已安装主程序中相关装备方法的常规调用和参数。以下数字是导出中的方法 ID。脚本按声明类和完整原型绑定，未写入任何固定地址。

| 流程 | 本机静态结果及实现 |
|---|---|
| 列表、光标、图标、试穿、确认 | `app.GUI080200HunterOuterEquipList` 的 `setupArmorSeriesCore` 681760、`getFirstHitEquip` 681751、`isVisibleItem` 681763、`iconAddSetting` 681764、`updatePreview` 681748、`decide` 681759 均调用静态 `app.EquipUtil.isHaveOuterArmor` 1183725。只在对应调用栈内补全常规外观的否定结果。保留列表原生筛选、预览取消和整套逻辑 |
| 零件数入口 | 猎人总览 `setupDisplayCore` 681623、`updateValuesCore` 681636 只检验 `getOwnedOuterArmorCount` 1183726 是否为零。仅这两处、当前角色、原结果为零且至少存在可选常规系列时，返回非零。其他统计不变 |
| 正式穿戴 | 猎人确认回调 1194775 对清除操作走原生清除，对实际选择调用 `setCurrentOuterArmor` 1183724，随后刷新猎人外观。1183724 内联重查原持有位，单改 1183725 不足。脚本先运行原操作，再对照当前角色、槽对象、旧穿搭、合法目录及 DLC。只在 `decide` 中、原操作未改变该槽时调用 `app.savedata.cOuterArmorParam.set(app.ArmorDef.SERIES, app.CharacterDef.GENDER)` 445530 并回读。该方法只写当前部位系列与款式，函数地址与其他声明共用，仅按具体类型调用，不挂钩 |
| 重进和个人组合 | `app.savedata.cEquipParam.setupForContinue` 502385 和组合检查 501624 都借助 `app.savedata.cOuterArmorSet.checkUnowned` 499227，后者逐件调用 1183725。仅在匹配当前角色的该次检查内扩展合法项，保留原始返回值和对其余条目的处理。禁用或卸载后恢复游戏检查 |

上述 12 个挂钩入口在 1,970,966 条方法记录中各有唯一的非零函数地址。初始化再查本机原型、静态性、返回类型、声明类、可见方法及同址冲突。未对抽象基类、位集、锻造逻辑、付费校验或存档序列化函数挂钩。原有制作和解锁标志不由脚本改写。

## 合法性与作用范围

- `createOuterArmorDataIndex` 425426 将实际表行位置按系列与部位建立索引。脚本读取 `ace.user_data.ExcelUserData._Values`、`ArmorSeriesDataIndex` 和 `OuterArmorDataIndex`，按运行时同名枚举对应固定 ID。核对正数据值、系列模型、排序、款式、名称 GUID、实际部位索引和整套完整性，排除清除标识、空数据及异常组合。投射器不单独占猎人外观槽。
- 原生查询和穿戴均将 `OUTER_ARMOR` 与运行时系列号交给 `getDlcItemState` 669741。脚本先排除 `DlcLinkDataOuterArmor` 已关联系列，再要求原生 `isDlcItem` 669740 为假且状态为 `INVALID`。付费、已购、服务未就绪及无法确证的内容一律交回游戏。确认穿戴前后均复核。
- 跨帧目录只保存标量，切档、表对象改变、重载和手动刷新时失效。按线程隔离原调用，使用 [REF 的逐次 Hook 存储](https://refdocs.praydog.com/api/thread.html)配对前后回调。挂钩队列不完整时保持全部回调失活。脚本自带中文设置和独立字体，首次运行与损坏配置按 [FS 读取](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/bindings/FS.cpp#L107-L124)及 [JSON 解析](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/bindings/Json.cpp#L106-L141)分开处理。

## 离线复测与边界

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest tests.test_armor -v
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/check_lua.py mods/MHWilds_UnlockAllLayeredArmor/reframework/autorun/MHWilds_UnlockAllLayeredArmor.lua tests/armor/run.lua
```

- 9 项测试通过，其中 Lua 5.4.3 实跑 54 个场景。脚本与测试夹具均通过语法检查。已覆盖正常及异常 ID、单件和整套、零件数入口、原生已拥有、未授权 DLC、服务延迟、读档、个人组合、禁用和模拟卸载、嵌套线程、跨帧列表、切档、别名、空地址、部分注册失败及破损配置。测试中发现同帧缓存会延迟服务恢复，已改为仅在一次原调用内缓存肯定的非 DLC 判断，重测通过。
- 数据形状压力测试参考公开[外观表](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/MHWS-in-json/natives/STM/GameDesign/Common/Equip/OuterArmorData.user.3.json)、[系列表](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/MHWS-in-json/natives/STM/GameDesign/Common/Equip/ArmorSeriesData.user.3.json)和 [DLC 关联表](https://github.com/dzxrly/MHWS-in-json/blob/4b34059f7bd6f582a051997600ebe20dedd20c53/MHWS-in-json/natives/STM/GameDesign/DLC/UserData/DlcLinkDataOuterArmor.user.3.json)的汇总分布。用重排 ID 和合成名称模拟 162 系列、612 行、11 个 DLC 系列，命中 1,106 个部位与款式组合。另测超过 1,000 行的合成表。样本仅用于模拟，版本未与本机构建对齐，不能用来宣称本机覆盖数量。发布包不含这些表。
- 未实测 REF 挂钩时序、全目录、画面、存档和 FMM。实际表若存在名称缺失、排序为零或整套不全的特殊合法项，将保留原生行为。原生保存可能记录所选穿搭。关闭或卸载后原版可能卸下未制作外观或将组合中相关部位标为未设置，无法从静态证据承诺恢复旧穿搭或组合。建议启用前独立备份，保留一套原生组合，卸载前切回原生穿搭。
