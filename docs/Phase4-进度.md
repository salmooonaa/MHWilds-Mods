# Phase 4 · 减少属性武器攻击特效

以下记录初版 0.1.0。后续变更见 [0.1.1 复查](0.1.1-复查.md)、[0.1.2 生效排查](0.1.2-实机生效排查.md)和 [0.1.3 连续模拟复查](0.1.3-连续模拟复查.md)。

**已完成 Lua 路线 A 的实现和离线复测。** [独立包说明](../mods/MHWilds_ReduceElementalVFX/README.md) · [当前源码](../mods/MHWilds_ReduceElementalVFX/reframework/autorun/MHWilds_ReduceElementalVFX.lua) · [可选只读探针](Phase4-特效探针.md)。按用户更新后的要求未启动游戏或进行实机验收。没有资产替换、共享脚本或额外安装步骤。

## 静态依据

本机标题 `1.043.00.0`，文件版本 `1.43.0.0`，Steam Build `26623353`，REF Nightly `01482 / f9bd6498`，TDB 81。见[来源与摘要](Phase0-来源.json)、[本机枚举](Phase0-枚举证据.md)、[候选说明](Phase0-特效.md)和[完整重载与字段](evidence/vfx.md)。第三方类型库的文件版本吻合，导出者 Build ID 和 REF 修订未知。新增符号经 Python 检索本地 SQLite 索引，复测用实际声明、参数顺序、枚举值及函数地址生成模拟接口。下列数字均为导出方法 ID，本机仅只读抽查对应的普通玩法函数，脚本不依赖固定地址或偏移。

- **来源和选效**　616518 检查禁用标志和 `_AttackAttr`，调用 1106629 的三参选效重载。`HitInfo` 的攻击对象及所有者参与播放，18713 调用 16748。脚本以 `PlayerManager.getMasterPlayer()`、角色有效性、当前操作者、非 NPC 身份、角色与武器对象交叉判断，弹体另看实际攻击者。武器和命中两张属性表的雷冰顺序相反。六类玩家命中共 30 个五属性 ID 逐一模拟，按完整 ID 与元素表同时核对。另识别毒、麻痹、睡眠、爆破。力量瓶、减气瓶与纯物理层不沿用当前武器的属性。
- **请求边界**　16746 检查 `_ElementID` 和 `_Sub`，16748 生成本次调用的播放列表。命中 1183660 和通用武器 1183628 的 `MoveNext() → System.Boolean` 产出 `EffectManager.RequestInfo`。9110 在自然遍历中读取 8872 后调用长重载 9138。8871 在各元素之间清理 Data、OWParam 和 AddParam。没有主动推进迭代器、拦截全局播放或改共享数据。
- **尺寸与声音**　6447 新建请求参数，6451 初始化默认 UniformScale，6448 复制资源轴向参数，6449 复制现有请求，8873 按具体类型绑定。8864 与 8867 的覆盖和追加合成均使用统一倍率。脚本按实读倍率乘以所选比例，核对具体类型全名后仅改本次私有参数。5918 将播放和停止触发初始化为 `EPVSoundParam.InvalidId = 0xffffffff`，8115 检查此哨兵。目标层只有两项同时无效才在工作列表副本中省略。其余保留原触发并对目标层使用零尺寸。只在 `_Sub=true` 时屏蔽副层，不改声音、物理判定、效果模板或全局发射开关。
- **常驻实例**　8151 的 `setUniformScale(System.Single)` 将命令送至实例，8179 遍历活动对象。附魔、蓄力比例独立，最多保留 16 个有外部引用的循环实例。复用时核对原序号、角色、场景、武器、属性、元素和独占性。未捕获基线的旧实例不写入。切武器、关开关及重载时尝试恢复仍有效的受控实例。混合实例或已结束、改号的容器不做整组修改。
- **日志**　1185051 和本机枚举对应 `ST503=15`。按训练场和本机身份双重限制。标准请求从 `EffectID` 有效字段读取 Container、Element 和 DataContainerIndex，按实例比对登记表，跨入口只合并同帧、同地址、同序号的结果。纯专家请求无可证标准 ID 时留空。首次开启才请求注册两个 ObjectEffectManager 变体的 8 个入口，关闭后不再解引用其参数。每次最多 120 条，菜单显示最近 5 条。
- **选点**　常规 10 个入口为 616518、616523、264629、552271、265362、16748、17877、17878、1183660、1183628。抓包另有 740796、740742、740743、740797、20596、20542、20543、20597。只读探针额外观察 1106629。Python 在全库 methods 按 function 复查这 19 个入口，每个均只有一条同址声明。跳过共址入口，启动时再核对原型、静态性、返回、参数顺序与声明类型。REF 绑定依据见 [SDK 字段及类型接口](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/bindings/Sdk.cpp#L1734-L1898)和[回调存储](https://github.com/praydog/REFramework/blob/f9bd6498fe44658329ed1486b26f7941a872520a/src/mods/ScriptRunner.cpp#L815-L935)。

## 复测结果与边界

```powershell
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B tools/check_lua.py mods/MHWilds_ReduceElementalVFX/reframework/autorun/MHWilds_ReduceElementalVFX.lua probes/phase4/MHWilds_ReduceElementalVFX.lua tests/vfx/run.lua
uv --cache-dir .local/uv-cache run --locked --offline python -X utf8 -B -m unittest discover -s tests -p 'test_vfx*.py' -v
```

Lua 5.4.3 三份语法检查及 **11 个 unittest** 通过。成品 56 个模拟场景、探针 8 个场景，覆盖四模式、连续多层、零和满倍率、雷冰切换、声音触发、跨线程嵌套、换武器、来源冲突、过期容器、不同 Lua 类型包装、损坏配置、重载互斥、日志补全与冲突、手动停用和上限。关闭抓包后追加 80 次模拟标准请求没有新增托管方法调用。用项目打包器另在临时目录验证 ZIP 的 4 项内容、CRC、源码、元数据和字体摘要。

**待实机验证**　入口是否内联或跨帧异步消费、各武器和附魔资源的覆盖、缩放对特殊材质和发光的影响、音效是否一致、怪物预警与物理反馈、真实帧时间、中文显示、FMM 安装卸载均无实机结论。对无法证明归属的来源或无法分离的共享实例优先保留原样。需要继续验证时，可依[原联调设计](Phase0-联调设计.md)对照原生请求和相同视角、武器与动作下的效果。
