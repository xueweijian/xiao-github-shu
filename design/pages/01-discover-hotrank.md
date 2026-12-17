# 01 · 发现页 ｜ 02 · 热榜页

> 来源海报：`design/originals/gituncle-2026/01-discover-hotrank.webp`（左屏 / 右屏）
> 海报标题：把 GitHub 做成小红书 —— 按兴趣刷开源项目 · 1/3/7 天谁涨星快

---

## 屏 01 · 发现页（双列瀑布流）

- **屏幕名**：发现页 · 按兴趣刷开源项目（分类频道 + 双列瀑布流）
- **Flutter 路由**：`/discover`
- **页面类**：`DiscoverScreen`（`apps/app/lib/features/discover/presentation/discover_screen.dart`）
- **层级**：Tab 页（`StatefulShellRoute` 第 1 分支），底部由 `AppBottomNav` 承载，页面自身不画底栏。

### 目标用户场景

技术学习者 / 独立开发者打开 App 后的第一屏：不带着明确关键词，靠信息流「刷」到中文场景化的开源项目；先看封面与 AI 说人话简介，感兴趣再点进详情。

### 布局结构（从上到下）

1. **顶部搜索框**：圆角浅灰底，占位文案「搜开源项目、神仙工具…」；点击跳转 `/search`。
2. **顶部三段 Tab**：关注 / 发现 / 最新（对应 `FeedTab.follow` / `FeedTab.discover` / `FeedTab.latest`），选中为墨色胶囊实底白字。
3. **分类频道胶囊行**：推荐 ✨ / AI说人话 🤖 / 效率工具 ⚡ / 垃圾佬·NAS 📦 / 苹果生态 🍎 / 设计 🎨 / ＋（对应 `RepoCategory` 枚举）；可横向滚动，第二行可收纳更多分类与「＋」入口。
4. **双列瀑布流**：`flutter_staggered_grid_view` 两列，单元格为 `RepoCard`（封面 → AI 标题 → 说人话简介 → 标签 → 水军鉴定 + 点赞数）。

### 关键组件与状态

- **选中 / 未选中**：频道胶囊、顶部 Tab 走 `Pill(selected: …)`；选中墨色底白字，未选白底墨字带 `AppColors.line` 描边。
- **卡片组件**：`RepoCard(repo, onTap, likes, tagline, showGenuine)`；封面 `CoverArt` 右上角 `StarBadge`；标签 `TagPill`；水军鉴定按 `repo.genuine ≥ 95` 走 `TagTone.success`，否则 `TagTone.brand`。
- **空态**：关注 Tab 且尚未关注任何作者时，用 `EmptyState`（emoji + 一句话 + 去发现的引导操作）；分类下无结果同理。
- **加载态**：首帧 / 下拉刷新期间显示与 `RepoCard` 同结构的骨架占位（灰块），避免布局跳动；当前种子数据为同步内存态，加载态为预留。

### 交互与路由

- 点卡片 → `context.push('/repo/${repo.id}')`（详情屏 04）。
- 点搜索框 → `context.push('/search')`（屏 25）。
- 频道胶囊点击 → 切换 `feedProvider` 的 `category` 参数；顶部 Tab 切换 `tab` 参数。
- 点赞图标 → `AppController.toggleLike(repoId)`，写入 `appStateProvider`；不跳转。
- 底栏：发现 / 热榜 / 发布 / 许愿池 / 我的，由 `AppBottomNav` 统一处理。

### 种子数据来源

- Provider：`feedProvider(({FeedTab tab, RepoCategory? category}))`、`allReposProvider`（`lib/core/providers/catalog.dart`）。
- 底层数据：`seedRepos`（`lib/core/data/seed_data.dart`，18 条离线种子仓库）；关注过滤依据 `AppState.followedAuthors`。
- 排序 / 过滤纯函数：`filterFeed(...)`（`lib/core/utils/ranking.dart`）。

### 验收要点

- 双列卡片高度随封面与文案自适应，不裁切标题；标签最多 3 枚。
- 切换分类 / Tab 时列表正确过滤；关注 Tab 空态有引导。
- 卡片 Star 数走 `formatCount`（如 8.0k / 552.9k），与海报一致。
- 页面底部保留约 96px 内边距，避免内容被悬浮底栏遮挡。

---

## 屏 02 · 热榜页（1/3/7 天涨星榜）

- **屏幕名**：热榜页 · 1/3/7 天涨星榜（总榜 / 1 天 / 3 天 / 7 天 / 黑马榜 / 开源斗兽场）
- **Flutter 路由**：`/hot`（嵌套子路由 `/hot/arena` 复用 `ArenaScreen`）
- **页面类**：`HotScreen`（`apps/app/lib/features/discover/presentation/hot_screen.dart`）
- **层级**：Tab 页（`StatefulShellRoute` 第 2 分支）。

### 目标用户场景

想快速知道「今天 / 近三天 / 近一周 GitHub 上什么项目最火」的用户；按区间涨星排序，并列入口跳转到斗兽场横向 PK。

### 布局结构（从上到下）

1. **页头**：居中标题「热榜」，右侧圆形搜索钮 → `/search`。
2. **榜单分段胶囊**：总榜 / 1天 / 3天 / 7天 / 黑马榜 / 开源斗兽场（对应 `HotRange.total / day1 / day3 / day7 / darkHorse / arena`）。
3. **榜单横幅**：「🔥 1/3/7 天暴涨榜：谁是今日 GitHub 顶流？」。
4. **排名行列表**：`RepoRankTile`——左侧名次（前 3 名品牌橙，其余墨灰）+ 小封面 + 作者 / 仓库名 + AI 说人话 + 标签 + 右侧 Star 数与今日涨星（`+1.2k` 品牌橙）。
5. **内嵌斗兽场卡片**（海报右屏中部）：展示一场 `ArenaBattle`（两方头像、得票占比、雷达图缩略、「投票站队」钮），点击进入 `/arena`（屏 03）。

### 关键组件与状态

- **分段选中态**：`Pill(selected: …)`；黑马榜为 Star < 5 万且 7 天涨星速度最高的条目。
- **排名行**：`RepoRankTile(ranked, onTap, showDelta)`；`showDelta` 控制右侧区间涨星；总榜 `delta` 为累计 Star，其余为区间涨星。
- **内嵌 PK 卡**：复用斗兽场数据（`battlesProvider`），未投票时展示双方票数，投票后 `AppController.voteBattle(battleId, side)` 更新占比。
- **空态**：某区间无快照数据时显示 `EmptyState`；当前种子数据均有快照。
- **加载态**：榜单计算为纯函数，预留骨架行。

### 交互与路由

- 点排名行 → `/repo/${repo.id}`（屏 04）。
- 点内嵌 PK 卡 / 分段「开源斗兽场」→ `/arena`（屏 03）。
- 点搜索钮 → `/search`（屏 25）。
- 分段切换 → 刷新 `hotProvider(range)`。

### 种子数据来源

- Provider：`hotProvider(HotRange)`、`battlesProvider`（`lib/core/providers/catalog.dart`）。
- 底层数据：`seedRepos` 的 `snapshots`（`StarSnapshot` 每日快照）；`seedBattles`（内嵌 PK 卡）。
- 排序纯函数：`buildRanking(...)`（`lib/core/utils/ranking.dart`），区间涨星 = 当前 Star − N 天前快照。

### 验收要点

- 1 天 / 3 天 / 7 天榜按区间涨星降序，并列时按总 Star 降序；黑马榜过滤 Star < 5 万。
- 名次前 3 名数字为品牌橙；涨星角标格式 `+1.2k`。
- 榜单数据只来自自建快照，不抓取星标用户明细（合规口径见 `docs/04-data-and-compliance.md`）。
