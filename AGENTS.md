# AGENTS.md — 协作与工程铁律

本文件是本仓库所有人类与 AI 协作者的**长期约束**，优先级高于任何单次任务说明。

## 0. 项目事实

- 品牌：中文「小github叔」，英文 **GitUncle**；把 GitHub 做成小红书形态——先看效果，再逛源码。
- 形态：一套 Flutter 代码构建 Web（WASM）+ Android。
- 方案文档：`docs/01–05`；设计资产：`design/`（原图 + 28 屏逐页说明 + 组件 + token + 实现优先级）。
- 应用工程：`apps/app/`（包名 `gituncle`）。

## 1. 默认技术栈（可逆，变更需在 PR 中说明理由）

- **Flutter 3.50.3 / Dart 3.14.3**，Material 3；入口 `apps/app/lib/main.dart` → `app/app.dart`。
- **路由**：`go_router`，路由表唯一事实来源 `lib/app/router.dart`；页面跳转用 `context.push(...)` / `context.go(...)`，不手写导航字符串以外的路由逻辑。
- **状态**：`flutter_riverpod` 3；全局用户态 `AppController(AppState)`（`lib/core/providers/app_state.dart`），派生数据放 `lib/core/providers/catalog.dart`；页面只读 provider，写操作调 controller 方法。
- **网络 / 序列化**：`dio` + `retrofit` + `json_serializable` + `freezed`；代码生成产物由 `build_runner` 产出。
- **本地存储**：`shared_preferences`（薄封装 `lib/core/data/local_store.dart`）；不引入 isar（Web 不可用，且 V1 数据量小）。
- **样式**：颜色 / 间距 / 圆角 / 字号只取 `lib/app/theme/tokens.dart` 的语义 token，禁止页面内硬编码裸色值 / 裸字号。
- **平台构建**：Web `flutter build web --wasm`（失败回退 canvaskit）；Android `flutter build apk --release`；不使用付费构建服务。
- 历史：第 1–2 轮 React Native / Expo 方案已弃用并删除，仓库仅保留 Flutter 实现；RN 口径的旧描述不得再引用。

## 2. CI/CD 必须用 GitHub Actions

- 公开仓库标准 runner 免费且不限分钟数，所有构建 / 测试 / 发布都在 Actions 完成。
- 流水线（`.github/workflows/`）：
  - `ci.yml`：`flutter analyze`（零问题门禁）+ `flutter test --coverage`（单元 + widget + golden）+ Web WASM 构建（失败回退 canvaskit）+ APK 冒烟构建。
  - `deploy-web.yml`：构建 Web 产物并部署到 GitHub Pages（含 SPA 404 回退 `index.html`）。
  - `release-android.yml`：tag `v*` 触发，JDK 17 + Flutter 构建 Release APK 并发布到 GitHub Release。
  - `sync-repos.yml`：定时同步脚本（仓库元数据 / 每日 Star 快照）。
- 密钥只放 GitHub Secrets，绝不入库；构建产物缺失必须失败（`if-no-files-found: error`），不允许静默通过。

## 3. 测试是硬要求

- 框架：`flutter test`，覆盖单元测试、widget 测试、golden 测试。
- 关键逻辑必须有测试：榜单排序与区间涨星（`ranking.dart`）、计数 / 日期 / 标签格式化（`format.dart`）、状态机写操作（点赞 / Star / 收藏 / 关注 / 评论 / 笔记 / 许愿 / 组队 / 投票 / 授权）。
- PR 门禁：analyze + test + 构建冒烟全部通过才可合并。
- 测试文件只写自己名下 feature 目录下；页面测试用 `ProviderScope` 包裹，需要路由的页面可包 `MaterialApp.router` 或只测不跳转路径。

## 4. 视觉验收必须截图比对

- 设计图是唯一视觉事实来源：`design/originals/gituncle-2026/`（14 张海报 28 屏）。
- 每个页面完成后，移动端视口 **390×844** 截图，**逐屏与设计图并排比对**；Web 端按响应式收拢到同口径栅格。
- 比对结果写入 PR 描述：一致 / 差异项 / 差异原因；有意差异（新增徽章、文案微调）必须写明。
- 未截图比对的页面不算完成。

## 5. 禁止重复造轮子

- 动手前先检索是否已有成熟方案（路由、状态、请求、列表、图表、高亮、Markdown、分享、图标、测试、截图对比等），优先选用 pub.dev 上维护活跃、类型完善的包。
- 不自行实现通用基础设施；基础控件只复用 `lib/core/widgets/` 下已有组件，确需新组件先在 `design/components.md` 登记。
- 参考顶级开源项目的目录结构、配置、测试策略与 CI 写法，在本项目语境下做适配。
- 目标不是「能跑」，而是**可维护、性能好、体验优于同类**，写出远超常规水准的代码。

## 6. 外部平台硬约束（不得违反）

- GitHub **没有**官方 Trending API；热榜必须自建每日 Star 快照（见 `docs/04-data-and-compliance.md`）。
- 2026-06 起 `stargazers` / `subscribers` 列表访问受限，**禁止**任何抓取用户明细的方案。
- 匿名 API 限额 60 次/小时/IP；客户端不得直连 GitHub API。
- OAuth 换 token 必须在服务端；scope 最小化；用户可随时解绑与删除数据；Secret 不出服务端。

## 7. 协作方式

- **单写者**：只有编排者向 `main` 推送；并行工作在独立分支 / PR。
- 子任务按**文件所有权**切分，避免同文件并发修改；不改动他人名下的 core / router / 配置文件。
- 每个 PR 必须写清：改了什么、为什么、怎么验证（含截图与测试结果）。
- 破坏性操作（删库、改公开设置、force push）必须先确认。

## 8. 完成定义（DoD）

一个功能只有同时满足以下条件才算完成：

1. `flutter analyze` 无新增问题，`flutter test` 通过；
2. Actions 流水线全绿；
3. 有截图与设计图比对结论；
4. 文档同步更新（`docs/` 或 `design/`）。

## Round-2 收尾（2026-12-18）

- **数据层真正接通**：`apps/app/lib/core/api/`（dio + retrofit `GithubApi`，`@JsonSerializable` DTO，`bff_mapper` 幂等兜底映射，`FakeRepoRemoteSource` 可注入假远端，`RepoRepository` 远端优先/超时/空/异常→种子兜底永不抛），`catalog.dart` 暴露 `dioProvider/githubApiProvider/repoRemoteSourceProvider/repoRepositoryProvider/trendingFeedProvider`；详见 `docs/05-data-layer.md`。页面仍消费种子+本地态，切换到 `trendingFeedProvider` 为下一步。
- **28 屏截图 + 评审**：`apps/app/test/goldens/shots_test.dart` 生成 28 张 390×844@2x 截图 → `apps/app/test/goldens/shots/`；`scripts/compare-shots.sh` 产出 `artifacts/compare/*-vs-design.png` 与 `INDEX.md`；评审 `design/REVIEW.md`。
- **设计差距补齐**：避坑宝典/一键体验 Demo、评论排序、AI 一句话总结、3D 拖拽旋转、同类对比条、发现页横幅、热榜奖牌、社区求助广场、合集二级 chips、大事订阅开关、4 风格工坊、许愿池二级 Tab、消息分类+未读统计、吃瓜博物馆、成分进度条+伪二维码、悬赏 Issue 卡、封面选色/添加图片、Markdown 工具条、示例归类等（均有 widget 测试）。
- **代码减半**：`lib/` 手写行 10,239 → **3,897（38.1%，−63.2%）**，详见 `docs/07-code-reduction.md`。
- **属性测试与不变量**：glados 62 例 `test/property/**`；`docs/08-bug-regression-properties.md`、`docs/09-invariants.md`；修复 C1（release-android.yml 步骤名加引号）、C2（selfhost repoCount 6→4）。
- **性能**：全量 `flutter test` 58→195 例、耗时 ~105s→62s（`--concurrency=2`），100× 未达成，真实数字见 `docs/06-optimization.md`。
- **验收**：`dart analyze lib test` 0 issue；`flutter test --concurrency=2` → **195 passed**；`flutter test test/goldens/shots_test.dart` → 28 passed（零溢出断言）；移除 6 个未使用依赖（freezed/freezed_annotation/cached_network_image/intl/flutter_localizations/cupertino_icons）。
- **已知未做**：截图环境彩色 emoji 仍渲染为 tofu（flutter_tester 不支持 NotoColorEmoji/CBDT，真机正常）；真实 GitHub OAuth/BFF 上线与页面消费远端 feed 未做；REVIEW 中 P2 级结构偏差（如盲盒「今日抽中」卡、笔记分类频道）部分未做。

## Round-3 收尾（2026-12-18）

- **性能推向极致**：`scripts/bench.sh` + `apps/app/test/perf/` 可复现基准（28 路由首帧/元素/图层、discover/hot 滚动帧、重建计数、wasm 构建、scoped 子集）；终态串行实测：28 路由首帧总 4420.9 ms（中位 88.30 ms）、discover/hot 滚动中位帧 13.45/6.68 ms、全量 `flutter test` **218 例 156 s**、28 屏截图 46 s、wasm 164 s / 48.55 MB。core widgets 保留优化：const 缓存、TextStyle 静态复用、`PrimaryButton` 启用态去 `Opacity`（每按钮 −1 element、−1~6 layers）；`RepaintBoundary` 实验因在图元层无收益且 +19 el/+38 layers 已撤回。**100× 未达成**，真实数字、测量边界（无 GPU/无真机/2 vCPU 4GB）与页面层下一步清单见 `docs/06-optimization.md`。
- **emoji tofu 已修复**：打包 `apps/app/assets/fonts/NotoEmoji-Regular.ttf`（单色轮廓字体，1.98 MB）并注册 `NotoEmoji` family，`tokens.dart` 的 `kFontFallback` 追加 `NotoEmoji`，`shots_test.dart` 用 `FontLoader('NotoEmoji')` 加载（支持磁盘/rootBundle 回退）；28 屏重截目检 emoji 均为轮廓图形，`design/REVIEW.md` 与 `artifacts/compare/` 已更新。仍存：代码/JSON/编辑器正文的等宽字体方块与部分胶囊文案乱码（非 emoji）。
- **P2 设计偏差补齐**：盲盒「今日抽中」英雄卡+摸鱼指数（08a）、笔记频道胶囊+私密/字数脚注（10a）、Star 宝库 2×2 智能文件夹+Changelog 快报+k 格式化（06a）、主页四格统计+收藏夹行（11a）、详情 CTA 配色+封面圆点（04a）；未做：成分名片三段标签重做、博主真实头像、编辑器等宽字体（原因见 `design/REVIEW.md`/汇报）。
- **数据层接页面**：`discover_screen` 首屏立即显示种子，`trendingFeedProvider` 到达后升级远端列表并显示来源 chip（`GitHub 实时`/`本地种子兜底`）+ 错误原因 + 重试（`ref.invalidate`）；`hot_screen` 改用 `hotReposProvider`（远端成功用远端 repos 经 `buildRanking`，否则种子）；dio 短超时 4s；`FakeRepoRemoteSource` 增调用计数与零延迟微任务；新增 6 个测试（discover 3 / hot 2 / api 1）+ 既有 discover/hot 6 例改注入确定性 fake；范围外接入（fetch/搜索/BFF 域名）未做。
- **属性/不变量/文档**：`test/property/**` **67 例**（62 既有 + 5 确定性结构不变量 `structural_invariants_test.dart`）；`docs/09-invariants.md` 共 **17 条**不变量（新增 I12–I17，A 级可形式化确定性 8 条 / B 抽样 7 条 / C 测试支撑 2 条并标注缺口）；`docs/08` 补 C4 指纹拦错、C5 四屏溢出、C6 emoji；新建 `docs/10-tdd-evidence.md`（TDD 台账，诚实声明无法从 git 逐 commit 还红阶段）；`docs/07` 逐文件等价性复核（`wc -l` 保留 38.1%，Round-3 后 lib 4,169 行 = 40.7%）。
- **验收**：`dart analyze lib test` → `No issues found!`；`flutter test --concurrency=2` → **+218 All tests passed!**（156 s）；`flutter test test/goldens/shots_test.dart --concurrency=1` → `+28 All tests passed!`（46 s）；`bash scripts/compare-shots.sh` → 28 张对照 + INDEX。
