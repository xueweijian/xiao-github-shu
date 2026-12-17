import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/ranking.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 项目详情：封面 + AI 说人话 + 徽章 + 指标 + 入口 + 底栏互动。
class RepoDetailScreen extends ConsumerWidget {
  const RepoDetailScreen({super.key, required this.repoId});

  final String repoId;

  void _share(BuildContext context, String titleZh, String fullName, String summaryZh) {
    try {
      SharePlus.instance.share(ShareParams(text: '「$titleZh」$fullName\n$summaryZh'));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('分享面板暂不可用')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoProvider(repoId));

    if (repo == null) {
      return Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                const AppTopBar(showBack: true),
                Expanded(
                  child: EmptyState(
                    emoji: '📦',
                    title: '仓库不存在',
                    description: '这个仓库可能已被删除，或者还没有被 GitUncle 收录。',
                    action: PrimaryButton(
                      label: '返回',
                      expand: false,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final state = ref.watch(appStateProvider);
    final liked = state.likedIds.contains(repo.id);
    final starred = state.starredIds.contains(repo.id);
    final saved = state.savedIds.contains(repo.id);
    final following = state.followedAuthors.contains(repo.author.login);
    final todayDelta = starDelta(repo.snapshots, 1);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppTopBar(
                title: repo.name,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RoundIconButton(
                      icon: Icons.ios_share_rounded,
                      label: '分享',
                      onTap: () => _share(context, repo.titleZh, repo.fullName, repo.summaryZh),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RoundIconButton(
                      icon: Icons.more_horiz_rounded,
                      label: '更多',
                      onTap: () => ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('更多操作（演示）'))),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
                  children: [
                    CoverArt(
                      repo: repo,
                      height: 200,
                      badge: StarBadge(text: formatCount(repo.stats.stars)),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(repo.titleZh, style: AppTextStyles.h1, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xs),
                    Text(repo.fullName, style: AppTextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.md),
                    AuthorRow(
                      author: repo.author,
                      subtitle: '${repo.author.followers} 位关注者',
                      avatarSize: 36,
                      trailing: Pill(
                        label: following ? '已关注' : '关注',
                        selected: following,
                        onTap: () => ref.read(appStateProvider.notifier).toggleFollowAuthor(repo.author.login),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('💡', style: AppTextStyles.h3),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(child: Text('AI 帮你说人话（TL;DR）', style: AppTextStyles.h3)),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(repo.summaryZh, style: AppTextStyles.body, maxLines: 6, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        DeployBadge(level: repo.deployLevel),
                        HealthBadge(level: repo.health),
                        TagPill(
                          label: '水军鉴定：${repo.genuine}% 真·自来水',
                          tone: repo.genuine >= 95 ? TagTone.success : TagTone.brand,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Semantics(
                      button: true,
                      label: starred ? '取消 Star' : 'Star 仓库',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => ref.read(appStateProvider.notifier).toggleStar(repo.id),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: starred ? AppColors.amber : AppColors.ink,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 20,
                                color: starred ? Colors.white : AppColors.amber,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                starred
                                    ? '★ 已 Star · ${formatCount(repo.stats.stars)}'
                                    : '★ Star · ${formatCount(repo.stats.stars)}',
                                style: AppTextStyles.button.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LanguageBar(languages: repo.languages),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.xs,
                            children: [
                              for (final slice in repo.languages)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppColors.languageColor(slice.language),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      '${slice.language} ${slice.percent.toStringAsFixed(0)}%',
                                      style: AppTextStyles.tiny,
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            repo.license == null ? '未声明开源协议' : '协议：${repo.license}',
                            style: AppTextStyles.tiny,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final tag in repo.tags)
                          TagPill(
                            label: formatTag(tag),
                            onTap: () => context.push('/search?q=${Uri.encodeComponent(tag)}'),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GlassCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          StatBlock(value: formatCount(repo.stats.stars), label: 'Star'),
                          StatBlock(value: formatCount(repo.stats.forks), label: 'Forks'),
                          StatBlock(value: formatCount(repo.stats.contributors), label: '贡献者'),
                          StatBlock(
                            value: formatCount(todayDelta),
                            label: '今日涨星',
                            color: AppColors.brand,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _EntryButton(
                      emoji: '🤖',
                      label: 'AI 伴读源码',
                      subtitle: '逐段解释代码，标出坑点',
                      onTap: () => context.push('/repo/${repo.id}/code'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _EntryButton(
                      emoji: '📦',
                      label: '傻瓜式下载 / 部署',
                      subtitle: '按你的设备挑唯一正确的安装包',
                      onTap: () => context.push('/repo/${repo.id}/download'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _EntryButton(
                      emoji: '🩺',
                      label: '项目体检',
                      subtitle: '存活率、协议风险、维护活跃度',
                      onTap: () => context.push('/repo/${repo.id}/health'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _EntryButton(
                      emoji: '💬',
                      label: '源码 · 笔记 · 讨论',
                      subtitle: '源码入口、私密笔记与社区讨论',
                      onTap: () => context.push('/repo/${repo.id}/source'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _DetailActionBar(
        repo: repo,
        liked: liked,
        starred: starred,
        saved: saved,
        onLike: () => ref.read(appStateProvider.notifier).toggleLike(repo.id),
        onStar: () => ref.read(appStateProvider.notifier).toggleStar(repo.id),
        onSave: () => ref.read(appStateProvider.notifier).toggleSave(repo.id),
        onComment: () => context.push('/repo/${repo.id}/source'),
        onShare: () => _share(context, repo.titleZh, repo.fullName, repo.summaryZh),
      ),
    );
  }
}

class _EntryButton extends StatelessWidget {
  const _EntryButton({required this.emoji, required this.label, required this.subtitle, required this.onTap});

  final String emoji;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GlassCard(
        onTap: onTap,
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.tiny, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary),
          ],
        ),
      ),
    );
  }
}

class _DetailActionBar extends StatelessWidget {
  const _DetailActionBar({
    required this.repo,
    required this.liked,
    required this.starred,
    required this.saved,
    required this.onLike,
    required this.onStar,
    required this.onSave,
    required this.onComment,
    required this.onShare,
  });

  final Repo repo;
  final bool liked;
  final bool starred;
  final bool saved;
  final VoidCallback onLike;
  final VoidCallback onStar;
  final VoidCallback onSave;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final likes = repo.likes + (liked ? 1 : 0);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onComment,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, size: 18, color: AppColors.inkTertiary),
                      const SizedBox(width: AppSpacing.sm),
                      Text('说点什么…', style: AppTextStyles.small),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _ActionBarItem(
              icon: Icons.favorite_rounded,
              label: formatCount(likes),
              active: liked,
              activeColor: AppColors.brand,
              onTap: onLike,
            ),
            _ActionBarItem(
              icon: Icons.star_rounded,
              label: 'Star',
              active: starred,
              activeColor: AppColors.amber,
              onTap: onStar,
            ),
            _ActionBarItem(
              icon: Icons.bookmark_rounded,
              label: '收藏',
              active: saved,
              activeColor: AppColors.info,
              onTap: onSave,
            ),
            _ActionBarItem(
              icon: Icons.ios_share_rounded,
              label: '分享',
              active: false,
              activeColor: AppColors.ink,
              onTap: onShare,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBarItem extends StatelessWidget {
  const _ActionBarItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: active ? activeColor : AppColors.inkSecondary),
              const SizedBox(height: 2),
              Text(label, style: AppTextStyles.tiny),
            ],
          ),
        ),
      ),
    );
  }
}
