import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';

/// 组队求贤广场：项目招募帖 + 申请加入。
class TeamUpScreen extends ConsumerWidget {
  const TeamUpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamUps = ref.watch(teamUpsProvider);
    final joined = ref.watch(appStateProvider.select((s) => s.joinedTeamUpIds));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppTopBar(
                title: '组队求贤',
                trailing: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('求贤帖已提交，审核后上架')),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text('发布', style: AppTextStyles.label),
                  ),
                ),
              ),
              Expanded(
                child: teamUps.isEmpty
                    ? const EmptyState(emoji: '🤝', title: '还没有求贤帖', description: '发布第一条招募，找合伙人一起开源')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                        itemCount: teamUps.length,
                        itemBuilder: (context, index) {
                          final post = teamUps[index];
                          final isJoined = joined.contains(post.id);
                          return _TeamUpCard(
                            post: post,
                            joined: isJoined,
                            onJoin: () => ref.read(appStateProvider.notifier).joinTeamUp(post.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamUpCard extends StatelessWidget {
  const _TeamUpCard({required this.post, required this.joined, required this.onJoin});

  final TeamUpPost post;
  final bool joined;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(post.project, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              TagPill(label: post.role, tone: TagTone.brand, fontSize: 11),
            ],
          ),
          const SizedBox(height: 4),
          Text('发起人：@${post.authorName} · ${post.time}', style: AppTextStyles.tiny),
          const SizedBox(height: AppSpacing.sm),
          Text(post.description, style: AppTextStyles.small),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [for (final t in post.tags) TagPill(label: t, fontSize: 10)],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text('${post.applicants} 人已申请', style: AppTextStyles.tiny),
              const Spacer(),
              if (joined)
                const TagPill(label: '已申请', tone: TagTone.success, fontSize: 11)
              else
                Pill(
                  label: '申请加入',
                  icon: Icons.group_add_rounded,
                  onTap: onJoin,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
