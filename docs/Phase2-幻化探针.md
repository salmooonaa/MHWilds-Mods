# Phase 2 · 猎人幻化只读探针

[可选脚本](../probes/phase2/MHWilds_UnlockAllLayeredArmor.lua)只用于观察原生流程。**未部署，不进 FMM 包，不要求实机操作。** 使用与成品相同的文件名，不能覆盖成品或同时启用。若检测到成品已加载，探针停止采集。

## 可选诊断

如以后要排查差异，先备份存档，停用幻化成品并确认自动加载目录中没有同名脚本。使用 REF 的脚本加载功能单独运行探针，在 `ScriptRunner → Spawn Debug Console` 看 `[P2ARM]`。`QUEUED queued=13/13` 表示通过静态声明核对并请求挂接。只有实际事件才能证明命中。`BLOCKED` 表示停用，`GAP` 表示有一项观察失败。

- 进入猎人外观装备界面，切换全部、款式、整套和 α/β 筛选。对照已制作、未制作和已拥有的付费样本，观察自然出现的记录。游戏没有显示的项目可能没有进入后续检查。
- 对一个原本合法可穿的样本先试穿并取消，再确认穿戴。比较同一部位前后值。个人组合、读档和保存只观察正常游玩触发的事件。探针不会主动调用这些操作，游戏自身仍可能保存。
- 诊断结束后卸载诊断脚本并重置脚本或冷启动，再启用成品。重置会影响其他 Lua，无法撤销游戏已经完成的保存。

## 如何阅读

| 标记 | 内容 |
|---|---|
| `BUILD`、`VISIBLE`、`COUNT` | 原生建表的来源部位和筛选条件、具体系列款式与部位的可见性、原生拥有数量 |
| `HAVE`、`FLAG`、`DLC` | 外观持有检查、原始标志查询、类型为猎人防具的 DLC 查询原结果。`HAVE` 和 `FLAG` 的系列与部位实参位置不同。原版可能直接读持有位，缺少 `FLAG` 不能证明没有校验 |
| `PREVIEW`、`MODEL` | 预览允许状态与下游模型请求。`fixedS / fixedP` 为包装中的固定编号，不能和运行时编号直接比较 |
| `DECIDE`、`WEAR` | 确认的列表索引及原生穿戴调用前后的当前穿搭。`before / after` 按头、身、臂、腰、腿列出“系列/款式” |
| `CONTINUE`、`MYSET`、`CHECK` | 继续游戏、个人组合和逐件检查。记录检查前后穿搭、原布尔参数、存档槽和原返回，不修改检查结果 |

`#` 后为进入序号，`f` 为脚本帧，`via` 为同线程最近一层已采样外部事件，可能隔着未采样的调用。内层通常先输出。`s / p / g` 分别为系列、部位、款式，`slot` 为存档槽参数，`-1` 是当前角色的原生约定。`?` 表示未取得。日志不输出账号、GUID、原始指针或存档内容。

每 1,800 帧更新额度，队列最多 128 行，每 4 帧输出至多 2 行。`Script Generated UI → MHWilds | Armor probe (read only)` 中的 `Log armor probe status` 输出状态，`Sample next armor actions` 只重置采样额度。`capped` 和 `dropped` 分别表示额度与队列限制。受限时不能由日志缺失推断方法未执行。

## 离线验证

对应版本和原型见[构建证据](Phase2-进度.md)与[字段及重载](evidence/armor.md)。本机标题 `1.043.00.0`，Steam Build `26623353`，REF `f9bd6498`，TDB 81。脚本只读已核对字段，参数仅在进入时读取，退出时原样返回原始值。逐次存储参考 [REF Hook](https://refdocs.praydog.com/api/sdk.html) 和 [thread](https://refdocs.praydog.com/api/thread.html)。

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest tests.test_armor_probe -v
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/check_lua.py probes/phase2/MHWilds_UnlockAllLayeredArmor.lua tests/armor/probe.lua
```

4 项测试通过，覆盖 23 个独立 Lua 模拟场景。检查原参数及返回位、空值、失效对象、同址和空入口、重入和交错线程、额度和队列、重载及与成品冲突时停用。Lua 5.4.3 语法通过。未做游戏内测试。
