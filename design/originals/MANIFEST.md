# 设计原图清单（MANIFEST）

本目录是视觉事实来源。**每张海报包含 2 个手机屏幕**，实现时按屏拆解。

## A. 小github叔 · GitUncle（iOS 2026 视觉规范）

目录：`originals/gituncle-2026/` — 14 张海报，28 个屏幕。

来源：用户 2026-12-17 上传 15 张，其中第 2 张与第 1 张 MD5 完全一致，已去重（故编号从 01 跳到 03）。

| 文件 | 海报标题 | 屏幕 1 | 屏幕 2 | 源链接（临时，可能过期） |
|---|---|---|---|---|
| `01-discover-hotrank.webp` | 把 GitHub 做成小红书 | 发现页：按兴趣刷开源项目（分类频道 + 双列瀑布流） | 热榜页：1/3/7 天涨星榜 | [源图](https://aka.doubaocdn.com/s/t1EoMMeSig) |
| `03-hardware-download.webp` | 垃圾佬硬件伴侣与傻瓜下载 | 垃圾佬 / NAS 专区（按宿主机硬件筛项目） | 傻瓜式下载：自动识别设备、一键装到合适设备 | [源图](https://aka.doubaocdn.com/s/Q7na7QN4o7) |
| `04-arena-alternatives.webp` | 开源斗兽场与免费平替 | 开源斗兽场 PK（雷达图横评） | 开源平替一键搜（收费软件 → 免费开源） | [源图](https://aka.doubaocdn.com/s/6U6jeblxpZ) |
| `05-detail-source.webp` | 先看效果，再逛源码 | 项目详情 · AI 说人话（效果图 + 中文简介 + 标签） | 源码 · 私密笔记 · 社区讨论 | [源图](https://aka.doubaocdn.com/s/80iUMFuJr6) |
| `06-ai-code-reader.webp` | AI 伴读源码与泛开源可视化 | 源码文件 + AI 逐段解释 | 泛开源可视化（MCP 配置 / 字体预览 / 3D 模型预览） | [源图](https://aka.doubaocdn.com/s/lwfTZB1c10) |
| `07-star-garden.webp` | 专治赛博仓鼠与水平眼疲劳 | 我的 Star 宝库：AI 自动归类 | 项目体检：存活率 / 部署门槛 / 指标 | [源图](https://aka.doubaocdn.com/s/YgNykjOTRC) |
| `08-publish-ai-workshop.webp` | 开发痛笔记与 AI 种草工坊 | 发布项目 | AI 种草工坊：一键生成种草文案 | [源图](https://aka.doubaocdn.com/s/GymKGooaJq) |
| `09-daily-blindbox.webp` | 每日盲盒与极客成分名片 | 每日盲盒：抽冷门神器 | 极客成分鉴定名片（可分享） | [源图](https://aka.doubaocdn.com/s/p8GF7LUvY8) |
| `10-publish-community.webp` | 发布项目与极客社区玩法 | 发布项目（GitHub 授权 → 选择我的仓库） | 极客社区玩法（许愿池 / 小绿点电子宠物） | [源图](https://aka.doubaocdn.com/s/2tPdr485XT) |
| `11-private-notes.webp` | 私密笔记与极客灵感编辑器 | 私密笔记列表 | 极客灵感编辑器（Markdown） | [源图](https://aka.doubaocdn.com/s/lMh8Ett7UP) |
| `12-profile-follow.webp` | 我的主页与宝藏博主追更 | 我的主页（数据档案 + 贡献绿格） | 宝藏博主 · 关注列表（只推大事） | [源图](https://aka.doubaocdn.com/s/YspMu6RJ1G) |
| `13-search-awesome.webp` | 智能搜索与 Awesome 宝藏合集 | 全局智能搜索（说人话搜项目） | Awesome 宝藏合集（列表秒变卡片） | [源图](https://aka.doubaocdn.com/s/415DwNfUpc) |
| `14-message-collab.webp` | 消息与极客协作 | 消息中心（PR 协助 / 新星速递） | 组队求贤广场（独立开发者互助） | [源图](https://aka.doubaocdn.com/s/HOUt2bbJuE) |
| `15-welcome-auth.webp` | 欢迎首屏与 GitHub 授权登录 | 欢迎首屏（品牌 + 价值主张 + 登录按钮） | GitHub 授权登录（极简、原生安全授权） | [源图](https://aka.doubaocdn.com/s/VvclMOVu3N) |

品牌信息（从海报读取）：中文名「小github叔」，英文名 **GitUncle**，标注 "Designed for Apple Devices / iOS 2026 视觉规范"。

> 源链接是本会话上传附件的临时地址，仅在原图未推送入库前用于预览；入库后以仓库文件为准。

> 视觉资产注意：海报中的 logo 与吉祥物为设计稿示意，正式实现前需确认是否原创可用。

## B. 小Git书（早期参考原型）

目录：`originals/`（3 张海报）+ `originals/screens/`（裁出的 6 个单屏）

| 文件 | 屏幕 |
|---|---|
| `poster-01-discover-hot.webp` → `screens/01-discover.png`、`screens/02-hot.png` | 发现页、热榜页 |
| `poster-02-detail.webp` → `screens/03-detail.png`、`screens/04-source-discussion.png` | 项目详情、源码与讨论 |
| `poster-03-connect-publish.webp` → `screens/05-connect-github.png`、`screens/06-publish.png` | 连接 GitHub、发布项目 |

说明：这是另一套品牌（"小Git书"）的早期原型，布局与信息架构可参考，**品牌元素不可直接复用**。逐页说明见 `pages/01–06`。

## C. 待补

- [ ] A 套 28 屏的逐页说明（`pages/`）与组件 / Token 校对（A 套标注为 iOS 规范，需确认 Android / H5 的适配取值）
- [ ] 设计源文件（Figma）——当前仅有位图，精确色值 / 字号 / 间距为目测近似
- [ ] 组件状态图（按下态、加载态、空态、错误态、长内容态）
