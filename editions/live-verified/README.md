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
> - **联机队友范围说明**：按作者需求，`ReduceElementalVFX`、`ReduceHitDustVFX` 与 `MuteTetradShotSFX` **不限定仅本人**，联机中对队友触发的对应属性特效、命中粉尘与强四射击提示音同样生效。

---

## 全部 6 个独立 FMM 压缩包（[dist](dist)）

| # | 独立安装包 | 版本 | 功能概要 |
|---|---|---|---|
| 1 | [MHWilds_CustomRandomMealSkills_v1.0.3.zip](dist/MHWilds_CustomRandomMealSkills_v1.0.3.zip) | v1.0.3 | 自选烹饪随机猫饭技能（保留原版 3 食材流程与消耗，仅在原生 `MealSkillRandomTable` 合法池内自选 2 个随机技能，支持智能表配对、大小技能互斥与嵌套安全计数；非自炊来源与村落/集会所大餐自动跳过） |
| 2 | [MHWilds_LowestLegalMonsterHP_v1.0.4.zip](dist/MHWilds_LowestLegalMonsterHP_v1.0.4.zip) | v1.0.4 | 怪物血量固定最低档位（在 `setupNetSyncRandomValue` 单次生成路径锁定最低非零可达档；独立核验 `Net_SessionService` 单人/初始任务房主身份；支持房主迁移锁死保护——若以客机加入并在中途继承成为房主，整场任务保持停用） |
| 3 | [MHWilds_UnlockAllLayeredArmor_v1.0.5.zip](dist/MHWilds_UnlockAllLayeredArmor_v1.0.5.zip) | v1.0.5 | 常规非 DLC 外观装备幻化解锁（猎人防具/武器与随从防具/武器；排除三张 `DlcLinkData` 表并要求实时 DLC 服务确认非 DLC，付费与未知条目保留原生判定；猎人防具与随从零持有位写入，武器列表临时位翻转带复读校验与熔断告警） |
| 4 | [MHWilds_ReduceElementalVFX_v1.0.2.zip](dist/MHWilds_ReduceElementalVFX_v1.0.2.zip) | v1.0.2 | 减少属性武器攻击特效（五属性 + 可选异常/斩斧盾斧属性解放；POST 还原 `cEffectOverwriteParams`；循环容器永不返回空句柄） |
| 5 | [MHWilds_ReduceHitDustVFX_v1.0.2.zip](dist/MHWilds_ReduceHitDustVFX_v1.0.2.zip) | v1.0.2 | **【新增】** 减少/删除武器命中粉尘特效（物理命中烟尘、硬质弹刀扬尘、弹药擦地碎石扬尘、地面冲击扬尘；POST 还原 `cEffectOverwriteParams`；永不返回空句柄） |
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
  - **持有位集保护**：猎人防具（`cOuterArmorParam.set`）、随从防具（`cOtOuterArmorSet.setPart`）与随从武器（`OtOuterWeaponCurrent`）均**不修改**任何持有位集；猎人武器外观列表（`setupEquipList`/`decide`）的临时位翻转仅针对已核实的常规非 DLC 武器、仅在原位确认为 `false` 时置位，并在 POST 中逐项复读核验还原，任何异常将立即写入错误日志并熔断后续翻转。
  - **关于当前穿搭保存**：游戏本身在保存存档时会记录猎人/随从**当前穿戴的外观槽位**（如 `_OuterArmorCurrent`）；禁用或卸载 Mod 后，原生 `checkUnowned` 可能会将未制作的穿搭脱下或标为未设置。建议启用前备份存档并在卸载前切回已拥有的外观。
- **战斗平衡与日志**：全部 6 个模组不 Hook 弹体碰撞/贯通判定、怪物体积、武器动作帧速或近战卡肉（`HIT_STOP`）；默认 `debug_log = false`，常规游戏不写入调试日志。

### 已验证项 vs 待实机复核项（2027-01-02 更新）

> 实机复测环境：Windows Steam **v1.043.00.0** · Build **26623353** · TDB **81** · REFramework **v1.5.9.1+373**（`870709ed`）· 全程经 **Fluffy Mod Manager** 拖入部署，实机 `re2_framework_log.txt` **0 条报错**。

| 模块 | 离线 Lua 5.4.3 / 构建回归已覆盖 | 已完成实机验证（最新版本号） | 尚未实机验证（仅离线覆盖） |
|---|---|---|---|
| **Mod 1 猫饭 v1.0.3** | 直接 / 嵌套 / 混合调用不重复递增槽位、未知来源与村落大餐不误改、大小技能互斥 | **v1.0.3 帐篷与便携烤肉架双入口均实机通过、0 报错**（帐篷实机吃出 `体术【大】+ 回避术【小】+ 免疫术 + 起身术`，原生四槽顺序与合法池 100% 一致） | — |
| **Mod 2 血量 v1.0.4** | 地址复用（范围1→范围0固定档/网络接收数组）、全零权重/残表跳过、无会话信息跳过、单人/初始房主/客机/本地房主/等待加入、客机继承成为房主后整场锁死停用 | **v1.0.4 单人可变档实机通过、0 报错**：3 个新 Hook（`setupNetSyncRandomValue` / `evNetHostChange` / `applyDifficulty_Health`）全部 `OK`，独立会话核验 `solo (ok_solo)`；10 星历战王锁刃龙任务同图 5 只大型怪物全部核对（锁刃龙 `0→M2`、护凶爪龙 `0→M2`、护雷颚龙 `P1→M2` 锁定 `0.960×`，护辟兽/护火龙原已最低保持） | 固定血量任务（`R0`）对照；联机初始房主 / 客机及中途房主迁移实机测试 |
| **Mod 3 幻化 v1.0.5** | 无 DLC 服务拒放行、付费 DLC 拒放行、性别款式校验、作用域限制、`checkUnowned` 原生执行不绕过 DLC、防具/随从零位集写入、武器单项与批量位还原失败报错与熔断 | **v1.0.5 实机通过、0 报错**：成功读取三张 `_DlcLinkData` 表排除全部 DLC（日志确认 `hunterArmor=1106 (exclDLC=11), otomoArmor=135, otomoWeapon=53 (exclDLC=3), hunterWeapon=620 (exclDLC=14)`）；常规未制作外观穿戴与显示正常、`RestoreFaults=0` | 卸载独立 DLC 插件后的纯净环境未授权内容拦截实机测试；备份存档切档及禁用后冷启动持有位比对 |
| **Mod 4/5 特效 v1.0.2** | Mod 5（隐藏）与 Mod 4（40%）复用同一 `cEffectOverwriteParams` 无标志泄漏、嵌套调用与中断均完整还原原值 | **v1.0.2 实机通过、0 报错**：经 FMM 部署后训练场轻弩测试与前期弓/双刀/近战测试全程 0 报错 | 与根目录 `0.1.3` 混装对比 |
| **Mod 6 强四音效 v1.0.3** | 模拟 ID `777` 在强四关联对象与嵌套调用中触发后仍不被静音、不污染全局；4 个已核实专属 ID 精准静音 | **v1.0.3 实机通过、0 报错**：训练场轻弩实测正常、不隐藏枪口闪光即可静音且保留普通射击/装填声 | 重弩与联机队友强四音效实机对照 |
| **字体回退与打包** | 模拟无字体（保持英文）、仅 Bold（切中文）、Regular（切中文）；打包器拒绝 `reframework/data/demo.json` 与语法错误 Lua；6 包逐字节一致 | **实机通过**：`Auto (EN fallback)` 模式下通过 `calc_text_size` 实机识别 `CJK Font: true (NotoSansSC-Regular.otf)`，中文菜单正常；6 个新 ZIP 均经 FMM 实机部署并加载 | 临时移走本机 `NotoSansSC-*.otf` 后的无字体英文 / 仅 Bold 中文实机复核 |

---

## 本地离线测试与重建压缩包

```powershell
# 1. 重建并校验全部 6 个 FMM 压缩包（自动排除个人配置并校验 Lua 语法）
python editions/live-verified/tools/build_fmm_zips.py

# 2. 运行离线回归测试套件（Lua 5.4.3 行为回归 + 打包器正反例 + ZIP 逐字节核对）
python -X utf8 -B -m unittest editions/live-verified/tests/test_live_verified_mods.py -v
```
