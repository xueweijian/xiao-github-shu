import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 极客成分鉴定名片：称号 + 成分占比 + 数据统计 + 分享图。
class ArchetypeScreen extends ConsumerWidget {
  const ArchetypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref.watch(archetypeProvider);
    final state = ref.watch(appStateProvider);

    final starTotal = card.stats['Star 收藏'] ?? 0;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
            children: [
              const AppTopBar(title: '极客成分名片'),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: AppColors.covers[5]),
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                  boxShadow: AppShadows.floating,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppAvatar(text: state.userName, colorIndex: 2, size: 52),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(state.userName, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('@${state.userLogin}', style: AppTextStyles.small),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(card.title, style: AppTextStyles.h1, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(card.subtitle, style: AppTextStyles.small),
                    const SizedBox(height: AppSpacing.md),
                    _PercentRow(percent: card.matchedPercent, label: 'AI 炼丹师'),
                    const SizedBox(height: AppSpacing.sm),
                    Text(card.matchedDesc, style: AppTextStyles.small),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final t in card.traits) TagPill(label: t, tone: TagTone.dark, fontSize: 10)],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    StatBlock(value: '$starTotal', label: 'Star 收藏'),
                    StatBlock(value: '${state.followedAuthors.length}', label: '关注博主'),
                    const StatBlock(value: '5', label: '连续打卡'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('成分明细 · ${card.period}', style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.sm),
                    for (final entry in card.stats.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text(entry.key, style: AppTextStyles.small)),
                            Text('${entry.value}', style: AppTextStyles.label),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: '生成分享图',
                icon: Icons.share_rounded,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('分享图已生成，快去分享吧')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PercentRow extends StatelessWidget {
  const _PercentRow({required this.percent, required this.label});

  final int percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TagPill(label: '$percent%', tone: TagTone.dark, fontSize: 11),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.small),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: percent / 100,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
