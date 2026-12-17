# 02 · 技术架构

## 1. 技术选型结论

**Web-first：React 19 + TypeScript + Vite + Tailwind CSS，Capacitor 封装 Android。**

| 方案 | H5 体验 | Android 体验 | Actions 免费构建 | 结论 |
|---|---|---|---|---|
| **React/Vue + Vite + Capacitor** | 顶级（原生 DOM、SEO / 微信分享友好） | 良好（原生容器 + 插件） | 极简（Node + Gradle） | **推荐** |
| Expo（React Native + RN Web） | 良 | 优（原生控件） | 可（prebuild + Gradle） | 备选 |
| Flutter | 一般（包体大、低端机卡） | 顶级 | 中等 | 不选（H5 是主要增长渠道） |
| uni-app | 良 | 良 | 差（云打包绑 HBuilderX） | 不选（开源 CI 别扭） |

**为什么从 Expo 改为 Web-first：**

- 本产品的主增长渠道是 H5（微信 / 小红书分享、搜索），H5 必须是头等公民而不是衍生品。
- 设计稿是典型内容流形态，DOM + CSS 还原成本最低、迭代最快。
- CI 最简单：Node + Gradle，全部在免费 runner 内完成。

**代价与对策：**

- 安卓端是 WebView，长列表与图片多时易掉帧 → 虚拟瀑布流 + 图片懒加载 + 预加载 + 列表骨架屏。
- 原生质感不足 → 用 Capacitor 插件接管状态栏、分享、触感反馈、Deep Link。
- 何时改回 RN/原生：若安卓端留存显著低于 H5，或需要重度原生能力（离线视频、后台任务）时再评估。

## 2. 目录结构（规划）

```
/
├── apps/
│   ├── web/                # React + Vite 主应用（H5）
│   └── android/            # Capacitor 生成的原生工程（可提交也可 CI 生成）
├── packages/
│   ├── ui/                 # 组件库（瀑布流卡片、详情页、Tab 等）
│   ├── tokens/             # 设计 token
│   ├── api/                # 接口层（TanStack Query + 类型）
│   └── shared/             # 工具函数、常量
├── services/
│   ├── bff/                # 边缘 BFF：聚合、裁剪、缓存、OAuth 中转
│   └── jobs/               # 定时任务：抓取、快照、AI 文案
├── .github/workflows/      # CI/CD
└── docs/
```

## 3. 数据链路

```
GitHub REST/GraphQL API
        │  (服务端带 Token 调用，5000 次/小时)
        ▼
Actions 定时任务（每 6 小时）──► 每日 Star 快照表 ──► 1/3/7 天涨星榜
        │                                              │
        ├─► README / 元数据 ──► LLM 生成中文标题 + 简介 + 标签
        ├─► 封面图提取 ──► 对象存储（R2）──► CDN
        ▼
   PostgreSQL（Supabase）：仓库表、快照表、卡片表、用户表、笔记/评论/投票
        ▼
   BFF（Cloudflare Workers）：聚合 + 边缘缓存 JSON + OAuth 中转
        ▼
   客户端（H5 / Android）
```

**关键设计：**

- **客户端绝不直连 GitHub API**（匿名 60 次/小时/IP，国内网络不稳，且 OAuth 换 token 必须服务端持 Secret）。
- **热榜自建**：官方无 Trending API，自己存每日 Star 快照算增量——这是数据护城河。
- **写操作走用户 Token**：加星、读私有 Star 列表用用户自己的 OAuth Token 转发，不消耗公共额度。
- **图片走代理缓存**：README 效果图经 R2 + CDN 分发，解决国内裂图。

## 4. GitHub API 使用策略

| 场景 | 接口 | 认证 | 备注 |
|---|---|---|---|
| 仓库元数据 | `GET /repos/{owner}/{repo}` 或 GraphQL 批量 | App Token | 批量优先用 GraphQL，省配额 |
| 每日 Star 快照 | 同上（`stargazers_count`） | App Token | 只存聚合数，不存用户明细 |
| README | `GET /repos/{o}/{r}/readme`（raw） | App Token | 送 LLM 生成中文文案 |
| Release 资产 | `GET /repos/{o}/{r}/releases` | App Token | V2 安装包匹配 |
| Issue / 反应 | `GET /repos/{o}/{r}/issues` | App Token | V2 脱水 |
| 用户 Star 列表 | `GET /user/starred` | 用户 Token | Star 墓地整理 |
| 加星 | `PUT /user/starred/{o}/{r}` | 用户 Token | 最小 scope |
| ❌ 星标用户列表 | `/repos/{o}/{r}/stargazers` | — | 2026-06 起受限，不使用 |

限流基线：匿名 60 次/小时/IP；认证 5000 次/小时；Actions 内 `GITHUB_TOKEN` 1000 次/小时/仓库；另有二级限流（并发与点数）。所有响应带 `x-ratelimit-*` 头，需做配额监控与退避。

## 5. OAuth 流程

1. 客户端跳转 GitHub 授权页（`client_id` + `redirect_uri` + `scope` 最小化 + `state`）。
2. 回调到 BFF → BFF 用 `client_secret` 换 `access_token`（Secret 只存服务端）。
3. BFF 签发自己的会话（HttpOnly Cookie / JWT），用户 Token 加密存储。
4. Android 通过 Deep Link（`gituncle://auth/callback`）跳回 App。
5. 移动端建议启用 PKCE。

## 6. CI/CD（GitHub Actions，公开仓库标准 runner 免费不限量）

| 流水线 | 触发 | 动作 |
|---|---|---|
| `ci.yml` | PR | typecheck + lint + 单测 + 构建冒烟；不通过不可合并 |
| `deploy-web.yml` | push main | Vite 构建 → Cloudflare Pages 部署 |
| `release-android.yml` | tag `v*` | JDK 17 + Android SDK → `vite build` → `cap sync android` → Keystore（Secrets）签名 → APK/AAB → GitHub Release |
| `sync-repos.yml` | cron 每 6 小时 | 抓取 + 快照 + AI 文案 + 入库 |

要点：依赖缓存（pnpm/Gradle）、矩阵并行、`if-no-files-found: error` 防止静默失败、Keystore 与 API Key 只放 Secrets。

## 7. 成本（目标：零固定成本）

| 项 | 方案 | 成本 |
|---|---|---|
| CI/CD | GitHub Actions（公开仓库） | 免费 |
| H5 托管 | Cloudflare Pages | 免费额度内 |
| BFF | Cloudflare Workers | 免费额度内 |
| 图片 | Cloudflare R2 | 免费额度内 |
| 数据库 | Supabase PostgreSQL | 免费额度内 |
| LLM 文案 | DeepSeek / Qwen / Gemini Flash | 按量，量级极小 |

国内访问注意：Cloudflare 在中国大陆速度不稳定，若面向国内为主，需评估国内 CDN + 备案方案（决策 D4）。
