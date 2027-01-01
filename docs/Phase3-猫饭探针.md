# Phase 3 · 自炊只读探针

[独立 Lua](../probes/phase3/MHWilds_CustomRandomMealSkills.lua) · [成品与证据](Phase3-进度.md) · [原始声明](evidence/meal.md)

此文件仅供可选排查，未部署到游戏，发布 ZIP 不含探针。按当前要求，本轮没有实机测试或反馈等待。目标为 Windows Steam Build `26623353`、游戏标题 `1.043.00.0`、REF `f9bd6498`、TDB 81。

## 使用边界

- 探针和成品同名。**不可同时加载**，也不要覆盖现有脚本。若将来需要排查，先停用成品并确认对应 autorun 文件已不存在，再将探针单独放入 `reframework/autorun/`。用 `Reset scripts` 加载，在 REF Debug Console 或 `re2_framework_log.txt` 中筛选 `[P3MEAL]`。移除探针并重载后才恢复成品。
- 探针读取回调参数和字段。它不调用游戏业务方法，不建餐效副本，不改游戏数据、实参或返回值，不读写 JSON。日志不含对象地址、玩家信息或存档内容。
- 入口与签名来自本地索引。三个确认回调和结算入口的依据见阶段记录。新增 `app.cMealEffect.addParam(app.user_data.FoodData.cData, System.Boolean)` 返回 `System.Void`，导出键 `addParam493818`。五个入口在索引均无同址别名。初始化复查类型、参数、返回、非零地址及同类重复，异常时整组停采。
- `QUEUED 5/5` 只表示注册请求已提交。看到相应事件才说明命中。若出现 `BLOCKED`，不要按无日志推断游戏流程。每一类读数异常仅报一次 `GAP`，不影响原函数。

## 如何读日志

| 字段 | 可核对的事实 |
|---|---|
| `MAIN#n`、`QUICK#n`、`MYSET#n` | 普通列表、简易选择、游戏原有套餐确认。序号区分每次确认，`f` 是探针帧计数，`t` 是线程 ID。确认入参 `result=0` 表示接受，其他值以无符号 32 位打印 |
| `base`、`indices`、`items` | 基础食材枚举值、追加食材的零基数组下标、对应道具 ID。简易选择另有是否启用追加项 `use` 和数量 `qty` |
| `ADD` | 只在启用随机抽选的调用中取样。`item`、`main`、`innate`、`tables` 为道具 ID、食材分类标记、食材固有技能、固定随机表编号。`before` 和 `after` 来自同一次调用前后的技能数组 |
| `EXEC` | 原生 `FacilityDining.execute` 调用前的追加项数 `count`、最终食材和传入餐效 `native`。这是结算实参，不能单凭这一行断定玩家状态或库存已更新 |
| `OUT` | 没有处在上述确认回调的同线程范围内。包括提前抽选、其他入口、跨线程或作用域已过期的情况，不自动归入上一次自炊 |
| `RESET` | 命中计数 `hits` 排除了未开启抽选的添加操作。`capped` 统计触及单项采样上限的次数 |

若以后要核对，分别在便携烤肉架与帐篷选齐三食材，对比一次取消和一次接受。记录操作入口与同一序号的日志。完整结算预期 `count=2`，按序出现固有 1、随机 1、固有 2、随机 2，剩余槽为空。套餐可能提前完成抽选，不能把缺少内嵌 `ADD` 当作无随机技能。记录实际差异，不据此强制改写槽序。

同一线程的嵌套确认分开记录，超过两帧失效。每 1,800 帧每种确认最多 4 次，范围内的添加与结算分别最多 24 和 12 次，范围外各 4 次。达到上限会停采该项直至下一窗口，避免菜单滚动刷屏。

## 离线复测

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/check_lua.py probes/phase3/MHWilds_CustomRandomMealSkills.lua tests/meal/meal_mock.lua tests/meal/probe.lua
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest discover -s tests -p test_meal_probe.py -v
```

[5 项测试](../tests/test_meal_probe.py) 使用本地类型声明和 [模拟事件](../tests/meal/probe.lua)，通过 Lua 5.4.3 检查。覆盖三条确认路径、原生实参与返回值保留、跨线程、嵌套、过期对象、接口异常、限流、重载及重复或部分注册。没有把模拟日志当作实机记录。
