import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/models/models.dart';

/// 我的主页：个人档案 + 贡献热格 + 快捷入口 + 赞过/收藏。
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const List<({String emoji, String label, String route})> _entries = [
    (emoji: '📝', label: '私密笔记', route: '/notes'),
    (emoji: '⭐', label: 'Star 宝库', route: '/star-garden'),
    (emoji: '📦', label: '下载中心', route: '/hardware'),
    (emoji: '🏆', label: '开源斗兽场', route: '/arena'),
    (emoji: '🔍', label: '平替搜索', route: '/alternatives'),
    (emoji: '🎁', label: '每日盲盒', route: '/blindbox'),
    (emoji: '🪪', label: '成分名片', route: '/archetype'),
    (emoji: '✔️', label: '宝藏博主', route: '/bloggers'),
    (emoji: '💬', label: '消息', route: '/messages'),
    (emoji: '🤝', label: '组队求贤', route: '/team-up'),
    (emoji: '🖥️', label: '可视化', route: '/visualizations'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final starred = ref.watch(starredReposProvider);
    final saved = ref.watch(savedReposProvider);
    final liked = ref.watch(likedReposProvider);
    final notes = ref.watch(notesProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(state: state),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      StatBlock(value: '${starred.length}', label: 'Star'),
                      StatBlock(value: '${state.followedAuthors.length}', label: '关注博主'),
                      StatBlock(value: '${notes.length}', label: '笔记'),
                      const StatBlock(value: '12', label: '连击天数'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const _ContributionCard(),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.95,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    children: [
                      for (final entry in _entries)
                        _EntryCell(entry: entry, onTap: () => context.push(entry.route)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: '我赞过的', subtitle: liked.isEmpty ? '还没有点赞记录' : '${liked.length} 个项目'),
                const SizedBox(height: AppSpacing.sm),
                _RepoRail(repos: liked, emptyHint: '去发现页点个赞吧'),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: '我收藏的', subtitle: saved.isEmpty ? '还没有收藏项目' : '${saved.length} 个项目'),
                const SizedBox(height: AppSpacing.sm),
                _RepoRail(repos: saved, emptyHint: '收藏过的仓库会出现在这里'),
                const SizedBox(height: AppSpacing.xxl),
                Center(
                  child: Text('GitUncle v0.1.0 · Flutter', style: AppTextStyles.tiny),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final login = state.userLogin.isEmpty ? 'geek_user' : state.userLogin;
    return Row(
      children: [
        AppAvatar(text: state.userName, size: 64, colorIndex: 2),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.userName, style: AppTextStyles.h1, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('@$login', style: AppTextStyles.small),
            ],
          ),
        ),
        if (!state.githubConnected)
          Pill(
            label: '连接 GitHub',
            emoji: '🔗',
            onTap: () => context.push('/auth/github'),
          ),
      ],
    );
  }
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard();

  Color _heat(int index) {
    final v = (index * 37 + (index ~/ 7) * 13) % 10;
    if (v < 3) return AppColors.success.withValues(alpha: 0.12);
    return AppColors.success.withValues(alpha: 0.25 + 0.6 * v / 10);
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🐙 连续提交 12 天 · 叔的赛博猫饱食度 100%', style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (var i = 0; i < 35; i++)
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: _heat(i), borderRadius: BorderRadius.circular(6)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('本月贡献 142 commits · 击败 94% 同级开发者', style: AppTextStyles.tiny),
        ],
      ),
    );
  }
}

class _EntryCell extends StatelessWidget {
  const _EntryCell({required this.entry, required this.onTap});

  final ({String emoji, String label, String route}) entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: entry.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Text(entry.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 6),
            Text(entry.label, style: AppTextStyles.tiny, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _RepoRail extends StatelessWidget {
  const _RepoRail({required this.repos, required this.emptyHint});

  final List<Repo> repos;
  final String emptyHint;

  @override
  Widget build(BuildContext context) {
    if (repos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(emptyHint, style: AppTextStyles.small),
      );
    }
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: repos.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final repo = repos[index];
          return SizedBox(
            width: 150,
            child: GlassCard(
              padding: const EdgeInsets.all(10),
              onTap: () => context.push('/repo/${repo.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CoverArt(repo: repo, radius: 12, height: 72),
                  const SizedBox(height: 8),
                  Text(repo.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.title),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 13, color: AppColors.amber),
                      const SizedBox(width: 3),
                      Text('${repo.stats.stars}', style: AppTextStyles.tiny),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
