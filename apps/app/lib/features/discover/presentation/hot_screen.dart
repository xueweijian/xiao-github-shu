import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/ranking.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 热榜（Tab 页）：总榜 / 1/3/7 天 / 黑马榜 / 开源斗兽场，前三名奖牌高亮。
class HotScreen extends ConsumerStatefulWidget {
  const HotScreen({super.key});
  @override ConsumerState<HotScreen> createState() => _HotScreenState();
}

class _HotScreenState extends ConsumerState<HotScreen> {
  HotRange _range = HotRange.total;

  @override Widget build(BuildContext context) {
    final ranked = buildRanking(ref.watch(hotReposProvider), _range);
    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96), child: col([
              PageHeader(title: '热榜', subtitle: '按 1/3/7 天涨星排序 · 黑马榜与开源斗兽场', trailing: RoundIconButton(icon: Icons.search_rounded, label: '搜索热榜', onTap: () => context.push('/search'))),
              vgap(AppSpacing.sm), SingleChildScrollView( scrollDirection: Axis.horizontal, child: row([ for (final r in HotRange.values)
                    Padding(padding: const EdgeInsets.only(right: AppSpacing.sm), child: Pill(label: r.label, selected: _range == r, onTap: () { setState(() => _range = r); if (r == HotRange.arena) context.push('/arena'); })),
                ]), ), vgap(AppSpacing.md), if (ranked.isEmpty) const EmptyState(emoji: '🔥', title: '暂无上榜项目', description: '换个时间段看看') else
                ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: ranked.length, separatorBuilder: (_, _) => vgap(AppSpacing.sm), itemBuilder: (_, i) => _HotRankTile(ranked: ranked[i], onTap: () => context.push('/repo/${ranked[i].repo.id}'))),
            ], align: CrossAxisAlignment.start), ), ), ), );
  }
}

class _HotRankTile extends StatelessWidget {
  const _HotRankTile({required this.ranked, required this.onTap});
  final RankedRepo ranked;
  final VoidCallback onTap;
  static const _medals = ['🥇', '🥈', '🥉'];

  @override Widget build(BuildContext context) {
    final top = ranked.rank <= 3;
    return Container( padding: EdgeInsets.all(top ? AppSpacing.sm : 0), decoration: top
          ? BoxDecoration(gradient: const LinearGradient(colors: [AppColors.brandSoft, AppColors.infoSoft]), borderRadius: BorderRadius.circular(AppRadius.xl)) : null, child: col([ if (top) Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4), child: row([ Text(_medals[ranked.rank - 1], style: const TextStyle(fontSize: 14)), hgap(4),
              Text('TOP ${ranked.rank}', style: appText(size: 11, weight: FontWeight.w700, color: AppColors.brandDeep)), ]), ), RepoRankTile(ranked: ranked, onTap: onTap),
      ], align: CrossAxisAlignment.start), );
  }
}
