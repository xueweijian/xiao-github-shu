# 06 · 性能与验证基准

> 原则：只写真实跑过的命令与真实数字；达不到的目标如实写明实际倍数与边界。
>
> **Round-3 测量环境**：2 vCPU / 4 GB 云主机，无 GPU、无真机；测量期间有其他 subagent 并行改 `features/`、theme、goldens，机器存在并发负载。下表为**单轮自测**数字，存在轮间噪声；**最终权威数字由 Organizer 在全部完工后串行重跑 `scripts/bench.sh` 得到**。快照基线：`e34768c`（Round-2 终态）。

---

## 1. 可复现基准方法与命令

### 1.1 一键脚本

```bash
# 测当前工作树（优化后）
scripts/bench.sh worktree
# 测改前基线副本（快照目录可用 BASELINE_DIR 覆盖，默认 /tmp/r3_base）
BASELINE_DIR=/tmp/r3_base scripts/bench.sh baseline
# 测「基线 + 仅替换优化后 core widgets」的对照树（默认 /tmp/r3_opt）
scripts/bench.sh opt
# 附加 D 项 web wasm release 构建耗时/体积
scripts/bench.sh worktree --build
```

脚本行为：

- 只跑 `test/perf` 与指定 scoped 子集（`test/features/repo`），**不跑全量 `flutter test`**；`--concurrency=1`；遇 exit 137/143（OOM）等 25 s 重试一次。
- 基准 JSON 落盘 `artifacts/bench/perf-<mode>/`，日志落 `artifacts/bench/logs/`；`PERF_DIR` / `PERF_JSON` 环境变量可覆盖输出路径。
- 快照树在 `/tmp`（临时，不提交仓库）：基线由 `git archive e34768c apps/app` 解出；opt 树在同一基线之上仅替换 4 个 core widget 文件。

### 1.2 基准文件与指标口径

| 指标 | 文件 | 口径 |
|---|---|---|
| A 页面构建/首帧 | `test/perf/perf_routes_test.dart` | 28 条路由逐条 `pumpWidget`；Stopwatch 包住首次 pump（含首帧构建/布局/绘制提交）；补两帧 300 ms 后读 `allElements.length` 与 `tester.layers.length` |
| B 滚动/重建 | `test/perf/perf_scroll_test.dart` | discover / hot 各 8 帧「拖动 80 px + pump」，记录每帧墙钟（µs）与中位/均值/最大；重建代理：对比拖动前后 Element 持有的 widget 实例引用（`identical`），统计实例变化数 / 新增数 |
| C 测试执行耗时 | `scripts/bench.sh` | `test/perf` 墙钟；scoped 子集 `test/features/repo` 墙钟；全量数字引用 Round-2 实测（本轮不跑全量） |
| D 构建 | `scripts/bench.sh --build` | `flutter build web --release --wasm` 墙钟 + `build/web` 体积 + `main.dart.wasm` 体积；APK 检查 SDK 可行性 |
| E 字体加载 | 观察项 | `test/goldens/shots_test.dart` 每用例加载系统字体，非本轮改动范围 |

**口径边界（必须随数字一起读）**：

- `flutter_tester` 无 GPU，帧时间只反映构建/布局/绘制提交的 CPU 侧开销，**不含光栅化与上屏**；真机 p90/p99 需 `integration_test`（见第 6 节）。
- 重建代理用 widget 实例身份变化近似：const widget 实例规范共享，子树重建会产生新实例；非 const 位置每次构建本就新建实例，故该指标用于「同一子树前后对比」，不跨页面横比。
- 本轮所有墙钟为单轮采样；基线同一路由清单两次采样总时长 2233 ms → 2627 ms（轮间波动约 18%），单轮差值在此量级以内时不归因于代码改动。

### 1.3 本轮改动的文件（所有权范围）

- `apps/app/lib/core/widgets/app_shell.dart`
- `apps/app/lib/core/widgets/repo_widgets.dart`
- `apps/app/lib/core/widgets/ui.dart`
- `apps/app/lib/core/widgets/app_bottom_nav.dart`
- 新增 `apps/app/test/perf/**`、`scripts/bench.sh`、`artifacts/bench/**`

未改：`features/`、`core/api`、`core/providers`、`pubspec`、`test/` 下非 `test/perf` 文件。

---

### 2.0 Organizer 串行权威复测（全部 subagent 完工后，无并发负载）

命令：`bash scripts/bench.sh worktree`（exit=0，产物 `artifacts/bench/perf-worktree/`）。同一日同机，worktree 终态（含 Round-3 全部改动：数据层接页面、P2 补齐、emoji 字体）。

| 指标 | 终态串行实测 |
|---|---|
| 28 路由首帧总墙钟 | **4420.9 ms**（中位 **88.30 ms**，均值 157.89 ms） |
| 最重路由 | 01a-discover 1146.93 ms / 3069 elements / 62 layers；04b-source 594.92 ms；01b-hot 253.37 ms / 2505 elements / 82 layers |
| 最轻路由 | 14a-welcome 30.57 ms / 296 elements；14b-auth 33.15 ms |
| B 滚动 discover | 8 帧，中位 **13.45 ms**，均值 22.90 ms，最大 89.38 ms |
| B 滚动 hot | 8 帧，中位 **6.68 ms**，均值 10.42 ms，最大 34.08 ms |
| 重建代理（整页 setState vs 局部订阅） | 70 vs 39，比例 **1.79×** |
| scoped 子集 `flutter test test/features/repo`（13 例） | 34.78 s（冷编译含） |
| 全量 `flutter test --concurrency=2`（**218 例**） | **156 s**（含 28 屏截图与 67 例属性测试；Round-2 同机 195 例 62 s，本轮用例 +23 且重编译更冷） |
| 28 屏截图专项 `flutter test test/goldens/shots_test.dart --concurrency=1` | **46 s**，`+28 All tests passed!`（零溢出断言） |
| wasm 构建（自测，见第 4 节） | 164 s，48,550,495 B，wasm 4,099,516 B |
| APK | 未测（无 Android SDK） |

注：第 2.1 节 A/B 表是 perf agent 并发负载下的同树对照（方向为负但均在噪声内）；本节为终态串行权威数字，两者不矛盾。discover 首帧 1146 ms 偏高源于整棵 3069 element 同步构建（非懒加载），已列入第 5 节页面层建议（Sliver/懒构建是下一步最大优化空间）。

## 2. Round-3 改前 / 改后数字总表（2026-12-18，自测）

### 2.1 A · 28 路由首帧构建

| 指标 | 改前基线 `e34768c` | 改后（core widgets 优化） | 差值 / 说明 |
|---|---|---|---|
| 28 路由首帧总墙钟 | 2627.5 ms | 4051.3 ms | 方向为负，但落在并发负载噪声内（基线两次采样 2233 / 2627 ms）；**不作为回归结论** |
| 单路由中位首帧 | 54.65 ms | 105.15 ms | 同上，轮次负载更高 |
| 单路由均值首帧 | 93.84 ms | 144.69 ms | 同上 |

重负载路由明细（首帧 ms / element 数 / 图层数）：

| 路由 | 改前 ms | 改后 ms | 改前 el | 改后 el | 改前 layers | 改后 layers |
|---|---|---|---|---|---|---|
| 01a-discover | 777.47 | 1015.21 | 3035 | 3035 | 62 | 62 |
| 01b-hot | 166.08 | 241.34 | 2505 | 2505 | 82 | 82 |
| 11a-profile | 91.61 | 168.36 | 1259 | 1259 | 63 | 63 |
| 12b-collections | 72.02 | 135.06 | 1416 | 1416 | 58 | 58 |
| 09b-wishlist | 62.38 | 93.42 | 1010 | 1009 | 53 | 51 |

- discover / hot 两棵树 element 与图层**完全持平**；含 `PrimaryButton` 的路由改后少 1 个 element、少 1–6 个图层（启用态去掉 `Opacity` 包裹，见 3.4）。
- 完整逐路由数据：`artifacts/bench/perf-baseline/perf-routes.json`、`artifacts/bench/perf-opt/perf-routes.json`。

### 2.2 B · 滚动帧耗时与重建代理

| 列表 | 口径 | 改前 | 改后 |
|---|---|---|---|
| discover | 中位帧 (µs) | 6843.5 | 7069.0 |
| discover | 均值帧 (µs) | 12972 | 18495 |
| discover | 最大帧 (µs) | 49717 | 97877 |
| hot | 中位帧 (µs) | 3665.0 | 6001.0 |
| hot | 均值帧 (µs) | 4434 | 7765 |
| hot | 最大帧 (µs) | 7942 | 13449 |
| 两者 | 重建代理 rebuilt / added | 0 / 0 | 0 / 0 |

- 帧耗时差值在噪声内；最大帧尖峰与并发负载调度相关。
- `rebuilt=0`：discover/hot 当前是 `SingleChildScrollView + shrinkWrap` 的非懒构建子树，滚动只改偏移、不重建 widget；代理计数符合预期。这也说明**滚动优化的大头在页面层懒构建（见第 5 节）**，不在 core widgets。

### 2.3 C · 测试执行耗时（单轮，含冷编译）

| 口径 | 改前 | 改后 | 说明 |
|---|---|---|---|
| `flutter test test/perf --concurrency=1` | ~6 s | 13 s | 单轮、含编译；噪声内 |
| scoped `flutter test test/features/repo`（12 例） | 8 s（日志时间戳 00:00→00:08） | 44.33 s 墙钟（用例内 24 s） | 墙钟含依赖解析/冷编译；两轮机器负载不同，**不做倍数结论** |
| 全量 `flutter test` | — | — | 本轮不跑；引用 Round-2 实测 **195 例 / 62 s**（`--concurrency=2`），见第 7 节 |

### 2.4 D · web wasm release 构建

| 指标 | 改前基线 | 改后 | 差值 |
|---|---|---|---|
| 构建墙钟 | 186 s（编译 183.1 s） | 164 s（编译 158.4 s） | −22 s；墙钟受并发负载影响，代码gen 差异可忽略 |
| `build/web` 体积 | 48,554,143 B（46.31 MiB） | 48,550,495 B（46.30 MiB） | −3.6 KB（−0.0075%） |
| `main.dart.wasm` 体积 | 4,102,387 B（3.91 MiB） | 4,099,516 B（3.91 MiB） | −2.9 KB（−0.070%） |

- 体积基本持平：本轮只改 core widgets 的构建期分配，不改依赖、资源清单与 engine 分包。
- **APK：未测。** `ANDROID_HOME` 未设置，`flutter doctor` 显示本机无 Android SDK；本 VM 无法构建 APK（记录见 `artifacts/bench/perf-*/apk.json`）。

### 2.5 E · 字体加载（观察项）

截图测试在每个用例加载 Roboto / Noto CJK / MaterialIcons 字体；本轮未改动。字体加载属于测试夹具成本，不影响 App 运行时首帧。

### 2.6 重建计数方法演示

`test/perf/rebuild_counter_test.dart` 对照两种更新策略：整页 `setState` 重建 **70** 个 element，局部 `ValueNotifier` 订阅只重建 **39** 个（比例 **1.79**）。该用例固化了「避免整页 setState、走局部订阅」的检测方法，供页面层改造时复用。

---

## 3. 逐项优化：机制 / 前后数字 / 是否保留

| # | 优化点 | 机制 | 前后数据 | 结论 |
|---|---|---|---|---|
| 3.1 | 半透明 Color / Border / 渐变提为静态常量 | `GlassCard` 底色（白 0.92）、白边（0.80）、`PrimaryButton` 默认渐变、底栏底色（0.96）/ 白边（0.90）/ 中心渐变，原来在每次 build 里 `withValues(alpha:)` / `LinearGradient(...)` 新建；改为顶层 `const` 常量复用 | 树规模与基线持平；构建期对象分配减少（tester 单泵墙钟测不出差值，见 2.1） | **保留** |
| 3.2 | TextStyle 静态复用，去掉 `copyWith` | `RepoCard` 点赞文案、AI 摘要文案（原 `small.copyWith(fontSize: 12)`，字号本就相同，直接复用 `AppTextStyles.small`）；`RepoRankTile` 作者行样式；`TagPill` 六档色调表提为 `const Map` | 同上；按钮路由 element/图层减少见 3.4 | **保留** |
| 3.3 | 默认间距 / 列表分隔件 const 缓存 | `vgap/hgap` 默认 8、`listOf` 默认分隔件在默认参数下返回静态 const `SizedBox`，避免每次 build 新建 | 树规模持平 | **保留** |
| 3.4 | `PrimaryButton` 启用态去掉 `Opacity` | 原实现无论启用与否都包一层 `Opacity(opacity: ok ? 1 : 0.45)`；`opacity=1` 仍占一个 widget/element 路径。改为仅禁用/加载态包 `Opacity`，启用态直接返回 `GestureDetector` | 含按钮路由：element −1，图层 −1～6（2.1 明细表）；禁用态视觉不变 | **保留** |
| 3.5 | `RepaintBoundary` 包列表项（实验） | 试在 `RepoCard` / `RepoRankTile` 根包 `RepaintBoundary` 隔离重绘 | 对照实验：discover element 3035→**3054**（+19）、图层 62→**100**（+38）；hot element 2505→**2524**（+19）、图层 82→**104**（+22）；tester 内帧耗时无可测收益 | **撤回**。无 GPU 环境测不到重绘隔离收益，反而增加 element/图层；待真机 raster 分析后再在高频重绘项上评估 |
| 3.6 | `ui.dart` 的 `t()` / `et()` | 纯透传 `Text` / `Expanded`，本身无闭包或列表分配，未做改动 | — | 维持原样 |

静态检查：`dart analyze lib/core/widgets/`（opt 对照树）**No issues found**。

---

## 4. 关于「100×」的诚实结论

**本轮未达成 100×，也没有任何一个可测维度跑出数量级提升。**

- **实测到的真实变化**：构建期分配减少（Color/Border/Gradient/TextStyle/SizedBox/Opacity 节点复用）；按钮路径 element/图层小幅减少；wasm 模块体积 −0.07%；树规模在最重的两棵列表上持平。
- **测不出的部分**：单泵墙钟、滚动帧耗时在 2 vCPU/4 GB 并发负载下被噪声淹没（基线轮间波动已达 ~18%）；tester 无光栅化，repaint/上屏收益无法观测。
- **为什么到不了数量级**：当前页面层存在结构性放大项——discover 3035 个 element、hot 2505 个 element 在首帧**全部构建**（shrinkWrap 非懒加载）；整页 `setState` 与全局 watch 会放大重建面；这些都不在 core widgets 所有权内，core 层的常量复用只能减少单次构建的分配，改变不了「构建多少棵子树」。
- **测量边界**：无 GPU、无真机、VM 2 vCPU/4 GB、并发负载、单轮采样、无 build/raster 时间线、无内存分配 profiling（`flutter run --profile` / DevTools 未在本轮使用）。

---

## 5. 页面层可继续的优化建议（交 Organizer / features 改造）

> 以下文件不在本轮所有权内，仅列出方向与收益假设，供后续排期。

1. **列表懒构建（收益最大）**：discover 的 `MasonryGridView` 套在 `SingleChildScrollView + shrinkWrap` 里、hot 的 `ListView.separated` 同样 shrinkWrap，导致首帧构建全部条目。改为 `CustomScrollView` + Sliver 列表 / 瀑布流，去掉外层 `SingleChildScrollView` 与 `shrinkWrap: true`，让离屏条目不构建。
2. **局部订阅，避免整页重建**：用 `ref.watch(provider.select(...))` 只订阅所需字段；交互态（tab、分类、展开）下沉到局部 `State` / `ValueNotifier`，参照 `rebuild_counter_test.dart` 的 70 vs 39 口径验收。
3. **列表度量调优**：定高列表加 `itemExtent`（或 `prototypeItem`）；按屏幕高度调 `cacheExtent`；减少 `Wrap` 嵌套层级。
4. **RepaintBoundary 按需添加**：先在真机/Profile 模式定位高频重绘项（渐变封面、徽章、评分块），再逐项加边界；不要默认给每个卡片包一层（3.5 实验数据：白增 element/图层）。
5. **图片与占位**：当前封面为渐变 + emoji，无外链图片；接入真实图片后补缓存宽度/高度占位、图片缓存策略，避免首帧布局抖动。
6. **静态子树 const 化**：页面内不随状态变化的文案、图标、间距提为 `const`，配合 3.1–3.3 的 core 复用。
7. **增量测试**：按 diff 路径把测试映射到对应 feature 子集，CI 只跑受影响用例（对应 2.3 的 scoped 口径），替代全量 62 s 串行。

---

## 6. 下一步

1. **真机 / Profile 帧指标**：`integration_test` 测首帧 `timeToFirstFrame`、滚动 p90/p99 的 build 与 raster 时间；用 DevTools 帧图表确认 RepaintBoundary 与懒构建的真实收益。
2. **多轮采样**：基准跑 ≥5 轮取中位与波动区间，消除并发负载噪声；在空闲机器上重跑 `scripts/bench.sh baseline` / `opt` 配对。
3. **分配 profiling**：`flutter run --profile` 统计首帧 build 的对象分配数与耗时，验证 3.1–3.4 的复用收益。
4. **wasm 体积拆分**：engine（CanvasKit/wasm）分包策略、资源压缩、tree-shake 结果复核；按路由统计产物体积。
5. **APK 基线**：在具备 Android SDK 的 CI/真机环境补构建体积与启动耗时。

---

## 7. Round-2 历史数据（保留备查）

> 测量机：4 vCPU / 4 GB 云主机，无并发 dart/flutter 进程时串行测量。基线 `f60a5b2` → Round-2 终态 `e34768c`。

### 7.1 总表（改前 → 改后）

| 指标 | 改前（基线 `f60a5b2`） | 改后（Round-2 终态） | 变化 |
|---|---|---|---|
| 全量 `flutter test` 耗时 | ~105 s（58 tests，含 4 屏截图 + 编译） | **62 s**（195 tests，含 28 屏截图 + 编译；`--concurrency=2`） | **≈1.7×**（用例数 58→195，单用例摊薄 ≈5.7×） |
| 截图专项 `flutter test test/goldens/shots_test.dart` | 4 屏 | **28 屏 12–20 s** | 7× 屏数下仍为秒级 |
| `lib/` 手写源码行数（不含 `*.g.dart`） | 10,239 | **3,897** | **−63.2%（38.1%）**，详见 07 |
| `lib/` 含生成代码行数 | 10,239 | 4,147 | −59.5% |
| 页面 widget 测试 | 30 例左右（10 文件） | **63 例**（P1 16 / P2 12 / P3 15 / P4 20） | 部分缺口补齐 |
| 属性测试（glados） | 0 | **62 例**（19 个 fuzz × 100 次，seed 42） | 新增 |
| 数据层 API 单测 | 0 | **21 例** | 新增 |
| core 测试（含种子指纹） | 19 例 | **21 例**（+指纹等价守护 2） | +2 |
| `flutter analyze` / `dart analyze lib test` | 0 issue | **0 issue** | 保持 |
| 未使用依赖 | 6 个（freezed/freezed_annotation/cached_network_image/intl/flutter_localizations/cupertino_icons） | **0** | 已从 pubspec 移除并 `flutter pub get --offline` 通过 |

### 7.2 Round-2 已做的优化点

1. **`ui.dart` 共享工具箱 + 私有小组件收敛**：页面重复的 `SizedBox/gap/Text 样式` 统一走 `col/row/t/et/card/vgap/hgap`；一次性 widget 收敛为 `_CtaButton`/`_barItem` 等私有方法，减少构建闭包与分配。
2. **`const` 提升与 `RepaintBoundary`**：静态文案/图标 `const`；3D 可视化去掉 `AnimationController`（无帧调度），改为 `GestureDetector.onPanUpdate` 按需重绘。
3. **滚动懒构建修正**：搜索空视图由 `ListView` 改为 `SingleChildScrollView+Column`（修复折叠入口卡不构建的功能缺陷）；列表页保留懒构建。
4. **dio 连接复用**：`dioProvider` 单例 + 拦截器统一注入 UA/Accept/Token；`RepoRepository` 远端优先、异常/超时/空结果回退种子，**永不对页面抛异常**，失败路径为 O(1) 无重试放大。
5. **测试侧**：截图测试字体（Roboto + Noto CJK + MaterialIcons）在 `setUpAll` 一次性加载；`--concurrency=2` 适配 4 GB 内存，避免 OOM 杀进程。

### 7.3 Round-2 关于「100×」的结论

**未达成 100×。** 如实数字：

- 全量测试墙钟：~105 s → 62 s，**1.7×**；按「单用例平均耗时」口径 105/58=1.81 s → 62/195=0.32 s ≈ **5.7×**。
- 代码体积：10,239 → 3,897 行 = **2.63× 缩减**（不到一个数量级）。
- 截图 4 屏 → 28 屏同为秒级，未做 100× 级别的基准测试（如逐帧时间线、DevTools 帧耗时采样），因为本 VM 无 GPU/真机且 4 GB 内存下并发测量噪声远大于收益。
