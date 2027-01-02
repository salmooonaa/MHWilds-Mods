# MHWilds_LowestLegalMonsterHP

将《怪物猎人：荒野》中**新生成**的大型怪物血量随机档位锁定为当前任务原生合法概率表中的**最低非零可达档位**。

## 特性与边界
- **合法且无残表兜底**：直接读取 `app.user_data.EmParamDifficulty2` 的 `_RandomProbabilityTblArray` 与 `_RandomRateTblArray`（按原生 `[0, 99]` 可达权重区间计算）。固定血量任务（仅 1 个可达档）、全零权重、读表不完整或原档不在合法集合内时一律保持原值不动。
- **单次生成作用域、无地址复用串档**：挂接 `app.EnemyManager.setupNetSyncRandomValue`，使用单次 Hook 存储传递上下文并在前后回调校验怪物实例地址、`Basic` 地址、`UniqueIndex`、`EmID`、销毁/移除状态及 `DifficultyRandomArrayForReceiveNet == nil`。
- **独立任务会话核验与房主迁移锁死**：
  - 写入前独立核验 `app.Net_SessionService`（单人离线会话或本机为初始任务房主/本地房主，且排除切换中、离场、结束及等待加入状态）。
  - **房主迁移保护**：若本场任务最初是以联机客机身份加入，即使狩猎中途因原房主掉线而继承成为房主，本 Mod 也会在整场狩猎期间保持停用，不再修改任何怪物（原有怪物仅由游戏原生按人数重算最大血量）。`applyDifficulty_Health` Hook 为纯只读观测，绝不回写档位。
- **仅改血量、不改攻击**：只作用于 `DIFFICULTY_RANDOM_TYPE.HEALTH (0)`，保持怪物攻击力等其他参数原版不变。
- **字体与语言**：通过 `imgui.calc_text_size` 核验中文字体真实可用性，缺字体时默认英文且菜单支持手动切换语言。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `MHWilds_LowestLegalMonsterHP_v1.0.4.zip` 拖入 **Fluffy Mod Manager** 窗口并启用即可。
