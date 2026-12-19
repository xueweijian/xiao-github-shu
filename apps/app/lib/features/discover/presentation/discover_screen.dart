import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 发现（Tab 页）：品牌行 + 搜索入口，FeedTab / 分类切换，双列瀑布流。
/// Round-8：首屏让位给卡片 —— 去掉金刚区三宫格，来源提示收敛为极简弱标签。
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});
  @override ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  FeedTab _tab = FeedTab.discover;
  RepoCategory? _category;
  bool _expanded = false;
  static const _default = [RepoCategory.recommend, RepoCategory.ai, RepoCategory.efficiency, RepoCategory.hardware, RepoCategory.apple, RepoCategory.design];

  @override Widget build(BuildContext context) {
    final likedIds = ref.watch(appStateProvider.select((s) => s.likedIds));
    final localRepos = ref.watch(feedProvider((tab: _tab, category: _category)));
    final feed = ref.watch(trendingFeedProvider).value;
    final isRemote = feed != null && feed.isRemote;
    final repos = isRemote ? feed.repos : localRepos;
    final unread = ref.watch(unreadMessageCountProvider);
    final cats = _expanded ? RepoCategory.values : _default;
    final bottomPad = 96 + MediaQuery.paddingOf(context).bottom;

    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, bottomPad), child: col([
              _BrandRow(unread: unread), vgap(AppSpacing.md), GestureDetector(
                behavior: HitTestBehavior.opaque, onTap: () => context.push('/search'), child: Semantics( button: true, label: '搜索开源项目', child: Container( height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.input, border: Border.all(color: AppColors.hairline, width: 0.5)), child: row([
                      const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm), et('搜开源项目、神仙工具…', AppTextStyles.small.copyWith(color: AppColors.inkTertiary)),
                      const Icon(Icons.tune_rounded, size: 18, color: AppColors.inkTertiary), ]), ), ), ), vgap(AppSpacing.md), Container( padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: row([for (final f in FeedTab.values) Expanded(child: Pill(label: f.label, selected: _tab == f, onTap: () => setState(() => _tab = f)))]), ), vgap(AppSpacing.sm), _CategoryRow(
                categories: cats, selected: _category, showMore: !_expanded, onToggleMore: () => setState(() => _expanded = !_expanded),
                onSelected: (c) => setState(() => _category = _category == c ? null : c), ), vgap(AppSpacing.sm), _SourceRow(isRemote: isRemote, error: feed?.error, onRetry: () => ref.invalidate(trendingFeedProvider)), vgap(AppSpacing.md), if (repos.isEmpty) EmptyState(emoji: '🪹', title: '这个频道还没有内容', description: '换个分类或回到推荐看看', action: PrimaryButton(label: '切换为推荐', expand: false, height: 40, onTap: () => setState(() { _tab = FeedTab.discover; _category = null; }))) else MasonryGridView.count( crossAxisCount: 2,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: AppSpacing.md, crossAxisSpacing: AppSpacing.md, itemCount: repos.length, itemBuilder: (_, i) {
                    final repo = repos[i];
                    final liked = likedIds.contains(repo.id);
                    return _DiscoverRepoCard( repo: repo, likes: repo.likes + (liked ? 1 : 0), liked: liked, showGenuine: false, onTap: () => context.push('/repo/${repo.id}'),
                      onLike: () => ref.read(appStateProvider.notifier).toggleLike(repo.id), );
                  }, ), ], align: CrossAxisAlignment.start), ), ), ), );
  }
}
class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.unread});
  final int unread;
  @override Widget build(BuildContext context) => row([ Container( width: 38, height: 38, alignment: Alignment.center,
          decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[1]), borderRadius: BorderRadius.circular(AppRadius.md)), child: const Text('🐱', style: TextStyle(fontSize: 20)),
        ), hgap(AppSpacing.sm), Expanded(child: col([t('小 github 叔', AppTextStyles.h3), t('把 GitHub 做成小红书', AppTextStyles.tiny)], align: CrossAxisAlignment.start)), const Spacer(), Semantics( button: true,
          label: '消息中心', child: GestureDetector( behavior: HitTestBehavior.opaque, onTap: () => context.push('/messages'), child: Stack(alignment: Alignment.center, children: [ Container( width: 40,
                height: 40, decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
                child: const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.ink), ), if (unread > 0)
                const Positioned(right: 6, top: 6, child: SizedBox(width: 10, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: AppColors.brand, shape: BoxShape.circle)))), ]), ), ),
      ]);
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.categories, required this.selected, required this.showMore, required this.onToggleMore, required this.onSelected});
  final List<RepoCategory> categories;
  final RepoCategory? selected;
  final bool showMore;
  final VoidCallback onToggleMore;
  final ValueChanged<RepoCategory> onSelected;

  @override Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (rect) => const LinearGradient(
      begin: Alignment.centerLeft, end: Alignment.centerRight,
      colors: [AppColors.ink, AppColors.ink, Color(0x00000000)],
      stops: [0.0, 0.88, 1.0],
    ).createShader(rect),
    blendMode: BlendMode.dstIn,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row( spacing: AppSpacing.sm, children: [
        for (final c in categories) Pill(label: c.label, emoji: c.emoji, selected: selected == c, onTap: () => onSelected(c)),
        if (showMore) Semantics(button: true, label: '更多分类', child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onToggleMore, child: const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.inkTertiary))),
      ]),
    ),
  );
}

class _DiscoverRepoCard extends StatelessWidget {
  const _DiscoverRepoCard({required this.repo, required this.likes, required this.liked, required this.onTap, required this.onLike, this.showGenuine = true});
  final Repo repo;
  final int likes;
  final bool liked;
  final bool showGenuine;
  final VoidCallback onTap;
  final VoidCallback onLike;
  // Round-8：卡片压成 3 层后底栏只留「语言点 + 简名 + ★」，原右下角悬浮爱心会压住星数 → 移除悬浮爱心，
  // 点赞入口统一收在详情页操作栏（likes/liked/onLike 参数保留兼容）。
  @override Widget build(BuildContext context) => RepoCard(repo: repo, likes: likes, onTap: onTap, showGenuine: showGenuine);
}

/// 来源极简弱提示：远端标「GitHub 实时」；兜底标短中文分类文案 + 重试小按钮，不占整行、不上屏原始异常。
class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.isRemote, required this.error, required this.onRetry});
  final bool isRemote;
  final String? error;
  final VoidCallback onRetry;

  @override Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    TagPill(label: isRemote ? 'GitHub 实时' : (error ?? '离线·本地数据'), tone: isRemote ? TagTone.success : TagTone.neutral, fontSize: 10),
    if (!isRemote) ...[hgap(6), Pill(label: '重试', icon: Icons.refresh_rounded, onTap: onRetry, fontSize: 11, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5))],
  ]);
}
