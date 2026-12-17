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

/// 发现（Tab 页）：品牌行 + 搜索入口 + 消息红点，FeedTab / 分类切换，双列瀑布流。
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  FeedTab _tab = FeedTab.discover;
  RepoCategory? _category;
  bool _expandedCategories = false;

  static const List<RepoCategory> _allCategories = RepoCategory.values;
  static const List<RepoCategory> _defaultCategories = [
    RepoCategory.recommend,
    RepoCategory.ai,
    RepoCategory.efficiency,
    RepoCategory.hardware,
    RepoCategory.apple,
    RepoCategory.design,
  ];

  @override
  Widget build(BuildContext context) {
    final likedIds = ref.watch(appStateProvider.select((s) => s.likedIds));
    final repos = ref.watch(feedProvider((tab: _tab, category: _category)));
    final unread = ref.watch(unreadMessageCountProvider);

    final visibleCategories = _expandedCategories ? _allCategories : _defaultCategories;

    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              96,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BrandRow(unread: unread),
                const SizedBox(height: AppSpacing.md),
                _SearchEntry(onTap: () => context.push('/search')),
                const SizedBox(height: AppSpacing.md),
                _FeedTabRow(
                  tab: _tab,
                  onChanged: (t) => setState(() => _tab = t),
                ),
                const SizedBox(height: AppSpacing.sm),
                _CategoryRow(
                  categories: visibleCategories,
                  selected: _category,
                  showMore: !_expandedCategories,
                  onToggleMore: () => setState(() => _expandedCategories = !_expandedCategories),
                  onSelected: (c) => setState(() => _category = _category == c ? null : c),
                ),
                const SizedBox(height: AppSpacing.md),
                const _QuickEntries(),
                const SizedBox(height: AppSpacing.md),
                if (repos.isEmpty)
                  const EmptyState(
                    emoji: '🪹',
                    title: '这个频道还没有内容',
                    description: '换个分类或关注更多博主试试',
                  )
                else
                  MasonryGridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    itemCount: repos.length,
                    itemBuilder: (context, index) {
                      final repo = repos[index];
                      final liked = likedIds.contains(repo.id);
                      final likes = repo.likes + (liked ? 1 : 0);
                      return _DiscoverRepoCard(
                        repo: repo,
                        likes: likes,
                        liked: liked,
                        onTap: () => context.push('/repo/${repo.id}'),
                        onLike: () => ref.read(appStateProvider.notifier).toggleLike(repo.id),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: AppColors.covers[1]),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Text('🐱', style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('小 github 叔', style: AppTextStyles.h3),
              Text('GitUncle · 把 GitHub 做成小红书', style: AppTextStyles.tiny),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: '消息中心',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push('/messages'),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.soft,
                  ),
                  child: const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.ink),
                ),
                if (unread > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.brand,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '搜索开源项目',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.92),
            borderRadius: AppRadius.input,
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '搜开源项目、神仙工具…',
                  style: AppTextStyles.small.copyWith(color: AppColors.inkTertiary),
                ),
              ),
              const Icon(Icons.tune_rounded, size: 18, color: AppColors.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedTabRow extends StatelessWidget {
  const _FeedTabRow({required this.tab, required this.onChanged});

  final FeedTab tab;
  final ValueChanged<FeedTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          for (final t in FeedTab.values)
            Expanded(
              child: Pill(
                label: t.label,
                selected: tab == t,
                onTap: () => onChanged(t),
              ),
            ),
        ],
      ),
    );
  }
}
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categories,
    required this.selected,
    required this.showMore,
    required this.onToggleMore,
    required this.onSelected,
  });

  final List<RepoCategory> categories;
  final RepoCategory? selected;
  final bool showMore;
  final VoidCallback onToggleMore;
  final ValueChanged<RepoCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final c in categories)
          Pill(
            label: c.label,
            emoji: c.emoji,
            selected: selected == c,
            onTap: () => onSelected(c),
          ),
        if (showMore)
          Pill(
            label: '更多',
            icon: Icons.add_rounded,
            selected: false,
            onTap: onToggleMore,
          ),
      ],
    );
  }
}

class _QuickEntries extends StatelessWidget {
  const _QuickEntries();

  @override
  Widget build(BuildContext context) {
    const entries = [
      _QuickEntryData('🎁', '每日盲盒', '/blindbox'),
      _QuickEntryData('⭐', 'Star 宝库', '/star-garden'),
      _QuickEntryData('⚔️', '斗兽场', '/arena'),
      _QuickEntryData('🪙', '许愿池', '/wishlist'),
    ];
    return Row(
      children: [
        for (final e in entries)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
                onTap: () => context.push(e.route),
                child: Column(
                  children: [
                    Text(e.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(height: 4),
                    Text(e.label, style: AppTextStyles.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickEntryData {
  const _QuickEntryData(this.emoji, this.label, this.route);
  final String emoji;
  final String label;
  final String route;
}

class _DiscoverRepoCard extends StatelessWidget {
  const _DiscoverRepoCard({
    required this.repo,
    required this.likes,
    required this.liked,
    required this.onTap,
    required this.onLike,
  });

  final Repo repo;
  final int likes;
  final bool liked;
  final VoidCallback onTap;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RepoCard(repo: repo, likes: likes, onTap: onTap),
        Positioned(
          right: 10,
          bottom: 10,
          width: 56,
          height: 28,
          child: Semantics(
            button: true,
            label: liked ? '取消点赞' : '点赞',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onLike,
              child: Icon(
                Icons.favorite_rounded,
                size: 16,
                color: liked ? AppColors.brand : AppColors.brand.withValues(alpha: 0.55),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
