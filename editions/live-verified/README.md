# 实机验证轻量版 & 扩展模组（`editions/live-verified`）

> 维护者：**绿叶苦瓜**（[@kirikikiri](https://github.com/kirikikiri)）  
> 测试与目标环境：Windows Steam **v1.043.00.0** · Build **26623353** · TDB **81** · 本地实机 REFramework **v1.5.9.1+373**（`870709ed`），离线回归测试基于 **Lua 5.4.3**（对齐 REF Nightly 01482 / `f9bd6498` 行为）  
> 前置依赖：**仅需 REFramework**（零外部库依赖，不依赖 `_CatLib`）

本目录与仓库根目录的 `0.1.3` 离线模拟版**完全独立共存，不覆盖原有任何代码、压缩包或测试脚本**：
- 包含 **4 个轻量版模组**（单包 7~14 KB，不内置大体积字体，幻化覆盖常规非 DLC 猎人防具/武器与随从防具/武器）。
- 额外新增 **2 个实用扩展模组**：**减少/删除武器命中粉尘特效** 与 **屏蔽远程武器「强四射击」音效**。

> **重要兼容性提示（Fluffy Mod Manager）**  
> - **同类互斥**：`CustomRandomMealSkills`、`LowestLegalMonsterHP`、`UnlockAllLayeredArmor`、`ReduceElementalVFX` 四个模组与根目录 `dist/` 中的 `0.1.3` 同名包功能重叠，**请勿在 FMM 中同时勾选两套同名模组**（二选一启用即可）。  
> - **混搭说明**：新增的 `MHWilds_ReduceHitDustVFX` 与 `MHWilds_MuteTetradShotSFX` 均为独立单文件脚本；与本目录 `MHWilds_ReduceElementalVFX` 在 `EffectID_Hit`/`EffectID_Common` 上监听互斥枚举，且两个特效脚本均会在 POST 中还原 `cEffectOverwriteParams` 原值以隔离调用方参数复用（与根目录 `0.1.3` 混装尚未实机对照，请按需在测试环境核对）。  
> - **联机队友范围说明（有意设计差异）**：按作者实际联机观感需求，`ReduceElementalVFX`、`ReduceHitDustVFX` 与 `MuteTetradShotSFX` **有意保留对联机队友同样生效**（并非仅限本机玩家来源），以彻底减轻多人联机时的光污染与强四提示音干扰；如需仅限本机来源，请选用根目录 `0.1.3` 对应版本。

---

## 全部 6 个独立 FMM 压缩包（[dist](dist)）

| # | 独立安装包 | 版本 | 功能概要 |
|---|---|---|---|
| 1 | [MHWilds_CustomRandomMealSkills_v1.0.4.zip](dist/MHWilds_CustomRandomMealSkills_v1.0.4.zip) | v1.0.4 | 自选烹饪随机猫饭技能（保留原版 3 食材流程与消耗，**强制始终按当前食材对应的合法随机表校验**，任何 UI 开关或手改 JSON 均不可绕过或写入村落大餐/跨表技能；支持双表智能配对、大小技能互斥、嵌套安全计数与 **5 套预设**） |
| 2 | [MHWilds_LowestLegalMonsterHP_v1.0.5.zip](dist/MHWilds_LowestLegalMonsterHP_v1.0.5.zip) | v1.0.5 | 怪物血量固定最低档位（在 `setupNetSyncRandomValue` 单次生成路径锁定最低非零可达档；独立核验 `Net_SessionService`，在单人/联机分支前统一拦截 `IsQuestJoinWait` 过渡态；支持**房主迁移锁死 + 联机中途 `Reset scripts` 防护**——未观测到干净离线起点或客机继任房主时整场任务保持停用） |
| 3 | [MHWilds_UnlockAllLayeredArmor_v1.0.6.zip](dist/MHWilds_UnlockAllLayeredArmor_v1.0.6.zip) | v1.0.6 | 常规非 DLC 外观装备幻化解锁（猎人防具/武器与随从防具/武器；排除三张 `DlcLinkData` 表并要求实时 DLC 服务确认非 DLC；猎人防具与随从**零持有位写入且穿搭写入严格限定于用户确认作用域 + 前后存档槽/对象一致性校验**；武器列表临时位翻转采用**不丢弃的残留恢复队列**，支持帧/重载/保存前自动重试与脏保存拦截熔断） |
| 4 | [MHWilds_ReduceElementalVFX_v1.0.3.zip](dist/MHWilds_ReduceElementalVFX_v1.0.3.zip) | v1.0.3 | 减少属性武器攻击特效（五属性 + 可选异常/斩斧盾斧属性解放；写前完整快照、字段分步写入异常即时回滚 + POST 还原 `cEffectOverwriteParams`；循环容器永不返回空句柄；联机有意包含队友特效） |
| 5 | [MHWilds_ReduceHitDustVFX_v1.0.3.zip](dist/MHWilds_ReduceHitDustVFX_v1.0.3.zip) | v1.0.3 | **【新增】** 减少/删除武器命中粉尘特效（物理命中烟尘、硬质弹刀扬尘、弹药擦地碎石扬尘、地面冲击扬尘；写前完整快照、异常即时回滚 + POST 还原 `cEffectOverwriteParams`；永不返回空句柄；联机有意包含队友特效） |
| 6 | [MHWilds_MuteTetradShotSFX_v1.0.3.zip](dist/MHWilds_MuteTetradShotSFX_v1.0.3.zip) | v1.0.3 | **【新增】** 屏蔽远程武器「强四射击」音效（默认仅过滤实机已核实的专属 ID `1579882865`/`2068392802` 与 `396423024`/`763019119`，动态观测仅用于诊断不参与全局静音） |

---

## 安装与字体 / 语言说明

1. 确保游戏根目录已安装兼容版本的 **REFramework (`dinput8.dll`)**。
2. 从 [dist](dist) 下载所需 `.zip` 压缩包，直接拖入 **Fluffy Mod Manager** 并在 **`REFramework Scripts`** 分类下启用即可。
3. 进游戏按 `Insert` → 展开 **`Script Generated UI`** 即可实时调整各模组选项（配置自动保存至 `reframework/data/mhws_*.json`）。
4. **轻量中文字体与语言策略**：
   - 为保持单包 7~14 KB 轻量且避免 FMM 字体冲突，本合集不内置 8 MB 字体文件。
   - 全部 6 个脚本均通过 `imgui.calc_text_size` 实测中文字符渲染宽度来确认 `NotoSansSC-Regular.otf` 或 `NotoSansSC-Bold.otf` 是否真实可用（不把 `imgui.load_font` 返回的索引 `0` 当作中文字体存在）。
   - 默认模式 `Auto (EN fallback)`：检测到真实可用中文字体时自动显示中文，缺失时自动保持完整英文界面（避免出现 `????` 乱码）；菜单内亦提供显式语言切换（`Auto` / `English` / `中文`）。

---

## 机制安全、存档边界与验证覆盖矩阵

### 存档与合规边界说明
- **Mod 3（幻化）**：
  - 仅在本人外观界面与读档检查作用域内放行已确认为常规非 DLC 且部位/款式有效的条目；付费 DLC 或 DLC 服务未就绪/归属未知的条目一律保留游戏原生判定。
  - **持有位集保护与确认作用域**：
    - 猎人防具（`cOuterArmorParam.set`）、随从防具（`cOtOuterArmorSet.setPart`）与随从武器（`OtOuterWeaponCurrent`）均**不修改**任何持有位集，且所有直接槽位回退写入均**严格限定于用户确认作用域**（`GUI080200HunterOuterEquipList.decide/callbackDecide`、`GUI080200OtomoOuterEquipList.decide/callbackDecide`、`GUI080200OtomoOverview.<callbackDecide>b__11_0`），排除浏览、预览、取消、读档与作用域外调用，并在 PRE/POST 复核当前存档槽与目标对象地址一致；
    - 猎人武器外观列表（`setupEquipList`/`decide`）因原生直接读取 `cEquipParam._OuterWeaponFlagParam` 位集，采用受控临时位翻转：仅针对已核实的常规非 DLC 且原位明确为 `false` 的条目置位；置位前即登记到持久化恢复队列（`active_flipped_bits` / `failed_restore_bits`），还原失败时**绝不丢弃恢复记录**，立刻触发熔断并在 `re.on_frame`、`re.on_script_reset`、`cEquipParam.setupBeforeSave*`、`cOuterWeaponFlagParam.setupBeforeSave` 及保存请求前持续重试还原；若在手动/自动保存触发时仍有无法清零的残留临时位，将拦截该次脏保存并弹出红字告警。
  - **关于当前穿搭保存**：游戏本身在保存存档时会记录猎人/随从**当前穿戴的外观槽位**（如 `_OuterArmorCurrent`）；禁用或卸载 Mod 后，原生 `checkUnowned` 可能会将未制作的穿搭脱下或标为未设置。建议启用前备份存档并在卸载前切回已拥有的外观。
- **战斗平衡与日志**：全部 6 个模组不 Hook 弹体碰撞/贯通判定、怪物体积、武器动作帧速或近战卡肉（`HIT_STOP`）；默认 `debug_log = false`，常规游戏不写入调试日志。

### 已验证项 vs 待实机复核项（2027-01-02 第 2 轮实机复测更新）

> 实机复测环境：Windows Steam **v1.043.00.0** · Build **26623353** · TDB **81** · REFramework **v1.5.9.1+373**（`870709ed`）· 全程经 **Fluffy Mod Manager** 替换部署 5 个更新包，冷启动 + 两次 `Reset scripts` 重载及实机测试后 `re2_framework_log.txt` **0 条报错**（`mhws_errors=0`）。  
> 离线回归测试：基于本地真实 **Lua 5.4.3 / `luac` 5.4.3** 运行 11 项行为与故障注入用例 + 打包器正反例 + 6 包逐字节一致性核对（7/7 `OK`）；本轮 6 项新增用例均已在修复前提交 `70819f8` 上复现失败并在修复后通过。

| 模块 | 离线 Lua 5.4.3 / 构建回归已覆盖 | 已完成实机验证（最新版本号） | 尚未实机验证 / 待实机复核 |
|---|---|---|---|
| **Mod 1 猫饭 v1.0.4** | 直接/嵌套/混合计数、未知来源与村落大餐跳过、大小技能互斥；**P2-4**：即使手改 JSON 设 `strict_table_match=false` + `allow_all_random_tables_in_ui=true` 亦无法写入大餐技能 `18` 或跨表技能；3 预设旧 JSON 自动升级兼容至 **5 套预设** | **v1.0.4 实机通过、0 报错**：旧版 3 预设 JSON 自动平滑扩充至 5 套且保留预设 1~3；实机做饭确认同系互斥拦截（`conflict_already_active_or_mutex`）与表 2 精准合法替换（`餐点回避术【小】 [REPLACED (exact_table)]`）；另前序 `v1.0.3` 已双测帐篷与便携烤肉架 | 不同餐食类型（大餐/集会所）与展示开关选中大餐技能实机拦截对照 |
| **Mod 2 血量 v1.0.5** | 地址复用、全零权重/残表跳过、无会话跳过、单人/初始房主/客机/本地房主/房主迁移；**P1-3**：客机继任房主后执行 `Reset scripts`（含成员槽复用 `me=0,host=0`）仍锁死不改血量，返回单人后新任务恢复；**P2-5**：`online=false` 且 `IsQuestJoinWait=true` 拒绝误判为单人 | **v1.0.5 单人可变档与单人重载实机通过、0 报错**：3 个 Hook 全部 `OK`，`solo (ok_solo)` 下 5 只大型怪物（护辟兽/护凶爪龙/护雷颚龙/护火龙/锁刃龙）全部锁定至 `R2` 最低档 `M2 (-2) [0.960×]`；单人执行 `Reset scripts` 重载后仍正确识别 `solo (ok_solo)` | 固定血量任务（`R0`）对照；联机初始房主、客机、房主迁移及联机中途 `Reset scripts` 实机验证 |
| **Mod 3 幻化 v1.0.6** | 无 DLC 服务/付费 DLC/性别款式拦截、`checkUnowned` 原生执行、零位集写入；**P1-1**：`off()` 抛异常与回读仍 `true` 均保留恢复队列、阻塞脏保存，并在故障解除后经 `on_frame` / `on_script_reset` / `setupBeforeSave` 实际还原为 `false`；**P1-2**：猎人与随从 setter 在作用域外、预览、取消及前后切换存档槽时均不写入，仅确认作用域写入 | **v1.0.6 实机通过、0 报错**：全部 **38 个 Hook 均为 `OK`**（含新增确认/取消作用域、`setupBeforeSave*`、`requestSaveData*`）；三张 `_DlcLinkData` 表排除全部 DLC（`hunterArmor=1106 (exclDLC=11), otomoArmor=135, otomoWeapon=53 (exclDLC=3), hunterWeapon=620 (exclDLC=14)`）；未制作常规猎人防具与随从外观均正常确认穿戴、`RestoreFaults=0 (Pending=0)` | 备份存档保存并退出游戏冷启动后的持有位逐位比对；卸载独立 DLC 插件后的纯净环境未授权内容拦截实机验证 |
| **Mod 4/5 特效 v1.0.3** | 参数复用隔离、嵌套调用还原；**P2-6**：使用 `_set_errors` 注入 `_BitFlag` 与 `_BitFlag._Value` 写入异常，验证 Mod 4 与 Mod 5（Mode 1 & Mode 2）均即时将已写的 `_Scale` 完整回滚至 `1.0` 且后续调用不受影响 | **v1.0.3 实机通过、0 报错**：FMM 替换部署后实机攻击测试画面正常、无参数残留或异常报错（按作者需求，联机有意保留对队友特效生效） | 与根目录 `0.1.3` 混装对比 |
| **Mod 6 强四音效 v1.0.3** | 模拟 ID `777` 在强四关联对象与嵌套调用中触发后仍不被静音、不污染全局；4 个已核实专属 ID 精准静音 | **v1.0.3（本轮无代码改动）实机通过、0 报错**：训练场轻弩实测正常、不隐藏枪口闪光即可静音且保留普通射击/装填声 | 重弩与联机队友强四音效实机对照 |
| **字体回退与打包** | 无字体（英文）、仅 Bold（中文）、Regular（中文）；打包器拒绝 `reframework/data/demo.json` 与语法错误 Lua；全部 6 个 ZIP 经真实 `luac` 5.4.3 校验且逐字节一致 | **实机通过**：FMM 替换部署 5 个升级包全部正常加载，`Auto (EN fallback)` 下识别 `CJK Font: true (NotoSansSC-Regular.otf)` | 临时移走本机 `NotoSansSC-*.otf` 后的无字体英文 / 仅 Bold 中文实机复核；FMM 卸载复核 |

---

## 本地离线测试与重建压缩包

```powershell
# 1. 重建并校验全部 6 个 FMM 压缩包（自动排除个人配置并校验 Lua 语法）
python editions/live-verified/tools/build_fmm_zips.py

# 2. 运行离线回归测试套件（Lua 5.4.3 行为回归 + 打包器正反例 + ZIP 逐字节核对）
python -X utf8 -B -m unittest editions/live-verified/tests/test_live_verified_mods.py -v
```
