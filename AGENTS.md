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
- **网络 / 序列化**：`dio` + `retrofit` + `json_annotation` / `json_serializable`；代码生成产物由 `build_runner`（`retrofit_generator`）产出。
- **本地存储**：`shared_preferences`（薄封装 `lib/core/data/local_store.dart`）；不引入 isar（Web 不可用，且 V1 数据量小）。
- **样式**：颜色 / 间距 / 圆角 / 字号只取 `lib/app/theme/tokens.dart` 的语义 token，禁止页面内硬编码裸色值 / 裸字号。
- **UI 与工具**：`material_ui`（flutter.dev 官方 verified publisher 包）、`flutter_staggered_grid_view`、`flutter_highlight`、`fl_chart`、`flutter_markdown_plus`、`url_launcher`、`share_plus`；属性测试用 `glados`。
- **平台构建**：Web `flutter build web --wasm`（失败回退 canvaskit）；Android `flutter build apk --release`（无 release keystore 时回退 debug 签名，产物标注不可上架）；不使用付费构建服务。

## 2. CI/CD 必须用 GitHub Actions

- 公开仓库标准 runner 免费且不限分钟数，所有构建 / 测试 / 发布都在 Actions 完成。
- 流水线（`.github/workflows/`）：
  - `ci.yml`：`flutter analyze`（零问题门禁）+ `flutter test --coverage --concurrency=2 --reporter expanded`（单元 + widget + golden，完整日志归档为 artifact，失败用例写入 Step summary）+ Web WASM 构建（失败回退 canvaskit）+ APK 冒烟构建。
  - `deploy-web.yml`：构建 Web 产物并部署到 GitHub Pages（含 SPA 404 回退 `index.html` 与产物校验；Pages Source 须在仓库 Settings 手动选 GitHub Actions）。
  - `release-android.yml`：tag `v*` 触发，JDK 17 + Flutter 构建 Release APK；有 secrets 用 release keystore，无 secrets 产出 debug 签名 APK 并在 `dist/SIGNING.txt` 与 Release notes 标注不可上架。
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
- `stargazers` / `subscribers` 用户明细列表已被限制为管理员 / 协作者可见，**禁止**任何抓取用户明细的方案；聚合 Star 数与历史序列接口仍公开（口径见 `docs/04-data-and-compliance.md` §3）。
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

## 迭代记录

测试数量、代码行数、性能耗时等易变数字**不在本文件写死**，以权威台账为准：

- 数据层 / 页面接入说明：`docs/05-data-layer.md`。
- 性能基准与测量边界：`docs/06-optimization.md`；lib 行数与等价性复核：`docs/07-code-reduction.md`。
- 已修 Bug 与属性 / 回归测试映射：`docs/08-bug-regression-properties.md`；不变量清单：`docs/09-invariants.md`；TDD 台账：`docs/10-tdd-evidence.md`。
- CI / Deploy / Release 链路与远端失败盘点：`docs/12-ci-release.md`。
- 截图评审与设计偏差：`design/REVIEW.md`；对照产物：`artifacts/compare/`。
