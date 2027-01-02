# MHWilds_ReduceHitDustVFX — 减少/删除武器命中目标粉尘特效

## 功能说明
减少或彻底隐藏武器（近战与远程）命中怪物、地面或物体时扬起的刺眼灰尘/烟雾/碎石粉尘特效，让战斗画面更清爽，不影响任何武器伤害、贯通 Hit 数、卡肉或碰撞判定。

- **物理命中扬尘/打击烟雾**：动态识别 `app.EffectID_Hit.ID` 下的 `PL_*_ZAKU`、`SHINZAKU`、`THROUGH`、`POOH`、`NON_ATTR`、`POINT`（支持全部近战斩击/打击/突刺及弓/弩射击命中）。
- **硬质部位/弹刀扬尘火花**：独立控制 `PL_*_KAN`。
- **弹药/箭矢命中地面/墙体/物体扬尘**：动态识别 `SHELL_COMMON_HIT_GROUND/WALL/CEILING/OBJECT/CHARA` 及 `SHELL_HIT_MARK_*`。
- **地面冲击扬尘系统**：独立控制 `AppEffectManager.requestGroundSmoke`。
- **可选扩展**：支持单独勾选减弱部位破坏/伤口飞屑（`EM_COMMON_PARTS_BREKE_*` / `EM_COMMON_SCAR_PARTS_*`）或会心闪光。
- **3 种减弱模式 + 3 个一键预设**：缩放加速节流 / 彻底删除（0% 粒子）/ 半透明淡化。
- **严格不改机制、异常回滚与调用参数隔离**：纯视觉层处理，永不跳过原函数返回空句柄；修改 `cEffectOverwriteParams` 前先捕获完整的原始 `_Scale` 与 `_BitFlag` 快照，分字段写入并在任意字段写入异常时即时回滚已写字段，POST 中完整还原，防止调用方复用同一参数对象时向属性特效或后续特效泄漏 `_Scale` 或 `DISABLE_MAIN`/`DISABLE_SUB`；按作者需求，联机时有意同样作用于队友的命中粉尘特效。
- 与「减少属性武器攻击特效 (`MHWilds_ReduceElementalVFX`)」枚举集合互斥且参数修改均在 POST 还原，可自由单独或同时启用。
- **字体与语言**：缺中文字体时默认英文，支持手动切换界面语言。

## 前置依赖
- **REFramework**（已安装至游戏根目录）。

## 安装方法（Fluffy Mod Manager）
1. 直接将 `MHWilds_ReduceHitDustVFX_v1.0.3.zip` 拖入 **Fluffy Mod Manager** 窗口。
2. 在 FMM 列表中启用即可，进游戏按 `Insert` 在 `Script Generated UI` 中实时调节参数。
