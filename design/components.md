# 组件清单与规格（Flutter 口径）

所有组件位于 `apps/app/lib/core/widgets/`，样式只取 `app/theme/tokens.dart` 的 token；页面在 `lib/features/<domain>/presentation/` 下组装，不重复实现基础控件。

## 1. 基础组件（`app_shell.dart`）

| 组件 | 关键参数 | 说明与状态 |
|---|---|---|
| `GradientBackground` | `colors`（默认 `AppColors.bgGradient`）、`child` | 页面底色渐变容器；欢迎页 / 授权页分别传 `welcomeGradient` / `authGradient`。 |
| `GlassCard` | `child`、`padding`（默认 `AppSpacing.lg`）、`margin`、`radius`（默认 `AppRadius.xl`）、`color`、`border`、`onTap`、`shadow`、`clipBehavior` | 白色 92% 不透明大圆角卡片，带 0.8 白描边与 `AppShadows.card`；`onTap` 非空时包 `InkWell` 按压反馈。 |
| `Pill` | `label`、`selected`、`onTap`、`emoji`、`icon`、`colors`（自定义渐变底）、`foreground`、`padding`、`fontSize`、`border` | 胶囊选择器：选中墨色实底白字，未选白底墨字带 `line` 描边；可带 emoji / 图标；`colors` 非空时走渐变。用于频道、分段、Tab。 |
| `TagPill` | `label`、`onTap`、`tone`（`TagTone.neutral / brand / info / success / purple / dark`）、`fontSize` | 小标签（`#AI` 等）；tone 决定浅底 + 前景色组合；`TagTone` 枚举同文件导出。 |
| `SectionHeader` | `title`、`subtitle`、`trailing`、`padding` | 区块标题行：左标题（`h3`）+ 可选副标题（`small`）+ 右侧操作区。 |
| `PrimaryButton` | `label`、`onTap`、`icon`、`emoji`、`colors`（默认深墨渐变）、`height`（默认 52）、`enabled`、`loading`、`foreground`、`expand`、`trailing` | 主按钮：渐变底 + 胶囊圆角 + `floating` 阴影；`loading` 显示白色转圈；`enabled && !loading && onTap != null` 否则 45% 透明度禁用。 |
| `AppAvatar` | `text`、`colorIndex`、`size`（默认 36）、`square` | 字母头像：渐变底（`covers[colorIndex % 8]`）+ 首字母白字；`square` 为圆角方块。不依赖外链图片。 |
| `StarBadge` | `text`、`dark`（默认 true） | 封面右上角 Star 胶囊：深色半透明蒙层白字 / 白底琥珀星标。 |
| `AppTopBar` | `title`、`showBack`（默认 true）、`onBack`、`leading`、`trailing`、`centerTitle` | 二级页顶栏：返回圆钮 + 居中 / 左对齐标题 + 右侧操作；返回默认 `Navigator.maybePop()`。 |
| `RoundIconButton` | `icon`、`onTap`、`label`（语义标签必填）、`size`（默认 40）、`background`、`color`、`iconSize` | 通用圆形图标钮（顶栏 / 卡片右上角）；带 `Semantics` 按钮标签。 |
| `EmptyState` | `emoji`、`title`、`description`、`action` | 空态居中：emoji + 加粗标题 + 补充说明 + 可选操作钮。 |
| `PageHeader` | `title`、`subtitle`、`trailing`、`padding` | 页头大标题（`h1`）+ 副标题 + 右侧操作。 |

## 2. 业务组件（`repo_widgets.dart`）

| 组件 | 关键参数 | 说明与状态 |
|---|---|---|
| `CoverArt` | `repo`、`radius`（默认 18）、`emoji`、`badge`、`height` | 渐变封面：`covers[repo.coverIndex % 8]` + 装饰圆圈 + 居中 emoji（内置 `repo.id → emoji` 映射表，兜底 📦）+ 左下角分类 `TagPill`，右上角可挂 `badge`。离线可复现，不依赖外链图。 |
| `RepoCard` | `repo`、`onTap`、`likes`（覆盖 `repo.likes`）、`tagline`（覆盖标题行）、`showGenuine` | 双列瀑布流卡片：`AspectRatio 1.12` 封面（`CoverArt` + `StarBadge`）→ 标题 → AI 说人话两行 → 最多 3 枚标签 → 水军鉴定 + 点赞行。`genuine ≥ 95` 走 success 色，否则 brand 色。 |
| `RepoRankTile` | `ranked`（`RankedRepo`）、`onTap`、`showDelta` | 热榜行：名次（前 3 名品牌橙）+ 48 高小封面 + 作者 / 仓库名 / 说人话 / 标签 + 右侧 Star 与区间涨星（`showDelta` 控制）。 |
| `LanguageBar` | `languages`（`List<LanguageSlice>`）、`height`（默认 4） | 语言占比条：按百分比 flex 分色，颜色取 `AppColors.languageColor`；空列表不渲染。 |
| `DeployBadge` | `level`（`DeployLevel`）、`compact` | 部署门槛徽章：🖱️ 双击可用 / ⌨️ 命令行 / 🐳 Docker / 🔧 自行编译，tone 随级别变化。 |
| `HealthBadge` | `level`（`HealthLevel`） | 存活率徽章：💪 生龙活虎 / 🍵 佛系养老 / 🏥 已进 ICU / 👻 大概率跑路。 |
| `AuthorRow` | `author`、`subtitle`、`trailing`、`avatarSize`（默认 22）、`square` | 作者行：`AppAvatar` + 名称（`label`）+ 可选副标题（`tiny`）+ 右侧操作（关注钮等）。 |
| `StatBlock` | `value`、`label`、`color` | 数字统计小块：大数字 + 小标签，居中排列。 |

## 3. 布局组件（`app_bottom_nav.dart`）

| 组件 | 关键参数 | 说明与状态 |
|---|---|---|
| `AppBottomNav` | `currentIndex`、`onTap`（`ValueChanged<int>`） | 底部悬浮胶囊 Tab，5 项：发现（`explore`）/ 热榜（`fire`）/ 发布（中间圆形加号）/ 许愿池（`auto_awesome`）/ 我的（`person`）。选中项墨色胶囊 + 白字；中间钮品牌渐变 + `brandGlow` 阴影；未选中图标 `inkTertiary`。已挂在 `_ShellScaffold`，**页面自身不要再画底栏**。 |

## 4. 组合约定

- **页面根**：`GradientBackground`（或 `Scaffold(backgroundColor: bgGradient.first, body: GradientBackground(child: SafeArea(...)))`）。
- **Tab 页**（discover / hot / publish / wishlist / me）底部保留约 96px 内边距，避免内容被悬浮底栏遮挡；二级页顶部用 `AppTopBar`。
- **交互写操作**统一走 `appStateProvider`（点赞 / Star / 收藏 / 关注 / 评论 / 笔记 / 许愿 / 组队 / 投票 / 授权），组件不持有可变业务态。
- **语义**：所有可点元素带 `Semantics` / `label`；文本 `maxLines + ellipsis`，不溢出。
- **状态覆盖**：选中 / 未选中见 `Pill` / `AppBottomNav`；空态用 `EmptyState`；加载态为骨架占位（与真实卡片同结构，避免布局跳动）；错误态预留重试入口。
