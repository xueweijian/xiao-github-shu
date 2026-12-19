import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

// 项目详情：封面 + AI 说人话 + 指标 + 入口 + 底栏互动。
class RepoDetailScreen extends ConsumerWidget {
  const RepoDetailScreen({super.key, required this.repoId});
  final String repoId;

  void _share(BuildContext context, Repo repo) {
    final text = '「${repo.titleZh}」${repo.fullName}\n${repo.summaryZh}';
    try {
      SharePlus.instance.share(ShareParams(text: text, subject: repo.name));
    } catch (_) {
      // 分享面板不可用时回退到复制文案，避免静默失败。
      Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) toast(context, '已复制分享文案');
    }
  }

  Future<void> _openExternal(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      if (context.mounted) toast(context, '无法打开外部链接');
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) toast(context, '无法打开外部链接');
  }

  void _openMore(BuildContext context, Repo repo) {
    final cloneCmd = 'git clone https://github.com/${repo.fullName}.git';
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: col([
          _MoreRow(
            icon: Icons.open_in_new_rounded,
            label: '在 GitHub 打开',
            onTap: () {
              Navigator.pop(sheetCtx);
              _openExternal(context, 'https://github.com/${repo.fullName}');
            },
          ),
          _MoreRow(
            icon: Icons.copy_rounded,
            label: '复制安装命令',
            onTap: () {
              Clipboard.setData(ClipboardData(text: cloneCmd));
              Navigator.pop(sheetCtx);
              if (context.mounted) toast(context, '已复制安装命令');
            },
          ),
          _MoreRow(
            icon: Icons.tag_rounded,
            label: '查看官方 Release',
            onTap: () {
              Navigator.pop(sheetCtx);
              _openExternal(context, 'https://github.com/${repo.fullName}/releases');
            },
          ),
        ], align: CrossAxisAlignment.start),
      ),
    );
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
    final logged = state.isLoggedIn;
    final canDemo = repo.quickTry || repo.demoUrl != null;

    void requireLogin(String msg) {
      if (!logged) {
        toast(context, msg);
        context.push('/settings');
      }
    }

    void onStar() {
      if (!logged) { requireLogin('登录后可 Star 项目'); return; }
      ref.read(appStateProvider.notifier).toggleStar(repo.id);
    }

    void onFollow() {
      if (!logged) { requireLogin('登录后可关注作者'); return; }
      ref.read(appStateProvider.notifier).toggleFollowAuthor(repo.author.login);
    }

    final entries = [ ('🤖', 'AI 伴读源码', '逐段解释代码，标出坑点', '/repo/${repo.id}/code'), ('📦', '傻瓜式下载 / 部署', '按你的设备挑唯一正确的安装包', '/repo/${repo.id}/download'),
      ('🩺', '项目体检', '存活率、协议风险、维护活跃度', '/repo/${repo.id}/health'), ('💬', '源码 · 笔记 · 讨论', '源码入口、私密笔记与社区讨论', '/repo/${repo.id}/source'), ];

    final title = _splitTitle(repo.titleZh);

    return Scaffold( body: GradientBackground(child: SafeArea(child: Column(children: [ AppTopBar(title: repo.name, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          RoundIconButton(icon: Icons.ios_share_rounded, label: '分享', onTap: () => _share(context, repo)), hgap(),
          RoundIconButton(icon: Icons.more_horiz_rounded, label: '更多', onTap: () => _openMore(context, repo)), ])), Expanded(child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, MediaQuery.paddingOf(context).bottom + 96), children: [
            CoverArt(repo: repo, height: 200, badge: StarBadge(text: formatCount(repo.stats.stars))), vgap(AppSpacing.lg),
            t(title.main, AppTextStyles.h1, max: 1),
            if (title.sub.isNotEmpty) t(title.sub, AppTextStyles.body, max: null),
            vgap(AppSpacing.xs),
            t(repo.fullName, AppTextStyles.small), vgap(AppSpacing.md), AuthorRow(author: repo.author, subtitle: '${repo.author.followers} 位关注者', avatarSize: 36,
              trailing: Pill(label: following ? '已关注' : '关注', selected: following, onTap: onFollow)), vgap(AppSpacing.md),
            _DetailSourceRow(isRemote: detail.isRemote, error: detail.error, onRetry: () => ref.invalidate(repoDetailRemoteProvider(repoId))), vgap(AppSpacing.md),
            card([row([Text('💡', style: AppTextStyles.h3), hgap(AppSpacing.xs), et('AI 帮你说人话（TL;DR）', AppTextStyles.h3)]), vgap(), t(repo.summaryZh, AppTextStyles.body, max: 6)]), vgap(AppSpacing.md),
            _MetricGrid(repo: repo), vgap(AppSpacing.md),
            row([
              Expanded(child: _CtaButton(icon: Icons.star_rounded, label: '${starred ? '★ 已 Star' : '★ Star'} · ${formatCount(repo.stats.stars)}', onTap: onStar)),
              if (canDemo) ...[hgap(), Expanded(child: _CtaButton(emoji: repo.demoUrl != null ? '⚡' : '🔗', label: repo.demoUrl != null ? '一键体验 Demo' : '打开 GitHub 仓库', border: true,
                onTap: () => _openExternal(context, repo.demoUrl ?? 'https://github.com/${repo.fullName}')))], ]), vgap(AppSpacing.md), card([ LanguageBar(languages: repo.languages), vgap(),
              Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.xs, children: [ for (final slice in repo.languages) row([
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.languageColor(slice.language), shape: BoxShape.circle)), hgap(AppSpacing.xs),
                  Text('${slice.language} ${slice.percent.toStringAsFixed(0)}%', style: AppTextStyles.tiny), ]), ]), vgap(),
              t(repo.license == null ? '未声明开源协议' : '协议：${repo.license}', AppTextStyles.tiny), ]), vgap(AppSpacing.md), Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
              for (final tag in repo.tags) TagPill(label: formatTag(tag), onTap: () => context.push('/search?q=${Uri.encodeComponent(tag)}')), ]), vgap(AppSpacing.md), card([ row([Text('🛡️', style: AppTextStyles.h3), hgap(AppSpacing.xs), et('避坑宝典 / 快速自救指南', AppTextStyles.h3)]), vgap(),
              for (final tip in _tips(repo))
                Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: row([Text('·', style: AppTextStyles.bodyStrong), hgap(AppSpacing.xs), et(tip, AppTextStyles.small)])), ]),
            vgap(AppSpacing.lg), for (final e in entries) ...[_EntryButton(emoji: e.$1, label: e.$2, subtitle: e.$3, onTap: () => context.push(e.$4)), vgap(AppSpacing.sm)], ], )), ]))),
      bottomNavigationBar: _DetailActionBar( repo: repo, liked: liked, starred: starred, saved: saved, onLike: () => ref.read(appStateProvider.notifier).toggleLike(repo.id),
        onStar: onStar, onSave: () => ref.read(appStateProvider.notifier).toggleSave(repo.id),
        onComment: () => context.push('/repo/${repo.id}/source'), onShare: () => _share(context, repo), ), );
  }

  ({String main, String sub}) _splitTitle(String titleZh) {
    final idx = titleZh.indexOf(' - ');
    if (idx < 0) return (main: titleZh, sub: '');
    return (main: titleZh.substring(0, idx).trim(), sub: titleZh.substring(idx + 3).trim());
  }
}

/// 2×2 哑光指标小卡：部署门槛 / 活跃度 / 开源协议 / 社区口碑。
class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.repo});
  final Repo repo;

  @override Widget build(BuildContext context) => card([
    Row(children: [
      Expanded(child: _Metric(icon: Icons.door_front_door_rounded, label: '部署门槛', value: repo.deployLevel.label)),
      Expanded(child: _Metric(icon: Icons.trending_up_rounded, label: '活跃度', value: repo.health.label)),
    ]),
    Row(children: [
      Expanded(child: _Metric(icon: Icons.balance_rounded, label: '开源协议', value: repo.license ?? '未声明')),
      Expanded(child: _Metric(icon: Icons.people_alt_rounded, label: '社区口碑', value: '${repo.genuine}% 真')),
    ]),
  ]);
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.title.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line, width: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: col([
        Icon(icon, size: 16, color: AppColors.inkSecondary),
        vgap(6),
        t(label, AppTextStyles.tiny),
        t(value, valueStyle, max: 1),
      ], align: CrossAxisAlignment.start),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override Widget build(BuildContext context) => Semantics(button: true, label: label, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap,
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md), child: row([
      Icon(icon, size: 20, color: AppColors.inkSecondary), hgap(AppSpacing.md), et(label, AppTextStyles.bodyStrong),
    ]))));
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
    return Semantics(button: true, label: label, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap,
      child: GlassCard(child: row([ Text(emoji, style: const TextStyle(fontSize: 22)), hgap(AppSpacing.md),
      col([Text(label, style: AppTextStyles.bodyStrong), vgap(2), t(subtitle, AppTextStyles.tiny)]), const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary), ]))));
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
    final starLabel = starred ? '已 Star' : 'Star';
    final items = [ (Icons.favorite_rounded, formatCount(likes), liked, AppColors.brand, onLike), (Icons.star_rounded, starLabel, starred, AppColors.amber, onStar),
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
