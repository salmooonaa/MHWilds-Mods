# 实机验证轻量版 & 扩展模组（`editions/live-verified`）

> 维护者：**绿叶苦瓜**（[@kirikikiri](https://github.com/kirikikiri)）  
> 实机验证环境：Windows Steam **v1.043.00.0** · Build **26623353** · REFramework Nightly（实机全程 **0 报错**）  
> 前置依赖：**仅需 REFramework**（零外部库依赖，不依赖 `_CatLib`）

本目录与仓库根目录的 `0.1.3` 离线模拟版**完全独立共存，不覆盖原有任何代码、压缩包或测试脚本**：
- 包含 **4 个实机验证轻量版模组**（单包 6~9 KB，不锁死 TDB 版本/装备总数/匿名闭包名，幻化覆盖猎人防具/武器 + 随从防具/武器）。
- 额外新增 **2 个实用扩展模组**：**减少/删除武器命中粉尘特效** 与 **屏蔽远程武器「强四射击」音效**。

> **重要兼容性提示（Fluffy Mod Manager）**  
> - **同类互斥**：`CustomRandomMealSkills`、`LowestLegalMonsterHP`、`UnlockAllLayeredArmor`、`ReduceElementalVFX` 四个模组与根目录 `dist/` 中的 `0.1.3` 同名包功能重叠，**请勿在 FMM 中同时勾选两套同名模组**（二选一启用即可）。  
> - **可自由混搭**：新增的 **`MHWilds_ReduceHitDustVFX`（去命中粉尘）** 与 **`MHWilds_MuteTetradShotSFX`（屏蔽强四音效）** 均完全独立，既可搭配本目录模组，也可直接搭配根目录 `0.1.3` 模组一起使用，零冲突。

---

## 全部 6 个独立 FMM 压缩包（[dist](dist)）

| # | 独立安装包 | 版本 | 功能概要 | 实机验证要点 |
|---|---|---|---|---|
| 1 | [MHWilds_CustomRandomMealSkills_v1.0.2.zip](dist/MHWilds_CustomRandomMealSkills_v1.0.2.zip) | v1.0.2 | 自选烹饪随机猫饭技能（保留原版 3 食材流程与消耗，仅在原生 `MealSkillRandomTable` 合法池内自选 2 个随机技能，支持智能表配对与预设） | 实机帐篷自炊验证替换生效、0 报错；自动跳过村落/集会所大餐 |
| 2 | [MHWilds_LowestLegalMonsterHP_v1.0.3.zip](dist/MHWilds_LowestLegalMonsterHP_v1.0.3.zip) | v1.0.3 | 怪物血量固定最低档位（单人/房主端锁定当前任务合法概率表非零最低档，不改攻击力/固定血量任务） | HunterPie 实测 10 星历战王锁刃龙连续 3 场锁定 `76762`（`0.96×`）；训练场木桩 0 异常 |
| 3 | [MHWilds_UnlockAllLayeredArmor_v1.0.4.zip](dist/MHWilds_UnlockAllLayeredArmor_v1.0.4.zip) | v1.0.4 | 外观装备幻化全解锁（猎人防具 612 + 猎人武器 634 + 随从防具 141 + 随从武器 54，运行时无损临时位翻转，不改写存档） | 实机验证穿戴未制作猎人防具/武器及随从幻化，出帐篷正常显示、0 报错 |
| 4 | [MHWilds_ReduceElementalVFX_v1.0.1.zip](dist/MHWilds_ReduceElementalVFX_v1.0.1.zip) | v1.0.1 | 减少属性武器攻击特效（五属性 + 可选异常/斩斧盾斧属性解放；支持缩放、去次要层、加速消散、连击节流、0% 隐藏与 4 个预设） | 弓 / 双刀 / 轻弩训练场实测 0 报错；循环容器永不返回空句柄 |
| 5 | [MHWilds_ReduceHitDustVFX_v1.0.1.zip](dist/MHWilds_ReduceHitDustVFX_v1.0.1.zip) | v1.0.1 | **【新增】** 减少/删除武器命中粉尘特效（物理命中烟尘、硬质弹刀扬尘、弹药擦地碎石扬尘、地面冲击扬尘；支持缩放/淡化/0% 删除） | 与 Mod 4 枚举集合完全互斥、零冲突；弓/轻弩/近战实测 0 报错 |
| 6 | [MHWilds_MuteTetradShotSFX_v1.0.2.zip](dist/MHWilds_MuteTetradShotSFX_v1.0.2.zip) | v1.0.2 | **【新增】** 屏蔽远程武器「强四射击」音效（精准静音第 4/6 发攻击力提示音 `396423024` 与第 4 发后底音 `1579882865`，弓/轻重弩通用） | 实机实测轻弩/弓不隐藏枪口闪光即可彻底静音，不影响强四攻击/会心加成 |

---

## 安装与字体说明

1. 确保游戏根目录已安装兼容版本的 **REFramework (`dinput8.dll`)**。
2. 从 [dist](dist) 下载所需 `.zip` 压缩包，直接拖入 **Fluffy Mod Manager** 并在 **`REFramework Scripts`** 分类下启用即可。
3. 进游戏按 `Insert` → 展开 **`Script Generated UI`** 即可实时调整各模组选项（配置自动保存至 `reframework/data/mhws_*.json`）。
4. **轻量中文字体策略**：为保持单包 6~9 KB 轻量且避免 FMM 字体冲突，本合集不重复内置 8 MB 字体文件；若 `reframework/fonts/` 下已有 `NotoSansSC-Regular.otf`（或 `Bold`）会自动加载完整中文界面，缺失时自动优雅切换为完整英文界面（不会乱码）。

---

## 机制安全与合法性核查

- **零战斗平衡破坏**：全部 6 个模组对弹体碰撞/贯通判定（`mcShellColHit`/`mcShellPlPenetrateHit`）、怪物体积/大小金、武器动作帧速/攻击判定盒、近战卡肉（`HIT_STOP`）均为 **0 Hook、0 修改**，不影响远程武器 Hit 数或任何技能数值。
- **零日志堆积**：默认全部 `debug_log = false`，正常狩猎过程写入 0 行日志。
- **Mod 1 自炊合法表规则速查**（保持默认严格模式即 100% 合法；完整 16 种食材对照、表 1/表 2 逐项权重概率及表 4~9 村落大餐区分请见 [MHWilds_CustomRandomMealSkills 详细对照说明](mods/MHWilds_CustomRandomMealSkills/README.md)）：
  - **普通追加食材（【小】技能）+ 任意佐料** → `表 1 + 表 1`（仅表 1 的 13 个技能）
  - **高级追加食材（【大】技能）+ 任意佐料** → `表 2 + 表 1`（最多 1 个 `[仅表2]` 技能 + 1 个表 1 技能）
  - `[仅表2]`（4 个）：餐点体术【小】、餐点回避术【小】、餐点毅力【小】、餐点无常术【小】
  - `[仅表1]`（1 个）：餐点起身术
  - 双表通用（12 个）：骑乘好手、解体铁人、逃走术、坚定不移术、随从指导术、蛮干术、长靴术、火场怪力、休息术、财运术、垂钓好手、指挥术

## 重建压缩包

```powershell
python editions/live-verified/tools/build_fmm_zips.py
```
