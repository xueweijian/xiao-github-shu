# 23 · 全局智能搜索 ｜ 24 · Awesome 宝藏合集

> 来源海报：`design/originals/gituncle-2026/13-search-awesome.webp`（左屏 / 右屏）
> 海报标题：智能搜索与 Awesome 宝藏合集 —— 说人话搜项目 · 万能开源求助 · Awesome 列表秒变小红书豆列

---

## 屏 23 · 全局智能搜索（说人话搜项目）

- **屏幕名**：全局智能搜索 · 语义匹配仓库 + 社区求助广场
- **Flutter 路由**：`/search`（查询参数 `?q=` 带入初始关键词）
- **页面类**：`SearchScreen`（`apps/app/lib/features/search/presentation/search_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

用户带着一句话需求找项目（「求一个能批量加徕卡水印的免费工具」）：搜索匹配仓库名 / 中文标题 / 简介 / 标签 / 语言，下方聚合社区求助帖与被采纳的答案。

### 布局结构（从上到下）

1. **页头**：返回钮 + 标题「全局智能搜索」+ 更多钮。
2. **AI 搜索框**：圆角输入框 + 🔍 图标 + ✨ 点缀；初始词可由路由 `?q=` 带入。
3. **匹配结果卡**：标题「叔为你匹配到 3 个高口碑开源神器」；条目行：仓库名 + Star、绿色状态点（开箱即用 / 跨平台 / 网页即用）、AI 说人话一行。
4. **万能的开源圈 · 社区求助广场**：提问卡（作者 + 问题 + 赞数 / 回复数）；采纳答案行（仓库名 + Star + 「已采纳」标记 + 简介）。

### 关键组件与状态

- **搜索态**：空关键词展示热搜 / 历史（预留）；输入后 `searchProvider(query)` 过滤。
- **状态点**：绿色 `AppColors.success` 标注可用形态；无状态信息时隐藏。
- **空态**：无匹配仓库时 `EmptyState`（换个关键词 / 去许愿池提需求）；求助广场无内容时隐藏分区。
- **加载态**：预留结果骨架。

### 交互与路由

- 点结果仓库 → `/repo/${repo.id}`（屏 04）。
- 点采纳答案仓库 → 同上。
- 搜索提交 → 刷新结果；历史词点击回填搜索框（预留）。

### 种子数据来源

- Provider：`searchProvider(query)`、`allReposProvider`（`catalog.dart`）。
- 底层数据：`seedRepos`；匹配纯函数 `searchRepos(...)`（`lib/core/utils/ranking.dart`，匹配 fullName / titleZh / summaryZh / descriptionEn / language / tags / category.label）。
- 求助广场条目在当前种子中为页面内演示结构。

### 验收要点

- 中英文关键词均可命中；结果不重复。
- 条目 Star 数 `formatCount`；状态点与标签语义一致。
- 无结果时有空态与引导，不渲染空白列表。

---

## 屏 24 · Awesome 宝藏合集（列表秒变卡片豆列）

- **屏幕名**：Awesome 宝藏合集 · 分类合集卡片流
- **Flutter 路由**：`/collections`
- **页面类**：`CollectionsScreen`（`apps/app/lib/features/collections/presentation/collections_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

不想逐个搜索，直接按主题合集逛项目：家庭 NAS 必装清单、本地 AI 炼丹工具箱、打工人效率三件套等，合集内仓库以双列卡片呈现。

### 布局结构（从上到下）

1. **页头**：标题「Awesome 宝藏合集」+ 收藏夹钮。
2. **合集概览卡**：合集名（awesome-selfhosted）+ 副标题 + 「已自动剔除 142 个死链与停更项目 · 精选 320 款存活神器」说明 + Star / 收藏人数 / 子分类数。
3. **分类胶囊**：全部 / 私有云 / 影音库 / AI 助手 / 网络穿透 / 协作（预留筛选）。
4. **合集仓库双列卡片**：封面 + 标题 + 存活状态点（生龙活虎 · 更新时间）+ Star + AI 说人话一行。

### 关键组件与状态

- **合集选中态**：分类胶囊过滤合集 / 仓库；当前种子为固定合集列表。
- **存活标记**：绿色点 + `HealthLevel` 文案；停更项目进 ICU / 预警样式。
- **空态**：合集无仓库时 `EmptyState`。
- **加载态**：预留卡片骨架。

### 交互与路由

- 点合集卡 → 预留合集详情（`collectionProvider(id)`）；点仓库卡 → `/repo/${repo.id}`（屏 04）。
- 收藏夹钮 → 已收藏合集 / 仓库（预留）。

### 种子数据来源

- Provider：`collectionsProvider`、`collectionProvider(id)`（`catalog.dart`）。
- 底层数据：`seedCollections`（`seed_data.dart`：`selfhost` 家庭 NAS 必装清单、`ai` 本地 AI 炼丹工具箱、`efficiency` 打工人效率三件套），`items` 引用 `seedRepos`。

### 验收要点

- 合集标题、副标题、emoji、仓库数与 `AwesomeCollection` 字段一致。
- 卡片仓库与合集 `items` 对应；剔除死链说明为演示文案。
