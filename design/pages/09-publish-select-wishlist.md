# 17 · 发布项目（授权 → 选择仓库） ｜ 18 · 极客社区玩法（许愿池 / 电子宠物）

> 来源海报：`design/originals/gituncle-2026/10-publish-community.webp`（左屏 / 右屏）
> 海报标题：发布项目与极客社区玩法 —— 一键连接 GitHub 自动种草 · 开源许愿池 · 小绿点电子宠物

---

## 屏 17 · 发布项目（GitHub 授权 → 选择我的仓库）

- **屏幕名**：发布项目 · 授权连接 GitHub 并选择要发布的仓库
- **Flutter 路由**：`/publish/select`
- **页面类**：`PublishSelectScreen`（`apps/app/lib/features/publish/presentation/publish_select_screen.dart`）
- **层级**：发布流程子页面（`/publish` 下挂 `select`）。

### 目标用户场景

作者要把自己的开源项目发到发现页：先确认 GitHub 授权状态，粘贴仓库链接或从自己的仓库列表选择，AI 自动提取仓库信息并生成种草预览，确认后发布。

### 布局结构（从上到下）

1. **页头**：返回钮 + 标题「发布项目」+ 分享钮。
2. **授权横幅**：吉祥物插画 +「小github叔 · 晒出你的开源项目！」+ 副标题「让更多人发现你的优秀作品」。
3. **授权连接卡**：GitHub 头像链 + 「授权连接 GitHub 账号」+ 已连接状态（`@geek_user`）；说明「授权后即可同步你的 GitHub 收藏与仓库，自动给原仓库加星」。
4. **GitHub 仓库链接**：输入框（`https://github.com/username/my-awesome-repo`）。
5. **AI 提取钮**：「✨ AI 自动提取仓库信息 & 生成种草文案」胶囊。
6. **AI 帮你说人话预览卡**：标题 + 标签行 + 文案段落。
7. **免责说明**：发布后以社区分享形式公开展示，不会修改 GitHub 仓库。
8. **底部主 CTA**：「🚀 立即发布项目（同步到发现页）」深色大钮。

### 关键组件与状态

- **授权态**：`AppState.githubConnected`；未连接时卡片引导去 `/auth/github`（屏 28），已连接展示 `userLogin`。
- **链接校验**：输入空 / 格式非法时 AI 提取钮置灰；提取后回填预览卡。
- **预览态**：标题 / 标签 / 文案为 AI 预览；未提取前展示占位提示。
- **发布加载态**：CTA `loading` 展示加载圈，成功后跳转发现流。

### 交互与路由

- 授权钮 → `/auth/github`（屏 28）；回调后 `connectGithub(login)` 回写状态。
- AI 提取 → 演示态从 `seedRepos` / `published` 匹配同名仓库回填；真实数据由 BFF 聚合。
- 立即发布 → `publishRepo(...)`，新仓库进入 `AppState.published` 并出现在 `/discover`。

### 种子数据来源

- 状态：`appStateProvider.githubConnected / userLogin / published`；写操作 `connectGithub / publishRepo`。
- 仓库匹配池：`allReposProvider`（`seedRepos`）。

### 验收要点

- 未授权时不可选择「我的仓库」，只可粘贴链接演示。
- 预览卡字段（标题、标签、文案）与发布后生成的 `Repo` 一致。
- 发布不调用任何 GitHub 写接口；文案注明仅社区分享。

---

## 屏 18 · 极客社区玩法（许愿池 / 小绿点电子宠物）

- **屏幕名**：极客社区玩法 · 开源许愿池 + 极客电子宠物 + 榜单
- **Flutter 路由**：`/wishlist`
- **页面类**：`WishlistScreen`（`apps/app/lib/features/community/presentation/wishlist_screen.dart`）
- **层级**：Tab 页（`StatefulShellRoute` 第 4 分支「许愿池」）。

### 目标用户场景

有需求找不到项目的用户在许愿池提需求 / 附议；作者与玩家在这里围观愿望认领进度；电子宠物用打卡成长做留存钩子；榜单展示活跃玩家与悬赏。

### 布局结构（从上到下）

1. **页头**：标题「极客社区玩法」+ 搜索钮。
2. **玩法分段胶囊**：开源许愿池 / 极客宠物 / 深夜卷王 / 赏金猎人。
3. **开源许愿池**：愿望卡片——标题（求一个…工具）、附议数、「我也想要 +1」钮；状态标签（求立项 / 有人立项 / 已上线）。
4. **极客电子宠物 · CodeCat**：像素猫插画 + 连续打卡天数；今日提交 commits、饱食度进度条、本周绿格成长进度。
5. **深夜卷王 & 赏金猎人榜**：榜单行（今日深夜修仙 TOP1、悬赏任务 + 报名人数）。

### 关键组件与状态

- **附议态**：`AppState.supportedWishIds`；已附议卡片按钮为已支持态，附议数 +1；重复点击不叠加。
- **愿望状态**：`WishItem.status`（求立项 / 有人立项 / 已上线）映射标签色。
- **宠物进度**：连续打卡 / 饱食度 / 绿格为演示进度条；提交数演示。
- **空态**：许愿池无愿望时 `EmptyState`（发布第一个愿望）。
- **加载态**：预留卡片骨架。

### 交互与路由

- 「我也想要 +1」→ `AppController.supportWish(wishId)`。
- 发布愿望 → 预留输入入口；`addWish(content)` 插入列表顶部。
- 点愿望关联项目 / 榜单仓库 → `/repo/${repo.id}`（屏 04）。

### 种子数据来源

- Provider：`wishesProvider`、`teamUpsProvider`（`catalog.dart`）。
- 底层数据：`seedWishes`（5 条愿望：语音转文字 / 徕卡水印 / 摸鱼神器 / 旧手机监控 / Obsidian 主题）；附议态 `AppState.supportedWishIds`。
- 电子宠物与榜单在当前种子中为页面内演示结构。

### 验收要点

- 附议后按钮态与计数即时更新；同一愿望不可重复附议。
- 愿望分类 / 状态标签与 `WishItem` 字段一致；时间走 `formatRelativeTime`。
