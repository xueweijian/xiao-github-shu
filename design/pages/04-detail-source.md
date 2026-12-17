# 07 · 项目详情（AI 说人话） ｜ 08 · 源码 · 笔记 · 讨论

> 来源海报：`design/originals/gituncle-2026/05-detail-source.webp`（左屏 / 右屏）
> 海报标题：先看效果，再逛源码 —— 项目详情 · AI 说人话配料表 · 避坑宝典 · 社区交作业晒魔改

---

## 屏 07 · 项目详情 · AI 说人话（效果图 + 中文简介 + 标签）

- **屏幕名**：项目详情页 · 先看效果，再读 AI 人话简介
- **Flutter 路由**：`/repo/:id`
- **页面类**：`RepoDetailScreen`（`apps/app/lib/features/repo/presentation/repo_detail_screen.dart`）
- **层级**：仓库主页面，子路由 `source / code / health / download` 均挂在其下。

### 目标用户场景

从发现 / 热榜 / 搜索点进一个仓库：先看效果图与 AI 中文简介判断「是不是我要的」，再看部署门槛、存活率、协议等配料表，决定 Star / 收藏 / 试玩 / 逛源码。

### 布局结构（从上到下）

1. **顶栏**：返回钮 + 仓库头像 + 仓库名 + 「关注作者」钮 + 分享钮。
2. **效果图轮播**：封面图（无图时 `CoverArt` 渐变海报 + emoji），底部圆点指示器。
3. **标题与统计行**：AI 中文标题；水军鉴定（`genuine`% 真·自来水）、Star 数、Fork 数。
4. **AI 帮你说人话（TL;DR）**：中文痛点简介段落。
5. **标签行**：`#AI #苹果 #本地生图 …`（`repo.tags`）。
6. **代码配料表**：语言占比（`LanguageBar` + 语言 / 协议）；部署门槛徽章（`DeployBadge`）、存活率徽章（`HealthBadge`）、显存 / 运行条件提示。
7. **双 CTA**：「⭐ GitHub Star（8.0k）」深色主钮 +「⚡ 一键体验 Demo」描边钮（有 `demoUrl` 时展示）。
8. **避坑宝典 / 快速自救指南**：编号要点列表（模型目录、芯片要求、LoRA 等）。
9. **底部操作栏**：评论输入框 + 点赞 + 收藏 + 评论数 + 分享。

### 关键组件与状态

- **关注态**：`AppState.followedAuthors` 含作者 login 时按钮为已关注实底，否则描边；点击 `toggleFollowAuthor`。
- **Star / 收藏 / 点赞态**：分别由 `AppState.starredIds / savedIds / likedIds` 驱动；按钮图标与计数随 `AppController` 写操作更新。
- **徽章**：`DeployBadge(level)`（双击 / 命令行 / Docker / 编译）、`HealthBadge(level)`（生龙活虎 / 佛系养老 / 已进 ICU / 大概率跑路）。
- **空态**：`repoProvider` 查不到 id 时展示「仓库不存在或已下架」`EmptyState`，提供返回发现页操作。
- **加载态**：预留详情骨架（封面块 + 文案灰条）。

### 交互与路由

- Star 钮 → `toggleStar(repoId)`；收藏 → `toggleSave`；点赞 → `toggleLike`。
- Demo 钮 → `url_launcher` 打开 `repo.demoUrl`。
- 分享钮 → `share_plus` 分享仓库名 + 中文简介（预留）。
- 底部评论输入 → 跳 `/repo/:id/source` 讨论区（屏 08）。
- 顶栏 / 徽章可分别跳到：源码 `/repo/:id/source`、体检 `/repo/:id/health`、下载 `/repo/:id/download`、伴读 `/repo/:id/code`。

### 种子数据来源

- Provider：`repoProvider(id)`、`repoCommentsProvider(id)`、`noteForRepoProvider(id)`、`savedReposProvider / likedReposProvider`（`lib/core/providers/catalog.dart`）。
- 底层数据：`seedRepos`（`seed_data.dart`）；用户态来自 `appStateProvider`（`likedIds / starredIds / savedIds / followedAuthors`）。
- 格式化：`formatCount`（Star / Fork）、`formatTag`（标签）。

### 验收要点

- 标题、简介、标签、语言、协议、徽章均与 `Repo` 模型字段一致，不出现模型外字段。
- 无 Demo 链接时「一键体验 Demo」钮隐藏；无封面图时渐变海报兜底。
- 底部操作栏在滚动时固定于内容区下方，不被悬浮底栏遮挡。

---

## 屏 08 · 源码 · 私密笔记 · 社区讨论（仓库子页）

- **屏幕名**：源码树 / 避坑宝典 / 讨论区 / 私人笔记 切换页
- **Flutter 路由**：`/repo/:id/source`
- **页面类**：`RepoSourceScreen`（`apps/app/lib/features/repo/presentation/repo_source_screen.dart`）
- **层级**：详情页子路由。

### 目标用户场景

看完简介想进一步逛仓库：浏览源码树与最新提交、看社区交作业 / 晒魔改评论、查阅或新建关联私人笔记；四个视角在同一页面内分段切换。

### 布局结构（从上到下）

1. **顶栏**：返回 + 头像 + 仓库名 + 关注作者 + 分享。
2. **分段 Tab**：源码树 / 避坑宝典 / 讨论区（38）/ 私人笔记；讨论区徽标为评论条数。
3. **源码速览与动态卡**：
   - 「查看 GitHub 仓库」入口（owner/name）+ 右侧箭头；
   - 最新提交（标题 + 相对时间）；
   - 目录树（`src/`、`Models/`、`UI/`…），每行带说明（核心控制器 · 1200 行 Swift）。
4. **社区交作业 & 晒魔改**：评论列表（头像 + 作者 + 内容 + 附图缩略位 + 相对时间 + 点赞）；顶部刷新钮。
5. **私人笔记段**：关联本仓库的 `PrivateNote`（标题 + 更新时间 + 摘要），无笔记时引导新建 → `/notes/editor?repo=:id`。
6. **底部操作栏**：评论输入框 + 点赞 + 收藏 + 评论 + 分享。

### 关键组件与状态

- **Tab 选中态**：`Pill(selected: …)`；讨论条数来自 `repoCommentsProvider(id).length`。
- **评论项**：`AuthorRow` + 内容 + `toggleCommentLike(repoId, commentId)`；回复层级缩进展示（`Comment.replies`）。
- **评论输入**：空文本不可发送；发送后 `addComment(repoId, text, replyToId?)` 插入列表顶部；本人评论头像用 `AppState.userName`。
- **笔记态**：有笔记展示摘要；无笔记 `EmptyState` 引导去编辑器。
- **空态**：讨论区无评论时展示「还没有交作业，来抢沙发」空态。
- **加载态**：预留评论骨架。

### 交互与路由

- 目录项 → 预留跳文件级浏览；有源码文件时可进 `/repo/:id/code`（屏 09）。
- 「查看 GitHub 仓库」→ `url_launcher` 打开外部仓库页（演示态不直连 API）。
- 新建 / 编辑笔记 → `/notes/editor?repo=:id`（屏 22）。
- 点赞 / 收藏 / 关注 → 写入 `appStateProvider`。

### 种子数据来源

- Provider：`repoProvider(id)`、`repoCommentsProvider(id)`、`noteForRepoProvider(id)`（`catalog.dart`）。
- 底层数据：`seedComments`（`seed_data.dart`：`openmtp / immich / ruff / syncthing` 等仓库评论，含回复与作者标记）、`seedNotes`（关联仓库的私密笔记）。
- 评论写操作：`AppController.addComment / toggleCommentLike`。

### 验收要点

- 讨论区条数与实际评论数一致；评论时间走 `formatRelativeTime`。
- 发送评论后列表即时更新，且不写入种子常量（只改内存态 / 本地持久化）。
- 私人笔记仅自己可见，不进入社区评论流。
