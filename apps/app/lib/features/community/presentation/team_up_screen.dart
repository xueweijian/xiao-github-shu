import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 组队求贤广场：悬赏 Issue 卡 + 项目招募帖 + 申请加入。
class TeamUpScreen extends ConsumerWidget {
  const TeamUpScreen({super.key});

  @override Widget build(BuildContext context, WidgetRef ref) {
    final teamUps = ref.watch(teamUpsProvider);
    final joined = ref.watch(appStateProvider.select((s) => s.joinedTeamUpIds));
    return SubPage( title: '组队求贤', scroll: true,
      trailing: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => toast(context, '求贤帖已提交，审核后上架'), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm), child: Text('发布', style: AppTextStyles.label))),
      body: col([ _BountyCard(onTap: () => toast(context, '已打开 Issue（演示）')), vgap(AppSpacing.sm), if (teamUps.isEmpty) const EmptyState(emoji: '🤝', title: '还没有求贤帖', description: '发布第一条招募，找合伙人一起开源')
        else for (final post in teamUps) _Card(post: post, joined: joined.contains(post.id), onJoin: () => ref.read(appStateProvider.notifier).joinTeamUp(post.id)), ]), );
  }
}

class _BountyCard extends StatelessWidget {
  const _BountyCard({required this.onTap});
  final VoidCallback onTap;

  @override Widget build(BuildContext context) => card([
        row([emojiTile('💰'), hgap(AppSpacing.md), fill(col([t('悬赏 Issue：修复 FFmpeg 跨平台打包乱码', AppTextStyles.title, max: 2), vgap(2), t('#C++  #FFmpeg  #音视频', AppTextStyles.tiny)]))]),
        vgap(AppSpacing.sm), t('悬赏赏金 ¥200 · 难点：Windows 编码兼容 · 已有 2 人申请接单', AppTextStyles.small), vgap(AppSpacing.md),
        row([const Spacer(), Pill(label: '查看 Issue', icon: Icons.chevron_right_rounded, onTap: onTap)]), ]);
}

class _Card extends StatelessWidget {
  const _Card({required this.post, required this.joined, required this.onJoin});
  final TeamUpPost post;
  final bool joined;
  final VoidCallback onJoin;

  @override Widget build(BuildContext context) => GlassCard( margin: const EdgeInsets.only(bottom: AppSpacing.sm), child: col([
          row([fill(t(post.project, AppTextStyles.title, max: 1)), TagPill(label: post.role, tone: TagTone.brand, fontSize: 11)]),
          vgap(4), t('发起人：@${post.authorName} · ${post.time}', AppTextStyles.tiny), vgap(AppSpacing.sm), t(post.description, AppTextStyles.small),
          vgap(AppSpacing.sm), Wrap(spacing: 4, runSpacing: 4, children: [for (final tag in post.tags) TagPill(label: tag, fontSize: 10)]), vgap(AppSpacing.md),
          row([t('${post.applicants} 人已申请', AppTextStyles.tiny), const Spacer(), joined ? const TagPill(label: '已申请', tone: TagTone.success, fontSize: 11) : Pill(label: '申请加入', icon: Icons.group_add_rounded, onTap: onJoin)]),
        ]), );
}
