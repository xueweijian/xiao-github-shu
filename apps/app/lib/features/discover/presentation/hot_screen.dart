import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 热榜（Tab 页）：总榜 / 1/3/7 天 / 黑马榜 / 开源斗兽场分段。
class HotScreen extends ConsumerStatefulWidget {
  const HotScreen({super.key});

  @override
  ConsumerState<HotScreen> createState() => _HotScreenState();
}

class _HotScreenState extends ConsumerState<HotScreen> {
  HotRange _range = HotRange.total;

  @override
  Widget build(BuildContext context) {
    final ranked = ref.watch(hotProvider(_range));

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
                const PageHeader(
                  title: '热榜',
                  subtitle: '按 1/3/7 天涨星排序 · 黑马榜与开源斗兽场',
                ),
                const SizedBox(height: AppSpacing.sm),
                _RangeRow(
                  range: _range,
                  onChanged: (r) {
                    setState(() => _range = r);
                    if (r == HotRange.arena) context.push('/arena');
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                if (ranked.isEmpty)
                  const EmptyState(
                    emoji: '🔥',
                    title: '暂无上榜项目',
                    description: '换个时间段看看',
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ranked.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = ranked[index];
                      return _HotRankTile(
                        ranked: item,
                        onTap: () => context.push('/repo/${item.repo.id}'),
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
class _RangeRow extends StatelessWidget {
  const _RangeRow({required this.range, required this.onChanged});

  final HotRange range;
  final ValueChanged<HotRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final r in HotRange.values)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Pill(
                label: r.label,
                selected: range == r,
                onTap: () => onChanged(r),
              ),
            ),
        ],
      ),
    );
  }
}

class _HotRankTile extends StatelessWidget {
  const _HotRankTile({required this.ranked, required this.onTap});

  final RankedRepo ranked;
  final VoidCallback onTap;

  static const _medals = ['🥇', '🥈', '🥉'];

  @override
  Widget build(BuildContext context) {
    final top3 = ranked.rank <= 3;
    final medal = top3 ? _medals[ranked.rank - 1] : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (medal != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4),
            child: Row(
              children: [
                Text(medal, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  'TOP ${ranked.rank}',
                  style: appText(size: 11, weight: FontWeight.w700, color: AppColors.brandDeep),
                ),
              ],
            ),
          ),
        RepoRankTile(ranked: ranked, onTap: onTap),
      ],
    );
  }
}
