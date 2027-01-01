# MHWilds_MuteTetradShotSFX — 屏蔽远程武器技能「强四射击」音效

## 功能说明
精准静音远程武器（弓 / 轻弩 / 重弩）触发 **「强四射击 (Tetrad Shot)」** 技能时播放的提示音效，**完全保留**普通射击声、装填声、会心声、弹药命中声以及强四射击本身的全部攻击/会心加成机制。

- **精准锁定双层 Wwise 事件**：通过实机同轴校验 `app.EffectID_Common.ID.PL_SKILL_ASSAULT_SHOT`（`11_pl_skill_009.efx`）与 `soundlib.SoundManager.postEvent`，锁定强四射击自带的两个专属音频事件：
  - 强四生效射击底音（第 4 发起每发 +3ms）：`TriggerId = 1579882865` / `EventId = 2068392802`
  - 强四第 4 发 & 第 6 发高亮提示音（+31~32ms）：`TriggerId = 396423024` / `EventId = 763019119`
  弓、轻弩、重弩全通用，无需隐藏枪口闪光即可彻底静音。
- **可选附加功能**：默认仅静音音效；面板中亦提供可选开关，可按需顺带隐藏强四射击触发时的技能闪光特效（默认关闭）。
- **纯音频层零副作用**：只拦截 Wwise 音频派发，绝不影响任何武器伤害、会心率、射速或 Hit 数。

## 前置依赖
- **REFramework**（已安装至游戏根目录）。

## 安装方法（Fluffy Mod Manager）
1. 直接将 `MHWilds_MuteTetradShotSFX_v1.0.2.zip` 拖入 **Fluffy Mod Manager** 窗口。
2. 在 FMM 列表中启用即可。
