# MHWilds_LowestLegalMonsterHP

将《怪物猎人：荒野》中**新生成**的大型怪物血量随机档位锁定为当前任务原生合法概率表中的**最低非零可达档位**。

## 特性与边界
- **合法且无残表兜底**：直接读取 `app.user_data.EmParamDifficulty2` 的 `_RandomProbabilityTblArray` 与 `_RandomRateTblArray`（按原生 `[0, 99]` 可达权重区间计算）。固定血量任务（仅 1 个可达档）、全零权重、读表不完整或原档不在合法集合内时一律保持原值不动。
- **单次生成作用域、无地址复用串档**：挂接 `app.EnemyManager.setupNetSyncRandomValue`，使用单次 Hook 存储传递上下文并在前后回调校验怪物实例地址、`Basic` 地址、`UniqueIndex`、`EmID`、销毁/移除状态及 `DifficultyRandomArrayForReceiveNet == nil`。
- **独立任务会话核验、过渡态防护与房主迁移/重载锁死**：
  - 写入前独立核验 `app.Net_SessionService`，并在单人与联机分支之前统一检查 `IsQuestJoinWait` 与 `QuestJoinMemberList._IsRecvJoinSyncPacket`，避免等待加入过渡态被误判为单人模式；
  - **房主迁移与脚本重载保护**：仅在观测到干净离线/单人起点后再进入联机任务且确认本机为初始任务房主（槽位 `0` 或本地房主）时才放行；若以客机身份加入并在中途继承成为房主，或在联机任务中途执行 REFramework `Reset scripts` 重载脚本，本 Mod 均保持默认跳过，直到返回干净单人/据点状态开启新任务后才重新判断身份。`applyDifficulty_Health` Hook 为纯只读观测，绝不回写档位。
- **仅改血量、不改攻击**：只作用于 `DIFFICULTY_RANDOM_TYPE.HEALTH (0)`，保持怪物攻击力等其他参数原版不变。
- **字体与语言**：通过 `imgui.calc_text_size` 核验中文字体真实可用性，缺字体时默认英文且菜单支持手动切换语言。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `MHWilds_LowestLegalMonsterHP_v1.0.5.zip` 拖入 **Fluffy Mod Manager** 窗口并启用即可。
