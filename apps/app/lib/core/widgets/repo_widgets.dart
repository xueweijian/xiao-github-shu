// 仓库域共享组件：封面 / 瀑布流卡 / 热榜行 / 语言占比条 / 门槛与存活徽章 / 作者行 / 统计块。
// Round-3 性能：封面装饰圆点提为静态常量；TextStyle copyWith 提为静态复用；列表项包 RepaintBoundary 隔离重绘。
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../models/models.dart';
import '../utils/format.dart';
import 'app_shell.dart';

/// 渐变封面：无图项目用渐变色 + emoji 生成海报（离线可复现）。
class CoverArt extends StatelessWidget {
  const CoverArt({super.key, required this.repo, this.radius = 18, this.emoji, this.badge, this.height});
  final Repo repo;
  final double radius;
  final String? emoji;
  final Widget? badge;
  final double? height;
  static const Map<String, String> _glyphs = {
    'mochidiffusion': '🐱', 'openmtp': '🔄', 'magic-wormhole': '🪱', 'ruff': '🐍', 'awesome': '😎', 'public-apis': '🔌',
    'freecodecamp': '🎓', 'immich': '🖼️', 'open-webui': '💬', 'comfyui': '🧩', 'syncthing': '🔄', 'excalidraw': '✏️',
    'jellyfin': '🎬', 'tauri': '🦀', 'shadcn-ui': '🧱', 'free-programming-books': '📚', 'coding-interview-university': '📝', 'browser-use': '🌐', 'legacy-tool': '🧰', };
  // 白色圆点 @0.16 → 0x29FFFFFF；@0.12 → 0x1FFFFFFF，避免 build 内 withValues 分配。
  static const _dotBig = DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0x29FFFFFF)), child: SizedBox(width: 110, height: 110));
  static const _dotSmall = DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0x1FFFFFFF)), child: SizedBox(width: 90, height: 90));
  @override Widget build(BuildContext context) {
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: Container(height: height, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: AppColors.covers[repo.coverIndex % AppColors.covers.length])), child: Stack(fit: height == null ? StackFit.expand : StackFit.passthrough, children: [
      Positioned(right: -24, top: -24, child: _dotBig), Positioned(left: -18, bottom: -30, child: _dotSmall),
      Center(child: Text(emoji ?? _glyphs[repo.id] ?? '📦', style: const TextStyle(fontSize: 44))), Positioned(left: 10, bottom: 8, child: TagPill(label: repo.category.label, fontSize: 10)),
      if (badge != null) Positioned(right: 8, top: 8, child: badge!), ])));
  }
}

String _aiLine(Repo r) => r.summaryZh.startsWith('AI说人话') ? r.summaryZh : 'AI说人话：${r.summaryZh}';

/// 双列瀑布流卡片（封面 → 标题 → AI说人话 → 标签 → 水军鉴定 + 点赞）。
class RepoCard extends StatelessWidget {
  const RepoCard({super.key, required this.repo, this.onTap, this.likes, this.tagline, this.showGenuine = true});
  final Repo repo;
  final VoidCallback? onTap;
  final int? likes;
  final String? tagline;
  final bool showGenuine;
  static final _likesStyle = AppTextStyles.tiny.copyWith(color: AppColors.inkSecondary);
  @override
  Widget build(BuildContext context) {
    // 注：曾试包 RepaintBoundary，28 屏基准下图层数 +22~38、element +19，
    // 而 flutter_tester 无 GPU，测不出重绘隔离收益，故撤回；真机 raster 指标达标后再评估（见 06 文档）。
    return Semantics(
      button: true,
      label: '${repo.titleZh}，${repo.fullName}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: GlassCard(
          padding: const EdgeInsets.all(10),
          radius: AppRadius.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 1.12, child: CoverArt(repo: repo, badge: StarBadge(text: formatCount(repo.stats.stars)))),
              const SizedBox(height: 10),
              Text(tagline ?? repo.titleZh, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.title),
              const SizedBox(height: 4),
              Text(_aiLine(repo), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
              const SizedBox(height: 8),
              Wrap(spacing: 4, runSpacing: 4, children: [for (final t in repo.tags.take(3)) TagPill(label: formatTag(t), fontSize: 10)]),
              const SizedBox(height: 8),
              Row(children: [
                if (showGenuine) Expanded(child: Align(alignment: Alignment.centerLeft, child: TagPill(label: '水军鉴定 ${repo.genuine}%真', tone: repo.genuine >= 95 ? TagTone.success : TagTone.brand, fontSize: 10))) else const Spacer(),
                const Icon(Icons.favorite_rounded, size: 13, color: AppColors.brand),
                const SizedBox(width: 3),
                Text(formatCount(likes ?? repo.likes), style: _likesStyle),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// 热榜行卡片（排名 + 封面 + 作者/仓库 + AI说人话 + 标签 + 右侧 Star 与今日涨星）。
class RepoRankTile extends StatelessWidget {
  const RepoRankTile({super.key, required this.ranked, this.onTap, this.showDelta = true});
  final RankedRepo ranked;
  final VoidCallback? onTap;
  final bool showDelta;
  static final _ownerStyle = AppTextStyles.tiny.copyWith(color: AppColors.inkSecondary);
  @override Widget build(BuildContext context) {
    final repo = ranked.repo;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        radius: AppRadius.xl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 22, child: Text('${ranked.rank}', style: appText(size: 18, weight: FontWeight.w800, color: ranked.rank <= 3 ? AppColors.brand : AppColors.inkTertiary))),
            CoverArt(repo: repo, radius: 12, height: 48),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(repo.owner, style: _ownerStyle),
              Text(repo.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(_aiLine(repo), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
              const SizedBox(height: 6),
              Wrap(spacing: 4, runSpacing: 4, children: [
                if (repo.genuine >= 95) const TagPill(label: '100%纯血开源', tone: TagTone.success, fontSize: 10),
                for (final t in repo.tags.take(2)) TagPill(label: formatTag(t), fontSize: 10),
              ]),
            ])),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star_rounded, size: 14, color: AppColors.ink), const SizedBox(width: 2), Text(formatCount(repo.stats.stars), style: appText(size: 13, weight: FontWeight.w800))]),
              if (showDelta) ...[const SizedBox(height: 2), Text(ranked.delta > 0 ? '今日${formatDelta(ranked.delta)}' : formatDelta(ranked.delta), style: appText(size: 11, weight: FontWeight.w600, color: AppColors.brand))],
            ]),
          ],
        ),
      ),
    );
  }
}

/// 语言占比条。
class LanguageBar extends StatelessWidget {
  const LanguageBar({super.key, required this.languages, this.height = 4});
  final List<LanguageSlice> languages;
  final double height;
  @override
  Widget build(BuildContext context) => languages.isEmpty ? const SizedBox.shrink() : ClipRRect(borderRadius: BorderRadius.circular(99), child: SizedBox(height: height, child: Row(children: [for (final s in languages) Expanded(flex: s.percent.round().clamp(1, 1000), child: ColoredBox(color: AppColors.languageColor(s.language)))])));
}

String _badgeLabel(String prefix, String text, String emoji) => '$prefix · $emoji $text';

/// 部署门槛徽章。
class DeployBadge extends StatelessWidget {
  const DeployBadge({super.key, required this.level, this.compact = false});
  final DeployLevel level;
  final bool compact;
  @override Widget build(BuildContext context) {
    final (emoji, tone) = switch (level) {
      DeployLevel.doubleClick => ('🖱️', TagTone.success), DeployLevel.cli => ('⌨️', TagTone.info), DeployLevel.docker => ('🐳', TagTone.purple), DeployLevel.build => ('🔧', TagTone.neutral), };
    return TagPill(label: _badgeLabel(compact ? '' : '部署门槛', level.label, emoji), tone: tone);
  }
}

/// 存活率徽章。
class HealthBadge extends StatelessWidget {
  const HealthBadge({super.key, required this.level});
  final HealthLevel level;
  @override Widget build(BuildContext context) {
    final (emoji, tone) = switch (level) {
      HealthLevel.thriving => ('💪', TagTone.success), HealthLevel.chill => ('🍵', TagTone.info), HealthLevel.icu => ('🏥', TagTone.brand), HealthLevel.abandoned => ('👻', TagTone.neutral), };
    return TagPill(label: _badgeLabel('存活率', level.label, emoji), tone: tone);
  }
}

/// 作者行：头像 + 名称 + 可选副标题/尾部。
class AuthorRow extends StatelessWidget {
  const AuthorRow({super.key, required this.author, this.subtitle, this.trailing, this.avatarSize = 22, this.square = false});
  final Author author;
  final String? subtitle;
  final Widget? trailing;
  final double avatarSize;
  final bool square;
  @override Widget build(BuildContext context) => Row(children: [ AppAvatar(text: author.avatarText, colorIndex: author.colorIndex, size: avatarSize, square: square), const SizedBox(width: 8),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ Text(author.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.label),
      if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.tiny), ])), ?trailing, ]);
}

/// 统计小块（数字 + 说明）。
class StatBlock extends StatelessWidget {
  const StatBlock({super.key, required this.value, required this.label, this.color});
  final String value, label;
  final Color? color;
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [Text(value, style: appText(size: 18, weight: FontWeight.w800, color: color ?? AppColors.ink)), const SizedBox(height: 2), Text(label, style: AppTextStyles.tiny)]);
}
