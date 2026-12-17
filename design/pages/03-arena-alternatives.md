# 05 · 开源斗兽场 PK ｜ 06 · 开源平替搜一搜

> 来源海报：`design/originals/gituncle-2026/04-arena-alternatives.webp`（左屏 / 右屏）
> 海报标题：开源斗兽场与免费平替 —— 热门项目硬核 PK 雷达图 · 收费软件一键找免费开源替代

---

## 屏 05 · 开源斗兽场 PK（雷达图横评 + 站队投票）

- **屏幕名**：开源斗兽场 PK · 两个项目多维度横向对比
- **Flutter 路由**：`/arena`（热榜内嵌入口 `/hot/arena` 复用同一 `ArenaScreen`）
- **页面类**：`ArenaScreen`（`apps/app/lib/features/arena/presentation/arena_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

在两个同类开源项目间纠结的用户：用雷达图看维度差异，用票数看社区倾向，投出自己的一票；下方可看社区热门讨论。

### 布局结构（从上到下）

1. **页头**：返回钮 + 标题「开源斗兽场 PK」+ 搜索钮。
2. **PK 分类胶囊**：热门 PK / NAS 相册 / AI 工具 / 数据库 / 编辑器 / ＋（预留分类筛选）。
3. **对战卡片**：
   - 标题（如 Immich vs PhotoPrism）+ 副标题（NAS 私人相册终极对决）；
   - 左右两方头像 + 中间 VS 圆标；
   - 雷达图（`fl_chart`）：维度如内存占用 / 社区好评 / 更新频率 / 中文支持 / 上手难度；
   - 票数条：左 68% 胜出（1.4w 票）／右 32%，占比条双色；
   - 两个站队按钮（左品牌橙 / 右蓝紫）。
4. **社区热门讨论**：「2.3w 人参与」，评论列表（头像 + 作者 + 观点 + 点赞），底部「查看完整对比报告」入口。

### 关键组件与状态

- **投票态**：未投票展示原始票数；投票后 `AppController.voteBattle(battleId, 'left'|'right')`，占比按新票数重算；已投票方按钮为实底，另一方为描边。
- **雷达图**：双方 `leftScores / rightScores` 按 `dimensions` 绘制；分值 0–1。
- **讨论列表**：复用评论样式（`AuthorRow` + 点赞钮）；讨论数据当前为页面内演示结构。
- **空态**：无对战数据时 `EmptyState`。
- **加载态**：预留骨架卡片。

### 交互与路由

- 点头像 / 项目名 → `/repo/${repo.id}`（屏 04）。
- 站队按钮 → 写入 `appStateProvider.votedBattle`；同一 battle 重复投票以最后一次为准。
- 返回钮 → `Navigator.maybePop()`。

### 种子数据来源

- Provider：`battlesProvider`（`lib/core/providers/catalog.dart`），投票态来自 `AppState.votedBattle`。
- 底层数据：`seedBattles`（`seed_data.dart`：`b1` Immich vs PhotoPrism、`b2` Ruff vs Flake8），双方 `left / right` 引用 `seedRepos`；维度与分值见 `ArenaBattle.dimensions / leftScores / rightScores`。

### 验收要点

- 雷达图维度数量与 `dimensions` 一致；票数占比之和为 100%。
- 投票后按钮态与占比即时更新；票数格式化走 `formatVotes`（如 1.4w 票）。
- 讨论区不展示可被抓取的用户隐私明细，评论仅用种子作者化名。

---

## 屏 06 · 开源平替搜一搜（收费软件 → 免费开源）

- **屏幕名**：开源平替搜一搜 · 输入收费软件名找免费开源替代
- **Flutter 路由**：`/alternatives`（支持查询参数 `?q=`）
- **页面类**：`AlternativesScreen`（`apps/app/lib/features/arena/presentation/alternatives_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

用户心里有一个收费软件（Photoshop / Notion / 百度网盘…），想立刻找到能平替的开源项目，看到替代理由、节省金额与适用形态。

### 布局结构（从上到下）

1. **页头**：返回钮 + 标题「开源平替搜一搜」+ 书签 / 分享钮。
2. **搜索框**：占位「搜收费软件找免费开源平替」；支持输入收费软件名或关键词。
3. **热门平替胶囊**：热门平替 / Adobe 替代 / 笔记协作 / 网盘工具 / 开发工具（预留快捷筛选）。
4. **平替映射卡片列表**：
   - 左侧付费软件图标 VS 开源仓库封面；
   - 标题「Photoshop 免费平替 → Photopea / GIMP」；
   - 标签：立省 ¥888/年、网页直接用、纯本地开源、Docker 一键部署等；
   - AI 说人话理由；点赞 / Star 数；推荐作者署名。

### 关键组件与状态

- **搜索态**：空关键词展示 `alternativesCatalogProvider` 全量映射；输入后走 `alternativesProvider(query)`，按付费名包含匹配。
- **标签色**：省钱 / 形态标签用 `TagTone.brand` / `info` / `purple` 区分。
- **空态**：无匹配平替时 `EmptyState`（「暂未收录该软件的开源平替」+ 去搜索开源项目）。
- **加载态**：预留骨架卡片。

### 交互与路由

- 点卡片内开源仓库 → `/repo/${repo.id}`（屏 04）。
- 搜索框输入 → 刷新结果列表；可通过 `/alternatives?q=Notion` 深链带入初始关键词（`initialQuery`）。
- 分享钮 → `share_plus` 分享当前卡片文案（预留）。

### 种子数据来源

- Provider：`alternativesCatalogProvider`、`alternativesProvider(query)`（`lib/core/providers/catalog.dart`）。
- 底层数据：`seedAlternatives`（`seed_data.dart`：Photoshop / Notion / 百度网盘 / 收费录屏 4 条映射），`repos` 引用 `seedRepos`；匹配纯函数 `alternativesFor(...)`（`lib/core/utils/ranking.dart`）。

### 验收要点

- 映射卡片展示付费名、emoji、替代仓库、理由、价格提示（`priceHint`）。
- 搜索匹配同时支持付费名包含与关键词反包含；无结果时有空态而非空白页。
