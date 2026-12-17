# 11 · 我的 Star 宝库 ｜ 12 · 项目体检（存活率 / 部署门槛 / 指标）

> 来源海报：`design/originals/gituncle-2026/07-star-garden.webp`（左屏 / 右屏）
> 海报标题：专治赛博仓鼠与水军照妖镜 —— AI 自动归类吃灰 Star · 刷星鉴定与开源协议红绿灯

---

## 屏 11 · 我的 Star 宝库（AI 自动归类）

- **屏幕名**：我的 Star 宝库 · 吃灰仓库自动整理
- **Flutter 路由**：`/star-garden`
- **页面类**：`StarGardenScreen`（`apps/app/lib/features/star_garden/presentation/star_garden_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

Star 了几百个项目从不回头看的「赛博仓鼠」：宝库把已 Star 仓库按 AI 分类归档，展示最近更新与 Changelog 省流快报，方便清理吃灰或回捡。

### 布局结构（从上到下）

1. **页头**：搜索钮 + 居中标题「我的 Star 宝库」。
2. **同步横幅**：「✨ 已同步 842 个吃灰仓库，AI 自动归类完成」（数量来自已 Star 仓库数）。
3. **搜索框**：占位「搜模糊记忆：比如那个给照片加水印的工具」。
4. **智能分类文件夹**：2×2 彩色卡片（AI 炼丹神器 186 个 / NAS 自部署 94 个 / 摸鱼效率工具 142 个 / 已进 ICU 停更预警 38 个），每卡含 emoji、标签、子集数。
5. **最近更新 · Changelog 省流快报**：仓库行（标题 + Star + 更新时间）+ 要点 bullet 列表。

### 关键组件与状态

- **分类卡**：渐变底色取 `AppColors.covers`；子集数为该分类下仓库计数；「ICU 预警」卡用警示色系。
- **手动归类**：`AppState.myStarTags`（repoId → 标签）；后续可在仓库详情改归类。
- **空态**：未 Star 任何仓库时 `EmptyState`（去发现页逛逛）；搜索无结果同理。
- **加载态**：预留文件夹骨架；同步状态为演示文案。

### 交互与路由

- 点分类卡 → 过滤展示该分类下已 Star 仓库。
- 点快报 / 仓库行 → `/repo/${repo.id}`（屏 04）。
- 搜索框 → 本地过滤已 Star 仓库（复用 `searchRepos` 逻辑）。

### 种子数据来源

- Provider：`starredReposProvider`、`allReposProvider`（`catalog.dart`）。
- 底层状态：`AppState.starredIds / myStarTags`；仓库数据 `seedRepos`；快照 `Repo.snapshots` 用于更新时间判断。
- 分类标签为页面内演示归纳，真实 AI 归类由 BFF 下发。

### 验收要点

- 子集数与分类内仓库数一致；ICU 分类只纳入停更 / 低活跃仓库。
- 快报按 `updatedAt` 倒序；更新时间走 `formatDate` / `formatRelativeTime`。
- 未登录 / 未同步时给出空态与引导，不展示虚构的他人 Star 数据。

---

## 屏 12 · 项目体检 · 水军照妖镜（存活率 / 部署门槛 / 指标）

- **屏幕名**：项目体检报告 · 含金量 / 增长曲线 / 协议红绿灯
- **Flutter 路由**：`/repo/:id/health`
- **页面类**：`HealthScreen`（`apps/app/lib/features/repo/presentation/health_screen.dart`）
- **层级**：详情页子路由。

### 目标用户场景

入坑前想判断项目靠不靠谱：看 Star 含金量（真·自来水占比）、自然增长曲线、协议与隐私红绿灯、存活率与部署门槛，得到一句体检结论。

### 布局结构（从上到下）

1. **页头**：返回钮 + 标题「项目体检 · 水军照妖镜」+ 分享钮。
2. **Star 含金量卡**：环形仪表（98% 真·自来水）+「官方认证」徽章 + 说明（真实用户占比、无突发刷量异常）。
3. **Star 增长曲线**：近半年自然增长折线（`fl_chart`）+「自然增长，无刷星突刺」标注。
4. **深度安全与合规检测（红绿灯）**：
   - 真假开源鉴定：纯血开源 + 协议 pill（如 MIT 协议 · 放心商用）+ 说明；
   - 隐私安全透视：是否纯本地运行 pill + 说明；
   - 项目存活率：生龙活虎 pill + 最近提交 / Issue 秒回说明。
5. **结论条**：一句话体检 verdict（每周都在更新 / 佛系养老 / 谨慎入坑 / 大概率跑路）。
6. **底部 CTA**：「生成体检报告分享」渐变钮。

### 关键组件与状态

- **体检数据**：`HealthReport`（`healthReportProvider(id)`）；检查项 `HealthCheck.passed` 控制红绿灯色（绿 / 灰）。
- **仪表 / 曲线**：含金量百分比环形图；折线取 `Repo.snapshots`。
- **协议风险**：`licenseRisk`（low / medium / high）映射颜色与文案；`licenseHint` 给出协议人话解释。
- **空态**：仓库不存在时 `EmptyState`。
- **加载态**：预留仪表与曲线骨架。

### 交互与路由

- 分享 CTA → `share_plus` 导出体检报告卡片文案（预留）。
- 点关联仓库信息 → 返回 `/repo/:id`。

### 种子数据来源

- Provider：`healthReportProvider(id)`（`catalog.dart`）。
- 底层数据：`healthReportFor(repo)`（`seed_data.dart` 推导函数），输入 `seedRepos` 的 `health / deployLevel / license / openIssues / hasChinese / category`；输出 `HealthReport`（含 `checks / verdict / ramMb / gpuRequired / licenseRisk`）。

### 验收要点

- 检查项文案与 `HealthCheck.label / detail` 一致；通过项绿色，未通过项中性灰。
- 增长曲线只展示自建快照，不引用星标用户明细。
- 协议解释与 `repo.license` 对应；GPL / AGPL 等传染性协议有明确风险提示。
