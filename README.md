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
| [docs/12-ci-release.md](docs/12-ci-release.md) | CI / Deploy / Release 链路、远端失败盘点与本机验证记录 |
| [design/](design/README.md) | 设计原图、28 屏逐页说明、组件、token、实现优先级 |
| [AGENTS.md](AGENTS.md) | 协作与工程铁律（Actions / 测试 / 截图验收 / 禁止重复造轮子） |

## 技术栈

- **Flutter 3.50.3 / Dart 3.14.3**（`environment: sdk: ^3.14.3`），Material 3 主题。
- **路由**：`go_router`（path URL 策略，无 `#`；5 个 Tab 走 `StatefulShellRoute` 保持滚动状态）。
- **状态管理**：`flutter_riverpod` 3；全局用户态 `AppController(AppState)`，派生数据集中在 catalog providers。
- **网络 / 序列化**：`dio` + `retrofit` + `json_annotation` / `json_serializable`；代码生成由 `build_runner`（`retrofit_generator`）产出。
- **本地存储**：`shared_preferences`（见下方选型说明）。
- **UI 与工具**：`material_ui`（pub.dev 上 flutter.dev 官方 verified publisher 包）、`flutter_staggered_grid_view`、`flutter_highlight`、`fl_chart`、`flutter_markdown_plus`、`url_launcher`、`share_plus`。
- **测试**：`flutter_test` + `glados`（属性测试）；性能基准见 `scripts/bench.sh`。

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
flutter build apk --release       # Android Release APK（无 keystore 时 debug 签名）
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
scripts/              # 辅助脚本（基准、截图比对、workflow 校验）
```

## 四条核心结论

1. **形态**：双列瀑布流 + 中文卡片 + 详情页（效果图 → 中文简介 → 标签 → Star → 源码 / 私人笔记 / 评论）。
2. **技术**：Flutter 一套代码出 Web（WASM）与 Android；Android 在 Actions 里构建 Release APK，不使用付费构建服务。
3. **数据**：GitHub 官方 API **没有** Trending 端点 → 自建每日 Star 快照算 1/3/7 天涨星榜。
4. **风险**：stargazers / subscribers 用户明细列表已受限 → 任何「抓星标用户明细」的玩法不可行；聚合 Star 数与历史序列接口仍公开（口径见 [docs/04](docs/04-data-and-compliance.md) §3）。

## 品牌与已知限制

- 品牌：中文「小github叔」，英文 **GitUncle**。海报中的 logo 与吉祥物为设计稿示意，**正式实现前需确认原创可用**。
- GitHub 推送凭据当前缺失：OAuth 换 token、加星同步、私有仓库读取均未接真实服务端，演示态不发起真实写操作。
- 二进制设计图未入远端（会话上传位图，临时链接可能过期）；无 Figma 源文件，精确色值 / 字号为目测近似。
- Flutter Web 为 SPA 渲染，首屏 SEO 偏弱；缓解方式为静态壳 + 热门仓库由 BFF 生成静态页（见 `docs/02-architecture.md`）。
- 种子数据为离线演示数据，真实数据由 BFF 聚合 GitHub + AI 文案后下发。

## 参与方式

Issues / PR 欢迎。动手前请先读 [AGENTS.md](AGENTS.md)：Actions 做 CI/CD、必须有测试、每页完成必须截图与设计图比对、优先复用成熟开源方案。

## 迭代记录

各轮收尾的测试数量、代码行数、性能耗时等易变数字**不写死在本文件**，以权威台账为准：

- 性能基准与测量边界（无 GPU / 无真机 / 2 vCPU 4GB）：`docs/06-optimization.md`。
- lib 行数变化与逐文件等价性复核：`docs/07-code-reduction.md`。
- 已修 Bug 与属性 / 回归测试映射：`docs/08-bug-regression-properties.md`；不变量清单：`docs/09-invariants.md`；TDD 台账：`docs/10-tdd-evidence.md`。
- CI / Deploy / Release 链路与远端失败盘点：`docs/12-ci-release.md`。
