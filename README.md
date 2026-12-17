# 小github叔

> 把 GitHub 做成「小红书」形态：**先看效果，再逛源码**。
> 一套代码双端（H5 + Android），GitHub Actions 零成本 CI/CD。

⚠️ 当前状态：**规划阶段，尚未写代码**。本仓库目前只存放产品与技术方案文档。

## 一句话定位

面向中文开发者的「开源项目发现与种草社区」：

- 用双列视觉流 + 中文场景化卡片，降低逛开源项目的门槛；
- 工具侧做「官方没做的补全与防坑」，社区侧做「小红书式的种草与好玩」。

## 文档索引

| 文档 | 内容 |
|---|---|
| [docs/01-product.md](docs/01-product.md) | 产品定位、用户分层、痛点、V1/V2/V3 范围、北极星指标 |
| [docs/02-architecture.md](docs/02-architecture.md) | 技术选型、目录结构、数据链路、OAuth、CI/CD 流水线、成本 |
| [docs/03-design-system.md](docs/03-design-system.md) | 页面与组件清单、设计 token |
| [docs/04-data-and-compliance.md](docs/04-data-and-compliance.md) | GitHub API 现实约束、合规风险、对创意可行性的影响 |
| [docs/05-ideas-backlog.md](docs/05-ideas-backlog.md) | 38 个产品创意清单 + 可行性标注 |

## 四条核心结论

1. **形态**：双列瀑布流 + 中文卡片 + 详情页（效果图 → 中文简介 → 标签 → Star → 源码 / 私人笔记 / 评论）。
2. **技术**：Web-first（React + TypeScript + Vite + Tailwind）+ Capacitor 封装 Android；GitHub Actions 三条流水线，公开仓库标准 runner 免费且不限分钟数。
3. **数据**：GitHub 官方 API **没有** Trending 端点 → 自建每日 Star 快照，自己算 1/3/7 天涨星榜。这既是数据护城河，也是「热榜」唯一合规来源。
4. **风险**：2026-06 GitHub 宣布收紧 stargazers / watchers 列表访问 → 任何依赖「抓星标用户明细」的玩法（如水军鉴定）不可行，必须改为只用仓库级聚合数据。

## 待定决策

| 编号 | 决策 | 备选 |
|---|---|---|
| D1 | 品牌与仓库名 | 中文「小github叔」/「小Git书」；英文 `gituncle` / `xiao-github-shu` / `octobook` |
| D2 | 前端框架 | React 19（推荐）/ Vue 3 |
| D3 | V1 范围 | 轻量发现流 / 轻量 + 1 个杀手锏（推荐） |
| D4 | 部署区域 | Cloudflare Pages（海外，免备案）/ 国内 CDN + 备案 |
| D5 | 视觉资产 | 参考图来自他人公开分享的原型，logo / 吉祥物 / 配色需原创 |

## 参与方式

规划期以 Issue 讨论为主；代码脚手架在 D1–D4 拍板后启动。
