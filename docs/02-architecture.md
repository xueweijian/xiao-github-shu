# 02 · 技术架构（Flutter 口径）

## 1. 技术选型结论

**一套代码：Flutter 3.50.3 / Dart 3.14.3，构建 Web（WASM）+ Android。**

| 方案 | Web 体验 | Android 体验 | Actions 免费构建 | 结论 |
|---|---|---|---|---|
| **Flutter（本项目）** | 良（WASM / canvaskit 渲染，首屏包体需控制） | 顶级（自绘引擎，跨端一致） | 可（Flutter + Gradle） | **采用：跨端一致性优先** |
| React Native + react-native-web | 一般（Web 渲染与原生有差异） | 顶级 | 可 | **已弃用**：第 1–2 轮方案，代码与文档已全部删除 |
| React/Vue + Capacitor | 顶级 | 一般（WebView，长列表易掉帧） | 极简 | 不选：App 端是 WebView |
| uni-app | 良 | 良 | 差（云打包绑 HBuilderX） | 不选 |

### 为什么是 Flutter

- 一套 Dart 代码同时出 Web 与 Android，UI 自绘，跨端视觉一致性高，便于按 28 屏设计稿逐屏验收。
- 路由（`go_router`）、状态（Riverpod）、网络（dio / retrofit）、序列化（json_serializable / freezed）生态成熟，纯函数逻辑可单测。
- Web 支持 WASM 渲染，构建产物可直接托管 GitHub Pages；Android 在 Actions 内构建 Release APK，不需要付费构建服务。

### 代价与对策

- Flutter Web 首屏包体偏大 → 路由级懒加载、图片懒加载、避免一次性引入大库；图表 / 高亮等按需引入。
- SPA 首屏 SEO 偏弱 → 当前为 SPA；后续由 BFF 为热门仓库生成静态壳 / 静态页（见第 7 节）。
- 动态路由（`/repo/:id`）在静态托管下无法预渲染 → GitHub Pages 用 404 回退 `index.html`，`go_router` path URL（无 `#`）深链可直接打开。

## 2. 目录结构

应用工程：`apps/app/`（包名 `gituncle`）。

```
apps/app/
├── lib/
│   ├── app/                  # 应用骨架
│   │   ├── app.dart          # GitUncleApp（MaterialApp.router + 主题 + 字号缩放）
│   │   ├── router.dart       # 全局路由表（go_router，唯一事实来源）
│   │   └── theme/tokens.dart # 设计 token（颜色 / 间距 / 圆角 / 阴影 / 文字样式 / 主题）
│   ├── core/                 # 与页面无关的核心层
│   │   ├── data/             # seed_data.dart（离线种子）、local_store.dart（shared_preferences 薄封装）
│   │   ├── models/           # 不可变领域模型（Repo / Comment / PrivateNote / …）
│   │   ├── providers/        # app_state.dart（AppController/AppState）、catalog.dart（派生数据 providers）
│   │   ├── utils/            # format.dart（计数 / 日期 / 标签）、ranking.dart（榜单 / 过滤 / 搜索纯函数）
│   │   └── widgets/          # app_shell.dart / repo_widgets.dart / app_bottom_nav.dart 基础组件
│   └── features/             # 页面级模块（按领域分包）
│       ├── discover/         # 发现 / 热榜
│       ├── repo/             # 详情 / 源码 / 伴读 / 体检 / 下载 / 可视化
│       ├── publish/          # 发布笔记 / 选仓库 / AI 工坊
│       ├── notes/            # 私密笔记列表 / 编辑器
│       ├── profile/          # 我的 / 博主
│       ├── search/ · collections/ · messages/ · community/
│       ├── star_garden/ · hardware/ · arena/ · blindbox/ · welcome/
├── test/                     # flutter test：单元 + widget + golden
├── android/ · web/           # 平台工程
└── pubspec.yaml
```

仓库根其余目录：`design/`（设计资产与 28 屏说明）、`docs/`（产品 / 架构 / 合规 / 创意）、`scripts/`（辅助脚本）、`.github/workflows/`（CI/CD）。

## 3. 分层与状态管理

- **模型层**：`lib/core/models/models.dart` 全部为不可变值对象，不依赖代码生成，方便单测与跨 feature 复用。
- **状态层**：`app_state.dart` 导出 `appStateProvider`（`NotifierProvider<AppController, AppState>`）。`AppState` 持有用户态（点赞 / Star / 收藏 / 关注 / 笔记 / 评论 / 愿望 / 组队 / 已读消息 / 归类标签 / 投票 / 授权状态 / 账号信息）；所有写操作集中在 `AppController` 方法里，页面只读 `AppState`。
- **派生数据层**：`catalog.dart` 用 Riverpod `Provider` / `Provider.family` 组装信息流、榜单、搜索结果、评论、笔记、博主、消息、愿望、组队、对战、合集、硬件场景、下载资产、代码文件、可视化、名片、设备档案、盲盒等；页面只认这些 provider，不直接 import 种子数据。
- **持久化**：`local_store.dart` 封装 `shared_preferences`，仅存小体量用户态；未初始化（测试 / 隐私模式）时静默跳过，业务代码不感知存储细节。
- **工具层**：`format.dart` 展示格式化纯函数；`ranking.dart` 榜单计算 / 过滤 / 搜索 / 平替匹配纯函数，不碰网络，便于单测。

## 4. 数据链路（目标形态）

```
GitHub REST / GraphQL API
        │  (服务端带 Token 调用，认证 5000 次/小时)
        ▼
定时同步任务（Actions cron / 后续 BFF 任务）──► 每日 Star 快照 ──► 1/3/7 天涨星榜
        │
        ├─► README / 元数据 ──► LLM 生成中文标题 + 简介 + 标签
        ├─► 封面图提取 ──► 对象存储 ──► CDN
        ▼
   服务端存储：仓库表、快照表、卡片表、用户表、笔记 / 评论
        ▼
   BFF：聚合 + 边缘缓存 JSON + OAuth 中转
        ▼
   Flutter 客户端（Web / Android）—— 只认接口形状，不直连 GitHub API
```

**关键设计：**

- **客户端绝不直连 GitHub API**（匿名 60 次/小时/IP，国内网络不稳，OAuth 换 token 必须服务端持 Secret）。
- **热榜自建**：官方无 Trending API，自己存每日 Star 快照算增量（`StarSnapshot`）。
- **写操作走用户 Token**：加星、读私有 Star 列表用用户自己的 OAuth Token 经 BFF 转发。
- **图片走代理缓存**：README 效果图经对象存储 + CDN 分发，缓解国内裂图；无图项目用 `CoverArt` 渐变海报兜底。
- **接口层可替换**：当前为内存 / 种子适配器，接 BFF 时只替换数据获取实现，页面与 provider 不动。

## 5. GitHub API 使用策略

| 场景 | 接口 | 认证 | 备注 |
|---|---|---|---|
| 仓库元数据 | `GET /repos/{owner}/{repo}` 或 GraphQL 批量 | App Token | 批量优先 GraphQL，省配额 |
| 每日 Star 快照 | 同上（`stargazers_count`） | App Token | 只存聚合数，不存用户明细 |
| 仓库检索 | `GET /search/repositories` | App Token | 同步任务使用 |
| README | `GET /repos/{o}/{r}/readme`（raw） | App Token | 送 LLM 生成中文文案 |
| Release 资产 | `GET /repos/{o}/{r}/releases` | App Token | 安装包匹配 |
| 用户 Star 列表 | `GET /user/starred` | 用户 Token | Star 宝库整理 |
| 加星 | `PUT /user/starred/{o}/{r}` | 用户 Token | 最小 scope |
| ❌ 星标用户列表 | `/repos/{o}/{r}/stargazers` | — | 2026-06 起受限，不使用 |

限流基线：匿名 60 次/小时/IP；认证 5000 次/小时；Actions 内 `GITHUB_TOKEN` 1000 次/小时/仓库；另有二级限流。所有响应带 `x-ratelimit-*` 头，任务里做退避重试。

## 6. OAuth 流程

1. 客户端跳转 GitHub 授权页（`client_id` + `redirect_uri` + 最小 `scope` + `state`，移动端启用 PKCE）。
2. 回调到 BFF → BFF 用 `client_secret` 换 `access_token`（Secret 只存服务端）。
3. BFF 签发自己的会话（HttpOnly Cookie / JWT），用户 Token 加密存储。
4. Android 通过 Deep Link 跳回 App；Web 走回调路由。
5. 客户端页面只调连接 / 解绑方法，不接触任何 Secret。

当前演示态：`/auth/github` 为授权同意页原型，确认后 `connectGithub(login)` 仅写本地状态，不发起真实 OAuth 交换。

## 7. CI/CD（GitHub Actions，公开仓库标准 runner 免费不限量）

| 流水线 | 触发 | 动作 |
|---|---|---|
| `ci.yml` | PR / push main | `flutter pub get` → `flutter analyze`（零问题门禁）→ `flutter test --coverage`（单元 + widget + golden）→ Web WASM 构建（失败回退 canvaskit）→ APK 冒烟构建 |
| `deploy-web.yml` | push main | Web 构建（wasm → canvaskit 回退）→ SPA 404 回退 `index.html` → 部署 GitHub Pages |
| `release-android.yml` | tag `v*` | JDK 17 + Flutter → `flutter build apk --release` → 签名（Keystore 存 Secrets）→ 上传 GitHub Release |
| `sync-repos.yml` | cron / 手动 | 定时同步脚本：抓取仓库元数据 + 写每日 Star 快照 |

要点：依赖缓存、`if-no-files-found: error` 防止静默失败；Keystore 与 API Key 只放 Secrets。

### 构建命令

```bash
# Web（WASM 优先，失败回退 canvaskit）
flutter build web --release --wasm
flutter build web --release            # canvaskit 回退

# Android Release APK
flutter build apk --release
```

## 8. SEO 与 Web 缓解

- Flutter Web 为客户端渲染 SPA，首屏直出内容有限，对搜索引擎爬虫不友好。
- V1 缓解：静态壳 + 路由 404 回退保证深链可打开；后续由 BFF 为热门仓库生成静态页 / 预渲染内容，补 meta 与结构化数据。

## 9. 成本（目标：零固定成本）

| 项 | 方案 | 成本 |
|---|---|---|
| CI/CD | GitHub Actions（公开仓库） | 免费 |
| Web 托管 | GitHub Pages | 免费额度内 |
| BFF | 边缘函数（如 Workers） | 免费额度内 |
| 图片 | 对象存储 + CDN | 免费额度内 |
| 数据库 | 托管 PostgreSQL（免费档） | 免费额度内 |
| LLM 文案 | 按量调用小模型 | 量级极小 |

国内访问注意：GitHub Pages / 海外边缘节点在中国大陆速度不稳定；若面向国内为主，需评估国内 CDN + 备案方案（决策 D4）。

## 10. 历史方案

第 1–2 轮采用 React Native / Expo（Expo Router + react-native-web + NativeWind）。该方案**已弃用并全部删除**：仓库当前仅保留 Flutter 实现，旧 RN 目录、脚本与口径不再维护。本架构文档的 Flutter 分层、依赖与命令为当前唯一有效口径。
