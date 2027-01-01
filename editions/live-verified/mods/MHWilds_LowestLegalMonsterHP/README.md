# MHWilds_LowestLegalMonsterHP

将《怪物猎人：荒野》中生成的大型怪物血量锁定为**当前任务原生合法血量随机表中的最低档位**。

## 特性
- **完全合法**：直接读取游戏内 `app.user_data.EmParamDifficulty2` 的随机血量概率表与倍率表，针对每个怪物的合法波动范围（`RANGE_0` ~ `RANGE_3`）自动选取概率大于 0 的最低档位；若任务本身为固定血量（`RANGE_0`），则保持原样不动。
- **仅改血量、不改攻击**：只作用于 `DIFFICULTY_RANDOM_TYPE.HEALTH (0)`，保持怪物攻击力等其他参数原版不变。
- **联机安全**：严格校验 `cEnemyContextHolder:get_IsMaster()` 且非网络同步接收的怪物，仅在单人或自己作为任务房主时生效；联机客机自动静默跳过。
- **可视化核对**：在 REFramework 菜单（`Insert -> Script Generated UI`）中实时查看当前任务怪物的原随机档位、锁定后最低合法档位、倍率及最大血量。

## 安装方式（Fluffy Mod Manager）
1. 确保游戏根目录已安装匹配当前版本的 **REFramework (`dinput8.dll`)**。
2. 直接将 `.zip` 压缩包拖入 **Fluffy Mod Manager** 窗口并启用即可。
