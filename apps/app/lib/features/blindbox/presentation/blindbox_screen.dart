import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

const _gossips = [
  ('🕹️', '离谱整活：在 PDF 文件里成功运行 Doom', '在 PDF 电子书里搓 Doom，真·在阅读器里打游戏，全网围观', '👍 2.1w · 💬 1.5k · ⭐ 8.4k', ['硬核整活', '计算机考古']),
  ('🏺', '考古模式：从 80 行脚本到 5 万星的传奇', '最初只是自用抢票脚本，5 年演变成顶尖开源项目，极度治愈', '👍 1.8w · 💬 920 · ⭐ 50.2k', ['独立开发', '极客历史']),
  ('🐟', '烂梗搬运：把 README 写成玄幻小说', '项目文档卷成修仙小说，星标全靠文案，issues 全是催更', '👍 1.2k · 💬 340 · ⭐ 1.1k', ['烂梗', '文案整活']),
];

/// 每日盲盒：开盒抖动动画 → 揭晓当日仓库；下方附 GitHub 吃瓜博物馆。
class BlindboxScreen extends ConsumerStatefulWidget {
  const BlindboxScreen({super.key});
  @override ConsumerState<BlindboxScreen> createState() => _BlindboxScreenState();
}

class _BlindboxScreenState extends ConsumerState<BlindboxScreen> with TickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  bool _opened = false;
  bool _shaking = false;
  String? _pickedId;

  @override void dispose() { _shake.dispose(); super.dispose(); }

  Future<void> _open() async {
    if (_opened || _shaking) return;
    setState(() => _shaking = true); await _shake.forward();
    if (!mounted) return;
    setState(() { _opened = true; _shaking = false; });
  }

  /// 演示态重抽：从备选池顺序切换下一个仓库，不出现虚构仓库。
  void _reroll() {
    final repos = ref.read(allReposProvider);
    if (repos.length < 2) return;
    final idx = repos.indexWhere((r) => r.id == _pickedId);
    setState(() => _pickedId = repos[(idx + 1) % repos.length].id);
  }

  @override Widget build(BuildContext context) {
    final repo = ref.watch(blindboxProvider);
    return SubPage( title: '叔的趣味广场', scroll: true,
      trailing: RoundIconButton(icon: Icons.search_rounded, label: '搜索', onTap: () => context.push('/search')),
      body: col([
        Center(child: AnimatedBuilder(animation: _shake, builder: (context, child) {
          final dx = _shaking ? 10 * (2 * _shake.value - 1) : 0.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        }, child: _opened ? _HeroCard(repoId: _pickedId ?? repo.id, onReroll: _reroll) : const _GiftCard())),
        vgap(AppSpacing.lg),
        if (!_opened) PrimaryButton(label: _shaking ? '开盒中…' : '开盒', emoji: '🎁', loading: _shaking, onTap: _open)
        else t('今日机会已用完，明天再来（或分享给朋友 +1 次）', AppTextStyles.small, align: TextAlign.center),
        vgap(AppSpacing.lg),
        card([ t('盲盒规则', AppTextStyles.title), vgap(AppSpacing.sm), t('· 每天免费开 1 次，抽出当日推荐的开源仓库', AppTextStyles.small), vgap(4),
          t('· 分享给朋友可额外获得 1 次机会', AppTextStyles.small), vgap(4), t('· 抽中的仓库可直接进入项目详情查看 Star、部署门槛与存活率', AppTextStyles.small), ]), vgap(AppSpacing.md),
        SectionHeader(title: 'GitHub 吃瓜博物馆', subtitle: '整活考古与烂梗搬运，全网围观'), vgap(AppSpacing.sm),
        for (final g in _gossips) _GossipCard(emoji: g.$1, title: g.$2, summary: g.$3, meta: g.$4, tags: g.$5), ]), );
  }
}

class _GiftCard extends StatelessWidget {
  const _GiftCard();
  @override
  Widget build(BuildContext context) => Container(width: 240, height: 240, alignment: Alignment.center, decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[0]), borderRadius: BorderRadius.circular(AppRadius.xxl), boxShadow: AppShadows.floating), child: const Text('🎁', style: TextStyle(fontSize: 88)));
}

/// 「今日抽中」英雄卡：渐变底 + 仓库名 + 稀有度摘要 + 再抽一次 + 摸鱼指数。
class _HeroCard extends ConsumerWidget {
  const _HeroCard({required this.repoId, required this.onReroll});
  final String repoId;
  final VoidCallback onReroll;

  @override Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoProvider(repoId));
    if (repo == null) return const SizedBox.shrink();
    final white = Colors.white.withValues(alpha: 0.92), white70 = Colors.white.withValues(alpha: 0.75);
    Text line(String text, TextStyle style, {int max = 1}) => Text(text, style: style.copyWith(color: white), maxLines: max, overflow: TextOverflow.ellipsis);
    return Container( padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[0]), borderRadius: BorderRadius.circular(AppRadius.xxl), boxShadow: AppShadows.floating),
      child: col([
        Text('今日抽中：', style: AppTextStyles.small.copyWith(color: white70)),
        line(repo.titleZh, AppTextStyles.h2, max: 2),
        vgap(4), line(repo.summaryZh, AppTextStyles.small, max: 2),
        vgap(AppSpacing.md),
        Pill(label: '再抽一次', icon: Icons.casino_rounded, foreground: AppColors.ink, onTap: onReroll),
        vgap(AppSpacing.md),
        row([ Text('已抽 14.8w 次', style: AppTextStyles.tiny.copyWith(color: white70)), hgap(AppSpacing.sm), Text('｜', style: AppTextStyles.tiny.copyWith(color: white70)), hgap(AppSpacing.sm),
          Text('摸鱼指数', style: AppTextStyles.tiny.copyWith(color: white70)), hgap(4),
          row([for (var i = 0; i < 5; i++) const Icon(Icons.star_rounded, size: 13, color: Colors.amber)]) ]),
        vgap(AppSpacing.md),
        PrimaryButton(label: '去项目详情', icon: Icons.arrow_forward_rounded, colors: const [Color(0xFF1F2937), Color(0xFF111318)], onTap: () => context.push('/repo/${repo.id}')),
      ]),
    );
  }
}

class _GossipCard extends StatelessWidget {
  const _GossipCard({required this.emoji, required this.title, required this.summary, required this.meta, required this.tags});
  final String emoji, title, summary, meta;
  final List<String> tags;
  @override Widget build(BuildContext context) => GlassCard( margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: col([
          row([emojiTile(emoji, size: 36), hgap(AppSpacing.md), fill(col([t(title, AppTextStyles.bodyStrong, max: 2)])), Pill(label: '围观', icon: Icons.visibility_rounded, onTap: () => toast(context, '已围观（演示）'))]),
          vgap(AppSpacing.sm), t(summary, AppTextStyles.small, max: 2),
          vgap(AppSpacing.sm), row([t(meta, AppTextStyles.tiny), const Spacer()]),
          vgap(AppSpacing.xs), Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [for (final tag in tags) TagPill(label: '#$tag', fontSize: 10)]),
        ]),
      );
}
