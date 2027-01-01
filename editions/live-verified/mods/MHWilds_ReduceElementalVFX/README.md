# MHWilds_ReduceElementalVFX

《怪物猎人：荒野》**减少属性武器攻击特效** Mod（纯 REFramework Lua 运行时控制，免解包 `.pak` 资源）。

## 核心功能
- **覆盖全 14 种武器属性命中特效**：自动识别游戏原生 `app.EffectID_Hit.ID` 下全部玩家斩击 / 打击 / 突刺 / 弹药 / 弓箭 / 弹反的 **火、水、冰、雷、龙** 属性命中特效（并可选涵盖毒、麻痹、睡眠、爆破、气绝与灼热/龙气爆发特效）。
- **覆盖属性武器附魔/解放特效**：同步支持减弱 `app.EffectID_Common.ID` 下的斩斧属性觉醒/属性解放/压缩解放及盾斧属性剑强化等高亮元素粒子。
- **四种可实时调节的减弱手段**（训练场边打边调，即时生效）：
  1. **缩小尺寸 (`Scale 0% ~ 100%`)**：通过 `cEffectOverwriteParams` 与 `CreatedEffectContainer:setUniformScale()` 缩小属性爆发光效；
  2. **屏蔽次要特效层 (`DISABLE_SUB`)**：去掉致盲的额外闪光/外层火花，保留核心受击反馈；
  3. **加速消散 (`PlaySpeed 1.0x ~ 3.0x`)**：加快属性粒子与残留烟雾消散，不遮挡怪物动作；
  4. **高频连击节流 (`Throttle ms`)**：防止双刀、弓、属性贯通弹等高频多段命中时粒子层层叠加闪瞎屏幕；
  5. **完全屏蔽模式**：可直接将属性命中粒子完全关闭（仅保留物理打击感）。
- **内置训练场抓包日志**：可一键开启实时捕捉当前触发的 `EffectID_Hit` / `EffectID_Common` 名称，方便后续精细定制。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `.zip` 压缩包拖入 **Fluffy Mod Manager** 窗口并启用即可。
