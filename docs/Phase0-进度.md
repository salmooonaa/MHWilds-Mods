# Phase 0 · 四项方案与核验进度

**方案已通过**　2026-12-31 19:58（UTC+8）收到“通过phase0”。随后按用户“不需要再进行实机测试了，先把所有的目标完成”继续实现和离线验证。未再次提取类型库。最新结果以[交付记录](Phase5-进度.md)为准。

本机标题 **1.043.00.0**，Steam Build **26623353**，REF **01482 / f9bd6498**，TDB **81**。按用户调整后的要求，使用现成的第三方类型库和本机枚举交叉核对。**第三方导出者的 Steam Build ID 和 REF 修订未知。** 下列方法是经过查证的候选。它们的运行时顺序、是否内联、单例是否就绪、参数语义和实际效果仍待本机确认。

| 顺序与方案 | 首轮关注点 | 需要实机判定 | 静态证据 |
|---|---|---|---|
| 1 · [血量](Phase0-血量.md) | `setupNetSyncRandomValue`、`getDifficultyRateRandom`、`applyDifficulty_Health`、`getMaxHealth_Difficulty` | 任务房主与大厅分离，正权重最低档、固定档、人数修正和同步先后。禁止另抽原值 | [101 条方法及 143 个字段](evidence/hp.md) |
| 2 · [幻化](Phase0-幻化.md) | 列表生成、`isVisibleItem`、`isHaveOuterArmor`、`getOuterArmorFlag` | 合法目录、制作门槛、付费所有权、穿戴和读档能否分开。重进和卸载若不能兼顾先报告 | [68 条方法、142 个字段和 12 个属性](evidence/armor.md) |
| 3 · [猫饭](Phase0-猫饭.md) | 两入口、`addRandomTableParam`、`addRandomData`、`addSkill` 与猎人结算 | 随机行也携带体耐攻防。须复原有序联合分布，只影响两个随机技能，不能整行置换 | [171 条方法、286 个字段和 15 个属性](evidence/meal.md) |
| 4 · [属性特效](Phase0-特效.md) | `playHitMarkEffect`、`getHitEffectID`、`EPVExpertHit.playEffect` 及播放实例 | 本地归属、ID 与容器、四种模式、常驻光和音效分离。先走 Lua 路线 A，不擅自切换资产方案 | [234 条方法、302 个字段和 18 个属性](evidence/vfx.md) |

每份证据都含声明类型、父类、字段、重载原型、参数类型与修饰、返回值、函数共享情况和原件指针。清单也收录只读访问器、对照项和明确应避开的入口。各阶段的可选诊断脚本在 `probes/`，不进发布包。[原联调设计](Phase0-联调设计.md)保留反例和验收场景。

## 数据来源与差异

- 使用 [dzxrly 的 build-data](https://github.com/dzxrly/MHWS-NS2-Graphics-Preset-for-PC/releases/tag/build-data) 附件 `939721460`。[作者说明](https://github.com/dzxrly/MHWS-NS2-Graphics-Preset-for-PC/blob/8defe00db5c8cf900a40d4641e00dc2f0734b9e3/tools/README.md#L51)所列 Steam 程序版本 `1.43.0.0` 与本机 EXE 一致。2026-12-25 是附件更新时间，不能据此推定导出日期。[来源与完整摘要](Phase0-来源.json)分别记录本机和第三方证据。
- 经 GitHub 官方插件核对发布信息，直接下载用户指定的附件。70,792,590 字节的 gzip 与发布元数据、独立校验文件三者一致。解压后 2,022,224,718 字节，Python 完整解析、SQLite 检查和 SHA-256 复验通过。排除空名哨兵后共 323,106 个具名类型、1,970,966 条 TDB 方法、711,768 个字段、61,189 个属性。另有反射成员，未混入重载证据。
- [本机枚举](Phase0-枚举证据.md)共 11,123 组、156,463 项。第三方 TDB 中有 10,557 组同名枚举。131,493 项原值一致，7,505 项按已声明的有符号宽度还原后一致。另 2 项为无符号 64 位最高位，位模式相同、数值写法有别，单独保留。566 组共 17,463 项没有同名类型，其中 565 组来自 `via`，1 组来自 `mpl_`。反向检索另有 33 个 TDB 独有枚举类型名，均涉及泛型表示。没有把缺失项计为通过。本机对照差异明细（本地文件 `.local/enum-diff.tsv`）可由 Python 重建。
- 本机 `app.*` 的 8,161 组均能对应。四项清单选中的 **66 组、5,206 个枚举值**全部按名称与类型对应，其中 144 个需有符号还原。所选成员中没有用缺失的引擎枚举填补参数语义。按清单逐项回读原始 JSON，去重验证了 1,773 个指针，涉及 289 个声明类型、567 条方法、872 个字段和 45 个属性。跨包引用同一声明只计一次。

## 2026-12-31 · 离线准备

- Windows PowerShell 7.7.0，uv 0.12.1，项目内 CPython 3.13.14 和 ijson 3.6.0。初始目录含三份说明，无 Git 仓库、现成工具或导出。用户确认首次安装无旧存档。
- Steam AppID 2246340，下载时 `buildid=0`。16:43:31（UTC+8）`D:\Steam\logs\content_log.txt` 记录安装完成，`steamapps\appmanifest_2246340.acf` 显示 `StateFlags=4`、`buildid=26623353`。主程序文件版本 1.43.0.0，SHA-256 见来源清单。
- 16:44 检查游戏根目录，未见 `dinput8.dll`、`reframework/`、`natives/`、`pak_mods/`、REF 日志或导出。AppData 回退位置也无当前日志及导出。新增文件与可清理项见安装与清理（本地文件 `安装与清理.md`）。
- 已核对 REF Nightly 01482 构建包与发布包摘要及包内修订号。已检查 FMM v3.086 压缩包内部版本和 CRC。已本地编译与 REF 对应的 Lua 5.4.3 检查器。来源和复查命令见[工具记录](../refs/README.md)。
- 简体中文字体与许可已核对上游对象 ID，Windows 字形表抽查 95 个菜单用字、符号和数字均存在。尚待 REF 内验证。
- 23 项离线测试通过，覆盖构建识别、日志隔离、损坏文件、重载、枚举还原、原件指针、地址共享、旧索引、Lua 正反例和误执行防护。另用 1 GiB 合成数据独立验证流式读取，建库 68.3 秒，Python 峰值工作集约 25.5 MiB。此数字不包含游戏或 REF。

## 2026-12-31 · 实机准备

- 17:57–18:03（UTC+8）原版启动和退出。用户确认标题版本 `1.043.00.0`。没有旧存档，尚未验证读档和训练场。
- 18:05 游戏已退出，复核主程序与清单后仅新增官方 `dinput8.dll`，安装后摘要与包内一致。
- 18:10 本次 `re2_framework_log.txt` 记录游戏名 `mhwilds`、正确游戏路径、修订 `f9bd6498fe44658329ed1486b26f7941a872520a`、TDB 81 和 Lua 初始化完成。无项目脚本时启动段已有 13 条 error，保留为基线，不将其当作已消除或与后续功能无关。
- 用户打开调试控制台和开发菜单后画面停顿。源码[菜单初始化顺序](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/tools/ObjectExplorer.cpp#L362-L388)及[类型和枚举处理](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/tools/ObjectExplorer.cpp#L4822-L4849)与日志吻合。18:20:56 已写完 11,123 组本机枚举。18:24 起另一轮导出持续打印类型。调试控制台会[增加额外日志输出](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/REFramework.cpp#L2889-L2905)，本次未单独测定其耗时影响。
- 19:15:58 游戏退出，未强制结束进程。游戏目录及 AppData 无完整或残缺 JSON。按用户指示不再重提。直接删除被自动审批拦截，已将 5 个日志和重复头文件移出游戏目录，在项目内暂存并复核。详见清理记录（本地文件 `安装与清理.md`）。

## 实施与交付边界

Phase 0 截止时只完成资料、工具和方案。后续已按最新要求跳过实机测试，采用中文菜单、每包独立字体许可和 JSON 配置，使用项目署名 MHWilds Mod Project。FMM 及游戏内效果均不计为已验收。
