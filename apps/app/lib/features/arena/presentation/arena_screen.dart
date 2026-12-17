import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 开源斗兽场：热门项目横向 PK，雷达图对比 + 投票站队
class ArenaScreen extends ConsumerWidget {
  const ArenaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battles = ref.watch(battlesProvider);
    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96),
            children: [
              const AppTopBar(title: '开源斗兽场'),
              const PageHeader(title: '谁才是真神？', subtitle: '硬核项目 PK · 雷达图对比 · 投票站队'),
              for (final battle in battles) _BattleCard(battle: battle),
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: '社区热门讨论', subtitle: '2.3w 人参与'),
                    const SizedBox(height: AppSpacing.sm),
                    const _OpinionRow(
                      avatar: '李',
                      name: '@极客老李',
                      text: '选 Immich，手机备份丝滑到哭，多端同步无感！',
                      likes: 520,
                    ),
                    const _OpinionRow(
                      avatar: '张',
                      name: '@摄影师小张',
                      text: 'PhotoPrism 标签识别更稳，面部识别绝绝子。',
                      likes: 340,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BattleCard extends ConsumerWidget {
  const _BattleCard({required this.battle});

  final ArenaBattle battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voted = ref.watch(appStateProvider.select((s) => s.votedBattle[battle.id]));
    final leftPct = battle.leftPercent;
    final rightPct = battle.rightPercent;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(battle.title, style: AppTextStyles.h2),
            const SizedBox(height: 2),
            Text(battle.subtitle, style: AppTextStyles.small),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _SidePane(repo: battle.left, alignEnd: false)),
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceMuted,
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Text('VS', style: appText(size: 13, weight: FontWeight.w800, color: AppColors.inkSecondary)),
                ),
                Expanded(child: _SidePane(repo: battle.right, alignEnd: true)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // 双色占比条
            Row(
              children: [
                SizedBox(
                  width: 52,
                  child: Text(
                    formatPercent(leftPct),
                    style: appText(size: 13, weight: FontWeight.w700, color: AppColors.brandDeep),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: SizedBox(
                      height: 10,
                      child: Row(
                        children: [
                          Expanded(
                            flex: (leftPct * 1000).round().clamp(1, 1000),
                            child: Container(color: AppColors.brand),
                          ),
                          Expanded(
                            flex: (rightPct * 1000).round().clamp(1, 1000),
                            child: Container(color: AppColors.info),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    formatPercent(rightPct),
                    textAlign: TextAlign.right,
                    style: appText(size: 13, weight: FontWeight.w700, color: AppColors.info),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('${formatVotes(battle.leftVotes)} 票', style: AppTextStyles.tiny),
                const Spacer(),
                Text('${formatVotes(battle.rightVotes)} 票', style: AppTextStyles.tiny),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 230,
              child: RadarChart(
                RadarChartData(
                  titleTextStyle: AppTextStyles.tiny,
                  tickCount: 3,
                  dataSets: [
                    RadarDataSet(
                      dataEntries: [for (final v in battle.leftScores) RadarEntry(value: v)],
                      fillColor: AppColors.brand.withValues(alpha: 0.22),
                      borderColor: AppColors.brand,
                      borderWidth: 2,
                      entryRadius: 3,
                    ),
                    RadarDataSet(
                      dataEntries: [for (final v in battle.rightScores) RadarEntry(value: v)],
                      fillColor: AppColors.info.withValues(alpha: 0.18),
                      borderColor: AppColors.info,
                      borderWidth: 2,
                      entryRadius: 3,
                    ),
                  ],
                  getTitle: (index, angle) => RadarChartTitle(text: battle.dimensions[index], angle: angle),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (voted == null)
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: '投 ${battle.left.name} 站队',
                      colors: const [AppColors.brand, AppColors.flame],
                      height: 46,
                      onTap: () => ref.read(appStateProvider.notifier).voteBattle(battle.id, 'left'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: PrimaryButton(
                      label: '投 ${battle.right.name} 站队',
                      colors: const [AppColors.info, AppColors.purple],
                      height: 46,
                      onTap: () => ref.read(appStateProvider.notifier).voteBattle(battle.id, 'right'),
                    ),
                  ),
                ],
              )
            else
              Center(
                child: Text(
                  '你已站队 · ${voted == 'left' ? formatPercent(leftPct) : formatPercent(rightPct)}',
                  style: AppTextStyles.bodyStrong.copyWith(color: AppColors.success),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [for (final tag in battle.tags) TagPill(label: tag, tone: TagTone.neutral, fontSize: 11)],
            ),
          ],
        ),
      ),
    );
  }
}

class _SidePane extends StatelessWidget {
  const _SidePane({required this.repo, required this.alignEnd});

  final Repo repo;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        CoverArt(repo: repo, radius: 12, height: 64),
        const SizedBox(height: 8),
        Text(
          repo.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.title,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 13, color: AppColors.amber),
            const SizedBox(width: 3),
            Text(formatCount(repo.stats.stars), style: AppTextStyles.tiny),
          ],
        ),
      ],
    );
  }
}

class _OpinionRow extends StatelessWidget {
  const _OpinionRow({
    required this.avatar,
    required this.name,
    required this.text,
    required this.likes,
  });

  final String avatar;
  final String name;
  final String text;
  final int likes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(text: avatar, colorIndex: 1, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.label),
                Text(text, style: AppTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite_rounded, size: 13, color: AppColors.brand),
              const SizedBox(width: 3),
              Text('$likes', style: AppTextStyles.tiny),
            ],
          ),
        ],
      ),
    );
  }
}
