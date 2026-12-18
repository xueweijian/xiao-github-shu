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

/// 发现（Tab 页）：宣传横幅 + 品牌行 + 搜索入口，FeedTab / 分类切换，双列瀑布流。
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});
  @override ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  FeedTab _tab = FeedTab.discover;
  RepoCategory? _category;
  bool _expanded = false;
  static const _default = [RepoCategory.recommend, RepoCategory.ai, RepoCategory.efficiency, RepoCategory.hardware, RepoCategory.apple, RepoCategory.design];
  static const _quick = [('🎁', '每日盲盒', '/blindbox'), ('⭐', 'Star 宝库', '/star-garden'), ('⚔️', '斗兽场', '/arena'), ('🪙', '许愿池', '/wishlist')];
  @override Widget build(BuildContext context) {
    final likedIds = ref.watch(appStateProvider.select((s) => s.likedIds));
    final localRepos = ref.watch(feedProvider((tab: _tab, category: _category)));
    final feed = ref.watch(trendingFeedProvider).value;
    final isRemote = feed != null && feed.isRemote;
    final repos = isRemote ? feed.repos : localRepos;
    final unread = ref.watch(unreadMessageCountProvider);
    final cats = _expanded ? RepoCategory.values : _default;

    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96), child: col([
              Container( height: 64, padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.brandSoft, AppColors.infoSoft]), borderRadius: AppRadius.card), child: col([
                  t('把 GitHub 做成小红书：iOS 2026 苹果设计规范', AppTextStyles.h3, max: 2), vgap(2), t('Designed for Apple Devices · iOS 2026 视觉规范', AppTextStyles.tiny),
                ], align: CrossAxisAlignment.start, main: MainAxisAlignment.center), ), vgap(AppSpacing.md), _BrandRow(unread: unread), vgap(AppSpacing.md), GestureDetector(
                behavior: HitTestBehavior.opaque, onTap: () => context.push('/search'), child: Semantics( button: true, label: '搜索开源项目', child: Container( height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.92), borderRadius: AppRadius.input, border: Border.all(color: AppColors.line)), child: row([
                      const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm), et('搜开源项目、神仙工具…', AppTextStyles.small.copyWith(color: AppColors.inkTertiary)),
                      const Icon(Icons.tune_rounded, size: 18, color: AppColors.inkTertiary), ]), ), ), ), vgap(AppSpacing.md), Container( padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: row([for (final f in FeedTab.values) Expanded(child: Pill(label: f.label, selected: _tab == f, onTap: () => setState(() => _tab = f)))]), ), vgap(AppSpacing.sm), _CategoryRow(
                categories: cats, selected: _category, showMore: !_expanded, onToggleMore: () => setState(() => _expanded = !_expanded),
                onSelected: (c) => setState(() => _category = _category == c ? null : c), ), vgap(AppSpacing.md), row([ for (final e in _quick) Expanded( child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4), child: GlassCard( padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
                        onTap: () => context.push(e.$3), child: col([Text(e.$1, style: const TextStyle(fontSize: 22)), vgap(4), t(e.$2, AppTextStyles.label)], align: CrossAxisAlignment.center), ), ),
                  ), ]), vgap(AppSpacing.md), _SourceRow(isRemote: isRemote, error: feed?.error, onRetry: () => ref.invalidate(trendingFeedProvider)), vgap(AppSpacing.md), if (repos.isEmpty) const EmptyState(emoji: '🪹', title: '这个频道还没有内容', description: '换个分类或关注更多博主试试') else MasonryGridView.count( crossAxisCount: 2,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: AppSpacing.md, crossAxisSpacing: AppSpacing.md, itemCount: repos.length, itemBuilder: (_, i) {
                    final repo = repos[i];
                    final liked = likedIds.contains(repo.id);
                    return _DiscoverRepoCard( repo: repo, likes: repo.likes + (liked ? 1 : 0), liked: liked, onTap: () => context.push('/repo/${repo.id}'),
                      onLike: () => ref.read(appStateProvider.notifier).toggleLike(repo.id), );
                  }, ), ], align: CrossAxisAlignment.start), ), ), ), );
  }
}
class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.unread});
  final int unread;
  @override Widget build(BuildContext context) => row([ Container( width: 38, height: 38, alignment: Alignment.center,
          decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[1]), borderRadius: BorderRadius.circular(AppRadius.md)), child: const Text('🐱', style: TextStyle(fontSize: 20)),
        ), hgap(AppSpacing.sm), col([t('小 github 叔', AppTextStyles.h3), t('GitUncle · 把 GitHub 做成小红书', AppTextStyles.tiny)], align: CrossAxisAlignment.start), const Spacer(), Semantics( button: true,
          label: '消息中心', child: GestureDetector( behavior: HitTestBehavior.opaque, onTap: () => context.push('/messages'), child: Stack(alignment: Alignment.center, children: [ Container( width: 40,
                height: 40, decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.9), shape: BoxShape.circle, boxShadow: AppShadows.soft),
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
  @override Widget build(BuildContext context) => Wrap( spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final c in categories) Pill(label: c.label, emoji: c.emoji, selected: selected == c, onTap: () => onSelected(c)),
          if (showMore) Pill(label: '更多', icon: Icons.add_rounded, selected: false, onTap: onToggleMore), ], );
}

class _DiscoverRepoCard extends StatelessWidget {
  const _DiscoverRepoCard({required this.repo, required this.likes, required this.liked, required this.onTap, required this.onLike});
  final Repo repo;
  final int likes;
  final bool liked;
  final VoidCallback onTap;
  final VoidCallback onLike;
  @override Widget build(BuildContext context) => Stack(children: [ RepoCard(repo: repo, likes: likes, onTap: onTap), Positioned( right: 10, bottom: 10, width: 56, height: 28, child: Semantics(
            button: true, label: liked ? '取消点赞' : '点赞', child: GestureDetector( behavior: HitTestBehavior.opaque, onTap: onLike,
              child: Icon(Icons.favorite_rounded, size: 16, color: liked ? AppColors.brand : AppColors.brand.withValues(alpha: 0.55)), ), ), ), ]);
}

/// 来源提示行：远端成功标「GitHub 实时」，兜底标「本地种子兜底」；兜底时附错误小字与重试按钮。
class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.isRemote, required this.error, required this.onRetry});
  final bool isRemote;
  final String? error;
  final VoidCallback onRetry;

  @override Widget build(BuildContext context) => col([
    row([
      TagPill(label: isRemote ? 'GitHub 实时' : '本地种子兜底', tone: isRemote ? TagTone.success : TagTone.neutral),
      const Spacer(),
      if (error != null) Pill(label: '重试', icon: Icons.refresh_rounded, onTap: onRetry, fontSize: 12),
    ]),
    if (error != null) ...[vgap(4), t(error!, AppTextStyles.tiny, max: 2)],
  ], align: CrossAxisAlignment.start);
}
