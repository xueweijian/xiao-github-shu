import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/data/seed_data.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 开源斗兽场：热门项目横向 PK，雷达图对比 + 投票站队 + 评论区
class ArenaScreen extends ConsumerWidget {
  const ArenaScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) {
    final battles = ref.watch(battlesProvider);
    final bottomPad = 96 + MediaQuery.paddingOf(context).bottom;
    return Scaffold(backgroundColor: AppColors.bgGradient.first, body: GradientBackground(child: SafeArea(
      child: ListView(padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, bottomPad), children: [ const AppTopBar(title: '开源斗兽场'),
        const PageHeader(title: '谁才是真神？', subtitle: '硬核项目 PK · 雷达图对比 · 投票站队'),
        if (battles.isEmpty) const EmptyState(emoji: '🏟️', title: '暂无对战项目', description: '下一轮 PK 排期中，先去看看热榜。'),
        for (final battle in battles) _BattleCard(battle: battle), ]), )));
  }
}

class _BattleCard extends ConsumerStatefulWidget {
  const _BattleCard({required this.battle});
  final ArenaBattle battle;
  @override ConsumerState<_BattleCard> createState() => _BattleCardState();
}

class _BattleCardState extends ConsumerState<_BattleCard> {
  final _input = TextEditingController();
  late final List<_Opinion> _opinions = [
    for (final c in _seedBattle(widget.battle).comments)
      _Opinion(avatar: c.avatar, name: c.authorName, text: c.text, likes: c.likes),
  ];

  /// battlesProvider 重建对象时不带评论字段，回种子数据里按场次取回独立评论。
  ArenaBattle _seedBattle(ArenaBattle battle) =>
      seedBattles.firstWhere((b) => b.id == battle.id, orElse: () => battle);

  @override void dispose() { _input.dispose(); super.dispose(); }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() => _opinions.add(_Opinion(avatar: '我', name: '我', text: text, likes: 0)));
    _input.clear();
    toast(context, '观点已发布');
  }

  @override Widget build(BuildContext context) {
    final battle = widget.battle;
    final voted = ref.watch(appStateProvider.select((s) => s.votedBattle[battle.id]));
    final leftPct = battle.leftPercent, rightPct = battle.rightPercent;

    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: GlassCard(child: col([ t(battle.title, AppTextStyles.h2, max: 2), t(battle.subtitle, AppTextStyles.small, max: 2), vgap(AppSpacing.md),
      row([ Expanded(child: _SidePane(repo: battle.left, alignEnd: false)), Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(
          shape: BoxShape.circle, color: AppColors.surfaceMuted, border: Border.all(color: AppColors.line)),
          child: Text('VS', style: appText(size: 13, weight: FontWeight.w800, color: AppColors.inkSecondary))), Expanded(child: _SidePane(repo: battle.right, alignEnd: true)), ]), vgap(AppSpacing.md),
      row([ SizedBox(width: 52, child: t(formatPercent(leftPct), appText(size: 13, weight: FontWeight.w700, color: AppColors.brandDeep))),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(AppRadius.pill), child: SizedBox(height: 10, child: row([
          Expanded(flex: (leftPct * 1000).round().clamp(1, 1000), child: Container(color: AppColors.brand)),
          Expanded(flex: (rightPct * 1000).round().clamp(1, 1000), child: Container(color: AppColors.info)), ])))),
        SizedBox(width: 52, child: t(formatPercent(rightPct), appText(size: 13, weight: FontWeight.w700, color: AppColors.info), align: TextAlign.right)), ]), vgap(6),
      row([t('${formatVotes(battle.leftVotes)} 票', AppTextStyles.tiny), const Spacer(), t('${formatVotes(battle.rightVotes)} 票', AppTextStyles.tiny)]), vgap(AppSpacing.md),
      SizedBox(height: 260, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), child: RadarChart(RadarChartData( titleTextStyle: AppTextStyles.tiny, tickCount: 3, dataSets: [
          RadarDataSet(dataEntries: [for (final v in battle.leftScores) RadarEntry(value: v)],
            fillColor: AppColors.brand.withValues(alpha: 0.22), borderColor: AppColors.brand, borderWidth: 2, entryRadius: 3),
          RadarDataSet(dataEntries: [for (final v in battle.rightScores) RadarEntry(value: v)],
            fillColor: AppColors.info.withValues(alpha: 0.18), borderColor: AppColors.info, borderWidth: 2, entryRadius: 3), ],
        getTitle: (index, angle) => RadarChartTitle(text: battle.dimensions[index], angle: angle), )))), vgap(AppSpacing.md), if (voted == null) row([
          Expanded(child: PrimaryButton(label: '投 ${battle.left.name}', colors: const [AppColors.brand, AppColors.flame],
            height: 46, onTap: () => ref.read(appStateProvider.notifier).voteBattle(battle.id, 'left'))), hgap(AppSpacing.sm),
          Expanded(child: PrimaryButton(label: '投 ${battle.right.name}', colors: const [AppColors.info, AppColors.purple],
            height: 46, onTap: () => ref.read(appStateProvider.notifier).voteBattle(battle.id, 'right'))), ]) else
        Center(child: t('你已站队 · ${voted == 'left' ? formatPercent(leftPct) : formatPercent(rightPct)}', AppTextStyles.bodyStrong.copyWith(color: AppColors.success))), vgap(AppSpacing.sm),
      Wrap(spacing: AppSpacing.sm, children: [for (final tag in battle.tags) TagPill(label: tag, fontSize: 11)]), vgap(AppSpacing.md), SectionHeader(title: '评论区', subtitle: '${_opinions.length} 条观点'),
      vgap(AppSpacing.sm), for (final opinion in _opinions) _OpinionRow(opinion: opinion), row([ Expanded(child: TextField(controller: _input, decoration: const InputDecoration(
          hintText: '写下你的看法…', border: OutlineInputBorder(), isDense: true, hintStyle: TextStyle(color: AppColors.inkTertiary)))), hgap(AppSpacing.sm),
        PrimaryButton(label: '发送', icon: Icons.send_rounded, height: 40, expand: false, onTap: _send), ]), ])));
  }
}

class _SidePane extends StatelessWidget {
  const _SidePane({required this.repo, required this.alignEnd});
  final Repo repo;
  final bool alignEnd;
  @override Widget build(BuildContext context) => col([ CoverArt(repo: repo, radius: 12, height: 72), vgap(8), t(repo.name, AppTextStyles.title),
      row([const Icon(Icons.star_rounded, size: 13, color: AppColors.amber), hgap(3), t(formatCount(repo.stats.stars), AppTextStyles.tiny)]),
    ], align: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start);
}

class _Opinion {
  const _Opinion({required this.avatar, required this.name, required this.text, required this.likes});
  final String avatar;
  final String name;
  final String text;
  final int likes;
}

class _OpinionRow extends StatelessWidget {
  const _OpinionRow({required this.opinion});
  final _Opinion opinion;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: row([ AppAvatar(text: opinion.avatar, colorIndex: 1, size: 32),
    hgap(AppSpacing.sm), Expanded(child: col([t(opinion.name, AppTextStyles.label), t(opinion.text, AppTextStyles.small, max: 2)])),
    row([const Icon(Icons.favorite_rounded, size: 13, color: AppColors.brand), hgap(3), t(formatCompactNumber(opinion.likes), AppTextStyles.tiny)]), ]));
}
