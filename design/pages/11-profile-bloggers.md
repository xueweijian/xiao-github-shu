# 21 · 我的主页 ｜ 22 · 宝藏博主追更

> 来源海报：`design/originals/gituncle-2026/12-profile-follow.webp`（左屏 / 右屏）
> 海报标题：我的主页与宝藏博主追更 —— 个人极客档案 · 只看大事反骚扰订阅 · 像刷博主一样追开源大佬

---

## 屏 21 · 我的主页（数据档案 + 贡献绿格）

- **屏幕名**：我的 · 个人极客档案 / 收藏笔记 / 大事订阅
- **Flutter 路由**：`/me`
- **页面类**：`ProfileScreen`（`apps/app/lib/features/profile/presentation/profile_screen.dart`）
- **层级**：Tab 页（`StatefulShellRoute` 第 5 分支「我的」）。

### 目标用户场景

用户查看自己的极客档案：关注 / 粉丝 / Star / 私人笔记统计、贡献绿格、收藏夹入口、大事推送订阅开关与屏蔽词设置。

### 布局结构（从上到下）

1. **页头**：标题「我的」。
2. **身份卡**：头像 + 昵称（极客老王 @wang_dev）+ 认证标签（GitHub 认证开发者 · 架构师）。
3. **统计行**：关注 48 / 粉丝 1.2k / Star 842 / 私人笔记 36，四格 `StatBlock`。
4. **贡献绿格卡**：连续提交 12 天 · 赛博猫饱食度 100%；绿格日历；底部「本月贡献 142 commits · 击败 94% 同级开发者」。
5. **我的私人笔记 & 收藏夹**：行（842 个收藏 · 36 篇笔记）+ 箭头 → 收藏 / 笔记列表。
6. **只看大事反骚扰订阅**：开关组——仅推大版本 v2.0 / 协议变更预警 / 单日暴涨 500 星。
7. **自定义频道 & 屏蔽水货关键词**：行（已屏蔽 12 个无关词）+ 箭头。

### 关键组件与状态

- **账号态**：`AppState.userName / userLogin / githubConnected`；未登录展示演示档案与「连接 GitHub」引导。
- **统计**：Star 数来自 `starredIds`，收藏来自 `savedIds`，笔记来自 `notesProvider`。
- **开关态**：订阅开关为本地设置（持久化到 `LocalStore`）；开启品牌绿，关闭中性灰。
- **空态**：未登录时档案区展示空态引导；收藏 / 笔记为空时对应列表走空态。
- **加载态**：预留统计骨架。

### 交互与路由

- 收藏夹行 → 收藏仓库列表（复用 `savedReposProvider`）；笔记行 → `/notes`（屏 19）。
- 屏蔽词行 → 预留频道 / 关键词管理页。
- 连接 / 解绑 GitHub → `/auth/github`（屏 28）、`disconnectGithub`。

### 种子数据来源

- Provider：`savedReposProvider / likedReposProvider / notesProvider / bloggersProvider`（`catalog.dart`）。
- 状态：`appStateProvider`（`userLogin / userName / githubConnected / starredIds / savedIds / followedAuthors`）。
- 演示统计数值在未登录态由页面兜底展示，真实数据来自 BFF。

### 验收要点

- 统计数字与对应列表条数一致；绿格与提交数为演示结构，不伪造他人贡献。
- 开关切换即时生效并持久化；未授权状态下不显示同步来的私有数据。

---

## 屏 22 · 宝藏博主主页（关注列表 · 只推大事）

- **屏幕名**：宝藏博主 · 追更大佬动态流
- **Flutter 路由**：`/bloggers`
- **页面类**：`BloggersScreen`（`apps/app/lib/features/profile/presentation/bloggers_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

像刷博主一样追开源大佬：看博主身份与简介、已过滤琐碎 Commit 的大事动态（新作 / 刚点 Star / 精选合集），关注 / 取关。

### 布局结构（从上到下）

1. **页头**：返回钮 + 标题「宝藏博主主页」+ 分享钮。
2. **博主身份卡**：头像 + 名字（Anthony Fu @antfu）+ 「开源顶流博主」徽章 + 已关注钮；简介（Vue & Vite 核心团队成员…）。
3. **过滤提示条**：「已智能过滤 99% 琐碎 Commit，只看高价值开源动态 🛡」。
4. **动态分段**：TA 的新作品 / TA 刚点 Star / 精选合集。
5. **动态卡片流**：
   - 新作卡：标题 + 封面 + 简介 + 标签 + Star / Fork / 点赞；
   - 刚点 Star 卡：仓库名 + 简介 + 标签 + Star / 点赞。

### 关键组件与状态

- **关注态**：`AppState.followedAuthors` 含 login 时按钮为「已关注」实底；点击 `toggleFollowAuthor(login)` 切换。
- **分段选中态**：`Pill(selected: …)`；动态按分段过滤。
- **空态**：某分段无动态时 `EmptyState`；未关注任何博主时引导去发现。
- **加载态**：预留卡片骨架。

### 交互与路由

- 点动态内仓库 → `/repo/${repo.id}`（屏 04）。
- 分享钮 → `share_plus` 分享博主主页（预留）。

### 种子数据来源

- Provider：`bloggersProvider`（`catalog.dart`），关注态来自 `AppState.followedAuthors`。
- 底层数据：`seedBloggers`（`seed_data.dart`：sindresorhus / gaearon / antfu / ruanyf / DIYgod，含 `tagline / bigNews / repoCount / starTotal / isFollowing`）。

### 验收要点

- 关注按钮态与 `followedAuthors` 一致；博主简介、大事件文案与 `FollowedBlogger` 字段一致。
- 动态标签带 `#`；Star / 点赞数走 `formatCount`。
