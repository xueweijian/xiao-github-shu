import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/api/errors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/ranking.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 区间涨星文案前缀；总榜不展示「今日涨星」。
String? _deltaPrefix(HotRange range) => switch (range) {
      HotRange.total => null,
      HotRange.day1 => '今日',
      HotRange.day3 => '3天',
      HotRange.day7 => '7天',
      HotRange.darkHorse => '7天',
      HotRange.arena => '7天',
    };

/// 热榜（Tab 页）：总榜 / 1/3/7 天 / 黑马榜 / 开源斗兽场，高密度极简榜单。
class HotScreen extends ConsumerStatefulWidget {
  const HotScreen({super.key});
  @override ConsumerState<HotScreen> createState() => _HotScreenState();
}

class _HotScreenState extends ConsumerState<HotScreen> {
  HotRange _range = HotRange.total;

  @override Widget build(BuildContext context) {
    final ranked = buildRanking(ref.watch(hotReposProvider), _range);
    final feed = ref.watch(trendingFeedProvider).value;
    final offline = feed != null && !feed.isRemote;
    final offlineLabel = feed?.errorKind?.label ?? '本地数据';
    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96 + MediaQuery.paddingOf(context).bottom), child: col([
              PageHeader(title: '热榜', subtitle: '涨星榜 · 黑马 · 斗兽场', trailing: RoundIconButton(icon: Icons.search_rounded, label: '搜索热榜', onTap: () => context.push('/search'))),
              if (offline) ...[vgap(AppSpacing.xs), TagPill(label: offlineLabel, tone: TagTone.neutral, fontSize: 10)],
              vgap(AppSpacing.sm), ShaderMask(
                shaderCallback: (rect) => const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [AppColors.ink, AppColors.ink, Color(0x00000000)], stops: [0.0, 0.86, 1.0]).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: SingleChildScrollView( scrollDirection: Axis.horizontal, child: row([ for (final r in HotRange.values)
                    Padding(padding: const EdgeInsets.only(right: AppSpacing.sm), child: Pill(label: r.label, selected: _range == r, onTap: () { setState(() => _range = r); if (r == HotRange.arena) context.push('/arena'); })),
                ]), ),
              ), vgap(AppSpacing.md), if (ranked.isEmpty) const EmptyState(emoji: '🔥', title: '暂无上榜项目', description: '换个时间段看看') else
                ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: ranked.length, separatorBuilder: (_, _) => vgap(AppSpacing.sm), itemBuilder: (_, i) => RepoRankTile(ranked: ranked[i], deltaPrefix: _deltaPrefix(_range), onTap: () => context.push('/repo/${ranked[i].repo.id}'))),
            ], align: CrossAxisAlignment.start), ), ), ), );
  }
}
