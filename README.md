# 小github叔 · GitUncle

> 把 GitHub 做成「小红书」形态：**先看效果，再逛源码**。
> 一套 Flutter 代码，构建 Web（WASM）+ Android，GitHub Actions 零成本 CI/CD。

## 当前状态

V1 前端已落地 Flutter 实现：发现流 / 热榜 / 项目详情 / 源码讨论 / 搜索 / 发布 / 授权 / 我的 / 收藏 / 笔记 / 宝库 / 消息等 28 屏（清单见 [design/README.md](design/README.md)）。
数据层目前是**离线种子数据**（`apps/app/lib/core/data/seed_data.dart`），接口形状已固定；真实环境由 BFF 聚合 GitHub 数据 + AI 文案后下发，客户端不直连 GitHub API。

| 文档 | 内容 |
|---|---|
| [docs/01-product.md](docs/01-product.md) | 产品定位、用户分层、痛点、V1/V2/V3 范围、北极星指标 |
| [docs/02-architecture.md](docs/02-architecture.md) | Flutter 技术选型、目录结构、数据链路、OAuth、CI/CD、成本 |
| [docs/03-design-system.md](docs/03-design-system.md) | 页面与组件清单（早期版本，细节以 `design/` 为准） |
| [docs/04-data-and-compliance.md](docs/04-data-and-compliance.md) | GitHub API 现实约束、合规风险 |
| [docs/05-ideas-backlog.md](docs/05-ideas-backlog.md) | 产品创意清单 + 可行性标注 |
| [docs/05-data-layer.md](docs/05-data-layer.md) | GitHub API 客户端 + BFF 适配 + 种子兜底数据层 |
| [docs/06-optimization.md](docs/06-optimization.md) | 性能与验证基准（真实测量数字） |
| [docs/07-code-reduction.md](docs/07-code-reduction.md) | lib 行数减半与等价性复核 |
| [docs/08-bug-regression-properties.md](docs/08-bug-regression-properties.md) | 已修 Bug → 属性 / 回归测试映射 |
| [docs/09-invariants.md](docs/09-invariants.md) | 隐含不变量清单、判定分级与可判定边界 |
| [docs/10-tdd-evidence.md](docs/10-tdd-evidence.md) | TDD 证据台账：测试用例 ↔ 实现文件对应 |
| [design/](design/README.md) | 设计原图、28 屏逐页说明、组件、token、实现优先级 |
| [AGENTS.md](AGENTS.md) | 协作与工程铁律（Actions / 测试 / 截图验收 / 禁止重复造轮子） |

## 技术栈

- **Flutter 3.50.3 / Dart 3.14.3**（`environment: sdk: ^3.14.3`），Material 3 主题。
- **路由**：`go_router`（path URL 策略，无 `#`；5 个 Tab 走 `StatefulShellRoute` 保持滚动状态）。
- **状态管理**：`flutter_riverpod` 3；全局用户态 `AppController(AppState)`，派生数据集中在 catalog providers。
- **网络 / 序列化**：`dio` + `retrofit` + `json_serializable` + `freezed`（预留 BFF 接口层）。
- **本地存储**：`shared_preferences`（见下方选型说明）。
- **UI 与工具**：`cached_network_image`、`flutter_staggered_grid_view`、`flutter_highlight`、`fl_chart`、`flutter_markdown_plus`、`url_launcher`、`share_plus`、`intl`。

### 为什么本地存储用 shared_preferences 而不是 isar

- V1 只存小体量用户态（收藏 / Star / 笔记 / 许愿支持 / 授权状态等键值与小列表），数据量小，无需嵌入式数据库。
- `shared_preferences` 跨 Web / Android 零原生依赖；**isar 在 Web 平台不可用**，会迫使 Web 端另造一套存储。
- 后续若出现大列表 / 关系型本地数据，再评估替换为可跨端的持久化方案。

## 快速开始

```bash
cd apps/app
flutter pub get

flutter run                      # 本地调试（Web / Android）
flutter analyze                   # 静态检查（零问题门禁）
flutter test                      # 单元 + widget + golden 测试

flutter build web --wasm          # Web 产物（WASM 渲染）；失败回退 canvaskit
flutter build apk --release       # Android Release APK
```

Web 构建回退：CI 中先尝试 `flutter build web --release --wasm`，失败自动回退 `flutter build web --release`（canvaskit）。

## 目录

```
apps/app/
├── lib/
│   ├── app/          # 应用入口、路由表、主题 token（app.dart / router.dart / theme/tokens.dart）
│   ├── core/        # 模型、种子数据、本地存储、状态与派生 provider、工具函数、基础组件
│   └── features/     # 页面级模块（discover / repo / publish / notes / profile / …）
├── test/             # flutter test：单元 + widget + golden
├── android/ · web/   # 平台工程
└── pubspec.yaml
design/               # 设计原图 + 28 屏逐页说明 + 组件 + token + 优先级
docs/                 # 产品 / 架构 / 合规 / 创意文档
.github/workflows/    # CI / Deploy Web / Release APK / 定时同步
scripts/              # 辅助脚本
```

## 四条核心结论

1. **形态**：双列瀑布流 + 中文卡片 + 详情页（效果图 → 中文简介 → 标签 → Star → 源码 / 私人笔记 / 评论）。
2. **技术**：Flutter 一套代码出 Web（WASM）与 Android；Android 在 Actions 里构建 Release APK，不使用付费构建服务。
3. **数据**：GitHub 官方 API **没有** Trending 端点 → 自建每日 Star 快照算 1/3/7 天涨星榜。
4. **风险**：2026-06 起 stargazers / subscribers 列表受限 → 任何「抓星标用户明细」的玩法不可行。

## 历史方案说明

第 1–2 轮曾采用 **React Native / Expo** 方案（Expo Router + react-native-web + NativeWind），该方案**已弃用并全部删除**；仓库当前仅保留本 Flutter 实现。旧 RN 口径的文档与代码不再作为参考，页面 / 组件 / token 以本仓库 Flutter 代码与 `design/` 新文档为准。

## 品牌与已知限制

- 品牌：中文「小github叔」，英文 **GitUncle**。海报中的 logo 与吉祥物为设计稿示意，**正式实现前需确认原创可用**。
- GitHub 推送凭据当前缺失：OAuth 换 token、加星同步、私有仓库读取均未接真实服务端，演示态不发起真实写操作。
- 二进制设计图未入远端（会话上传位图，临时链接可能过期）；无 Figma 源文件，精确色值 / 字号为目测近似。
- Flutter Web 为 SPA 渲染，首屏 SEO 偏弱；缓解方式为静态壳 + 热门仓库由 BFF 生成静态页（见 `docs/02-architecture.md`）。
- 种子数据为离线演示数据，真实数据由 BFF 聚合 GitHub + AI 文案后下发。

## 参与方式

Issues / PR 欢迎。动手前请先读 [AGENTS.md](AGENTS.md)：Actions 做 CI/CD、必须有测试、每页完成必须截图与设计图比对、优先复用成熟开源方案。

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
