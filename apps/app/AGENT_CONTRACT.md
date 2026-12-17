# Flutter 页面实现契约（subagent 必读）

工程：`/home/user/Doubao/chats/38461028241221122/repo/apps/app`（包名 `gituncle`）
Flutter SDK：每次 Bash 先 `export PATH=/home/user/sdk/flutter/bin:$PATH`（Flutter 3.50.3 / Dart 3.14.3）。
**import 规范**：一律 `import 'package:material_ui/material_ui.dart';`（本版 Flutter 已把 material 迁到 material_ui，`package:flutter/material.dart` 会触发 deprecate 告警，禁止使用）。禁止引入新依赖（pubspec 由 Organizer 独占）。

## 已就绪的核心层（只读，不要改）
- `lib/app/theme/tokens.dart`：`AppColors`（brand/brandSoft/brandDeep/flame/amber/success/danger/info/purple/ink/inkSecondary/inkTertiary/surface/surfaceMuted/surfaceSunken/line/lineStrong/overlay/scrim/bgGradient/welcomeGradient/authGradient/covers 8 组渐变/languageColor）、`AppSpacing`(xs4 sm8 md12 lg16 xl20 xxl24 xxxl32 page16)、`AppRadius`(sm10 md14 lg18 xl22 xxl28 pill999 + card/chip/input)、`AppShadows`(card/soft/floating/brandGlow)、`AppTextStyles`(hero30 h1 24 h2 20 h3 17 title15 body14 bodyStrong small12 tiny11 micro10 label13 button15)、`appText(size,weight,color)`、`buildAppTheme()`。
- `lib/core/models/models.dart`：全套领域模型（`Repo / RepoStats / LanguageSlice / StarSnapshot / Author / Comment / PrivateNote / FollowedBlogger / ActivityMessage / WishItem / TeamUpPost / AwesomeCollection / ArenaBattle / AlternativeMapping / HardwareScene / DownloadAsset / DeviceProfile / CodeFile / CodeExplanation / VisualizationShowcase / ArchetypeCard / HealthReport / HealthCheck / RankedRepo`），枚举 `RepoCategory(推荐✨/AI说人话🤖/效率工具⚡/垃圾佬·NAS📦/苹果生态🍎/设计🎨/影音🎬/整活🎮)、FeedTab(follow/discover/latest)、HotRange(total/day1/day3/day7/darkHorse/arena)、DeployLevel、HealthLevel、MessageKind、VisualizationKind`。**先 Read 这个文件再写页面。**
- `lib/core/data/seed_data.dart`：全部种子数据（`seedRepos` 18 个、`seedComments`、`seedNotes`、`seedBloggers`、`seedMessages`、`seedWishes`、`seedTeamUps`、`seedCollections`、`seedBattles`、`seedAlternatives`、`seedHardwareScenes`、`seedDownloads`、`seedDevice`、`seedCodeFiles`、`seedVisualizations`、`seedArchetype`、`healthReportFor(repo)`、`kDownloadRepo`）。
- `lib/core/utils/format.dart`：`formatCount / formatDelta / formatDate / formatRelativeTime / truncateMiddle / formatTag / formatPercent / formatVotes`。
- `lib/core/utils/ranking.dart`：`buildRanking / filterFeed / searchRepos / alternativesFor / starVelocity`。
- `lib/core/providers/app_state.dart`：`appStateProvider`（`AppState`：likedIds/starredIds/savedIds/followedAuthors/notes/comments/wishes/supportedWishIds/teamUps/published/joinedTeamUpIds/readMessageIds/myStarTags/votedBattle/githubConnected/onboardingSeen/userLogin/userName + `commentsFor(repoId)`）；`AppController`：`toggleLike / toggleStar / toggleSave / toggleFollowAuthor / connectGithub / disconnectGithub / markOnboardingSeen / setMyStarTag / addComment(repoId, text, {replyToId}) / toggleCommentLike / saveNote({id, repoId, title, content, tags}) → PrivateNote / deleteNote / togglePinNote / addWish / supportWish / joinTeamUp / markMessageRead / voteBattle(battleId,'left'|'right') / publishRepo({owner,name,titleZh,summaryZh,tags}) → Repo`。
- `lib/core/providers/catalog.dart`：`allReposProvider / feedProvider(({FeedTab tab, RepoCategory? category})) / hotProvider(HotRange) / repoProvider(id) / repoCommentsProvider(id) / notesProvider / noteForRepoProvider(id) / bloggersProvider / messagesProvider / unreadMessageCountProvider / wishesProvider / teamUpsProvider / battlesProvider / searchProvider(q) / alternativesProvider(q) / alternativesCatalogProvider / starredReposProvider / savedReposProvider / likedReposProvider / healthReportProvider(id) / collectionsProvider / collectionProvider(id) / hardwareScenesProvider / downloadsProvider(repoId) / codeFilesProvider(repoId) / visualizationsProvider / archetypeProvider / deviceProfileProvider / blindboxProvider`。
- `lib/core/widgets/app_shell.dart`：`GradientBackground(colors,child)`、`GlassCard(child,padding,margin,radius,color,onTap,shadow)`、`Pill(label,selected,onTap,emoji,icon,colors,foreground,padding,fontSize)`、`TagPill(label,onTap,tone: TagTone.neutral|brand|info|success|purple|dark)`、`SectionHeader(title,subtitle,trailing)`、`PrimaryButton(label,onTap,icon,emoji,colors,height,enabled,loading,expand)`、`AppAvatar(text,colorIndex,size,square)`、`StarBadge(text)`、`AppTopBar(title,showBack,onBack,leading,trailing)`、`RoundIconButton(icon,onTap,label)`、`EmptyState(emoji,title,description,action)`、`PageHeader(title,subtitle,trailing)`。
- `lib/core/widgets/repo_widgets.dart`：`CoverArt(repo,radius,emoji,badge,height)`、`RepoCard(repo,onTap,likes,tagline,showGenuine)`、`RepoRankTile(ranked,onTap,showDelta)`、`LanguageBar(languages)`、`DeployBadge(level)`、`HealthBadge(level)`、`AuthorRow(author,subtitle,trailing)`、`StatBlock(value,label)`。
- `lib/core/widgets/app_bottom_nav.dart`：`AppBottomNav`（已挂在 Shell，页面自身不要再画底栏）。
- `lib/app/router.dart`：**Organizer 独占，任何人不得修改**。页面里跳转用 `context.push('/repo/id')` / `context.go('/hot')` 等（`package:go_router/go_router.dart`）。

## 页面规则
1. **只改自己名下的文件**（见各自任务）。不要动 core/、router.dart、app.dart、main.dart、pubspec.yaml、其他 feature 目录。
2. 页面根：`GradientBackground`（或 `Scaffold(backgroundColor: AppColors.bgGradient.first, body: GradientBackground(child: SafeArea(...)))`）；Tab 页（discover/hot/publish/wishlist/me）底部要留 `EdgeInsets.only(bottom: 96)` 给悬浮底栏；二级页顶部用 `AppTopBar`。
3. 颜色/字号/圆角一律走 `AppColors/AppTextStyles/AppRadius/…`，不写裸色值（确需局部渐变的用 `AppColors.covers`）。
4. 图标用 Material 图标（Icons.*），emoji 直接作为 Text。
5. 交互必须真实可用（点进详情、切 tab、点赞/收藏/星标/评论/保存写入 `appStateProvider`），不要死按钮。
6. 每个可点元素带 `Semantics`/`Tooltip` 语义标签；文本不要溢出（maxLines+ellipsis）。
7. 每页至少 1 个 widget 测试（`test/features/<你的目录>/…_test.dart`），用 `await tester.pumpWidget(ProviderScope(child: MaterialApp(home: XxxScreen(...))))`（如页面用 `context.push`，可包 `MaterialApp.router` 或只测不跳转路径）。测试文件只能写自己目录下的。
8. 完成后必须运行并把真实结果贴回：`flutter analyze lib/features/<你的目录> test/features/<你的目录>` 与 `flutter test test/features/<你的目录>`。**没跑过不许说通过。**
9. 视觉参考：`/home/user/Doubao/chats/38461028241221122/repo/design/originals/gituncle-2026/*.webp`（可直接 Read 看图）。尽量贴近：粉彩渐变底、白色大圆角卡片、墨色选中胶囊、橙红强调色。
10. 不要执行 git 命令；不要 `flutter pub add`。
