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
import '../../../core/widgets/ui.dart';

// 项目详情：封面 + AI 说人话 + 徽章 + 指标 + 入口 + 底栏互动。
class RepoDetailScreen extends ConsumerWidget {
  const RepoDetailScreen({super.key, required this.repoId});
  final String repoId;

  void _share(BuildContext context, Repo repo) {
    final text = '「${repo.titleZh}」${repo.fullName}\n${repo.summaryZh}';
    try { SharePlus.instance.share(ShareParams(text: text)); } catch (_) { toast(context, '分享面板暂不可用'); }
  }

  List<String> _tips(Repo repo) {
    final tips = <String>[];
    switch (repo.deployLevel) {
      case DeployLevel.docker: tips.add('需要先装 Docker'); break;
      case DeployLevel.cli: tips.add('需要命令行环境，新手先看 README'); break;
      case DeployLevel.build: tips.add('需自行编译，建议先在本地跑通示例'); break;
      case DeployLevel.doubleClick: tips.add('双击即可运行，部署门槛低'); break;
    }
    final date = DateTime.tryParse(repo.updatedAt);
    if (date != null) {
      final days = DateTime.now().difference(date).inDays;
      if (days > 30) tips.add('最近一次更新在 $days 天前，文档可能滞后');
    }
    if (repo.license == 'GPL-3.0' || repo.license == 'AGPL-3.0') tips.add('协议为 ${repo.license}，二次开发需注意开源传染性');
    if (repo.health == HealthLevel.thriving && tips.length < 3) tips.add('作者近期仍在维护，issue 响应较快');
    return tips.take(3).toList();
  }

  @override Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(repoDetailProvider(repoId));
    final repo = detail.repo;
    if (repo == null) {
      return Scaffold(body: GradientBackground(child: SafeArea(child: Column(children: [ const AppTopBar(showBack: true),
        Expanded(child: EmptyState(emoji: '📦', title: '仓库不存在', description: '这个仓库可能已被删除，或者还没有被 GitUncle 收录。',
          action: PrimaryButton(label: '返回', expand: false, onTap: () => Navigator.of(context).maybePop()))), ]))));
    }
    final state = ref.watch(appStateProvider);
    final liked = state.likedIds.contains(repo.id);
    final starred = state.starredIds.contains(repo.id);
    final saved = state.savedIds.contains(repo.id);
    final following = state.followedAuthors.contains(repo.author.login);
    final todayDelta = starDelta(repo.snapshots, 1);
    final canDemo = repo.quickTry || repo.demoUrl != null;
    final entries = [ ('🤖', 'AI 伴读源码', '逐段解释代码，标出坑点', '/repo/${repo.id}/code'), ('📦', '傻瓜式下载 / 部署', '按你的设备挑唯一正确的安装包', '/repo/${repo.id}/download'),
      ('🩺', '项目体检', '存活率、协议风险、维护活跃度', '/repo/${repo.id}/health'), ('💬', '源码 · 笔记 · 讨论', '源码入口、私密笔记与社区讨论', '/repo/${repo.id}/source'), ];

    return Scaffold( body: GradientBackground(child: SafeArea(child: Column(children: [ AppTopBar(title: repo.name, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          RoundIconButton(icon: Icons.ios_share_rounded, label: '分享', onTap: () => _share(context, repo)), hgap(),
          RoundIconButton(icon: Icons.more_horiz_rounded, label: '更多', onTap: () => toast(context, '更多操作（演示）')), ])), Expanded(child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl), children: [
            CoverArt(repo: repo, height: 200, badge: StarBadge(text: formatCount(repo.stats.stars))), vgap(AppSpacing.sm),
            Center(child: _CoverDots()), vgap(AppSpacing.lg), t(repo.titleZh, AppTextStyles.h1, max: 2), vgap(AppSpacing.xs),
            t(repo.fullName, AppTextStyles.small), vgap(AppSpacing.md), AuthorRow(author: repo.author, subtitle: '${repo.author.followers} 位关注者', avatarSize: 36,
              trailing: Pill(label: following ? '已关注' : '关注', selected: following, onTap: () => ref.read(appStateProvider.notifier).toggleFollowAuthor(repo.author.login))), vgap(AppSpacing.md),
            _DetailSourceRow(isRemote: detail.isRemote, error: detail.error, onRetry: () => ref.invalidate(repoDetailRemoteProvider(repoId))), vgap(AppSpacing.md),
            card([row([Text('💡', style: AppTextStyles.h3), hgap(AppSpacing.xs), et('AI 帮你说人话（TL;DR）', AppTextStyles.h3)]), vgap(), t(repo.summaryZh, AppTextStyles.body, max: 6)]), vgap(AppSpacing.md),
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [ DeployBadge(level: repo.deployLevel), HealthBadge(level: repo.health),
              TagPill(label: '水军鉴定：${repo.genuine}% 真·自来水', tone: repo.genuine >= 95 ? TagTone.success : TagTone.brand), ]), vgap(AppSpacing.md), row([
              Expanded(child: _CtaButton(icon: Icons.star_rounded, label: '${starred ? '★ 已 Star' : '★ Star'} · ${formatCount(repo.stats.stars)}',
                onTap: () => ref.read(appStateProvider.notifier).toggleStar(repo.id))), if (canDemo) ...[hgap(), Expanded(child: _CtaButton(emoji: '⚡', label: '一键体验 Demo', border: true,
                onTap: () => toast(context, 'Demo 已启动（演示环境）')))], ]), vgap(AppSpacing.md), card([ LanguageBar(languages: repo.languages), vgap(),
              Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.xs, children: [ for (final slice in repo.languages) row([
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.languageColor(slice.language), shape: BoxShape.circle)), hgap(AppSpacing.xs),
                  Text('${slice.language} ${slice.percent.toStringAsFixed(0)}%', style: AppTextStyles.tiny), ]), ]), vgap(),
              t(repo.license == null ? '未声明开源协议' : '协议：${repo.license}', AppTextStyles.tiny), ]), vgap(AppSpacing.md), Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
              for (final tag in repo.tags) TagPill(label: formatTag(tag), onTap: () => context.push('/search?q=${Uri.encodeComponent(tag)}')), ]), vgap(AppSpacing.md), card([row([
              StatBlock(value: formatCount(repo.stats.stars), label: 'Star'), StatBlock(value: formatCount(repo.stats.forks), label: 'Forks'),
              StatBlock(value: formatCount(repo.stats.contributors), label: '贡献者'), StatBlock(value: formatCount(todayDelta), label: '今日涨星', color: AppColors.brand),
            ], main: MainAxisAlignment.spaceAround)]), vgap(AppSpacing.md), card([ row([Text('🛡️', style: AppTextStyles.h3), hgap(AppSpacing.xs), et('避坑宝典 / 快速自救指南', AppTextStyles.h3)]), vgap(),
              for (final tip in _tips(repo))
                Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: row([Text('·', style: AppTextStyles.bodyStrong), hgap(AppSpacing.xs), et(tip, AppTextStyles.small)])), ]),
            vgap(AppSpacing.lg), for (final e in entries) ...[_EntryButton(emoji: e.$1, label: e.$2, subtitle: e.$3, onTap: () => context.push(e.$4)), vgap(AppSpacing.sm)], ], )), ]))),
      bottomNavigationBar: _DetailActionBar( repo: repo, liked: liked, starred: starred, saved: saved, onLike: () => ref.read(appStateProvider.notifier).toggleLike(repo.id),
        onStar: () => ref.read(appStateProvider.notifier).toggleStar(repo.id), onSave: () => ref.read(appStateProvider.notifier).toggleSave(repo.id),
        onComment: () => context.push('/repo/${repo.id}/source'), onShare: () => _share(context, repo), ), );
  }
}

/// 封面轮播圆点指示器（无真实多图时演示三页兜底）。
class _CoverDots extends StatelessWidget {
  const _CoverDots();
  @override Widget build(BuildContext context) => Row(key: const ValueKey('cover-dots'), mainAxisSize: MainAxisSize.min, children: [
    for (var i = 0; i < 3; i++) Container(margin: const EdgeInsets.symmetric(horizontal: 3), width: i == 0 ? 18 : 6, height: 6,
      decoration: BoxDecoration(color: i == 0 ? AppColors.ink : AppColors.line, borderRadius: BorderRadius.circular(99))), ]);
}

/// 详情来源行：远端成功标「GitHub 实时」，兜底标「本地种子兜底」；兜底时附失败原因小字与重试按钮。
class _DetailSourceRow extends StatelessWidget {
  const _DetailSourceRow({required this.isRemote, required this.error, required this.onRetry});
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

class _CtaButton extends StatelessWidget {
  const _CtaButton({this.emoji, this.icon, required this.label, required this.onTap, this.border = false});
  final String? emoji;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool border;

  @override Widget build(BuildContext context) {
    final fg = border ? AppColors.ink : Colors.white;
    return Semantics(button: true, label: label, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: Container( height: 52, decoration: BoxDecoration(
          color: border ? AppColors.surface : AppColors.ink, borderRadius: BorderRadius.circular(AppRadius.pill), boxShadow: AppShadows.soft,
          border: border ? Border.all(color: AppColors.line) : null, ), child: row([ if (icon != null) Icon(icon, size: 20, color: border ? AppColors.ink : AppColors.amber),
          if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 16)), hgap(AppSpacing.xs), Text(label, style: AppTextStyles.button.copyWith(color: fg)),
        ], main: MainAxisAlignment.center), )));
  }
}

class _EntryButton extends StatelessWidget {
  const _EntryButton({required this.emoji, required this.label, required this.subtitle, required this.onTap});
  final String emoji;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override Widget build(BuildContext context) {
    return Semantics(button: true, label: label, child: GlassCard(onTap: onTap, child: row([ Text(emoji, style: const TextStyle(fontSize: 22)), hgap(AppSpacing.md),
      col([Text(label, style: AppTextStyles.bodyStrong), vgap(2), t(subtitle, AppTextStyles.tiny)]), const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary), ])));
  }
}

class _DetailActionBar extends StatelessWidget {
  const _DetailActionBar({required this.repo, required this.liked, required this.starred, required this.saved,
    required this.onLike, required this.onStar, required this.onSave, required this.onComment, required this.onShare});
  final Repo repo;
  final bool liked;
  final bool starred;
  final bool saved;
  final VoidCallback onLike;
  final VoidCallback onStar;
  final VoidCallback onSave;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override Widget build(BuildContext context) {
    final likes = repo.likes + (liked ? 1 : 0);
    final items = [ (Icons.favorite_rounded, formatCount(likes), liked, AppColors.brand, onLike), (Icons.star_rounded, 'Star', starred, AppColors.amber, onStar),
      (Icons.bookmark_rounded, '收藏', saved, AppColors.info, onSave), (Icons.ios_share_rounded, '分享', false, AppColors.ink, onShare), ];
    return SafeArea(top: false, child: Container( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
      decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.95), border: Border(top: BorderSide(color: AppColors.line))), child: row([
        Expanded(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onComment, child: Container(height: 44, padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: row([const Icon(Icons.edit_outlined, size: 18, color: AppColors.inkTertiary), hgap(AppSpacing.sm), t('说点什么…', AppTextStyles.small)])))), hgap(AppSpacing.sm),
        for (final it in items) _barItem(it.$1, it.$2, it.$3, it.$4, it.$5), ]), ));
  }
}

Widget _barItem(IconData icon, String label, bool active, Color color, VoidCallback onTap) => Semantics( button: true, label: label, selected: active,
  child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: col([Icon(icon, size: 22, color: active ? color : AppColors.inkSecondary), vgap(2), t(label, AppTextStyles.tiny)], align: CrossAxisAlignment.center))));
