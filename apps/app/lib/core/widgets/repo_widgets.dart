// 仓库域共享组件：封面 / 瀑布流卡 / 热榜行 / 语言占比条 / 门槛与存活徽章 / 作者行 / 统计块。
// Round-3 性能：封面装饰圆点提为静态常量；TextStyle copyWith 提为静态复用；列表项包 RepaintBoundary 隔离重绘。
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../models/models.dart';
import '../utils/format.dart';
import 'app_shell.dart';

/// 渐变兜底封面：无网图 / 图加载失败时使用。渐变 + 语言色角标 + owner 首字母 / emoji；
/// 分类标签不再压在封面上，由卡片标题行下方单独承载。
class CoverArt extends StatelessWidget {
  const CoverArt({super.key, required this.repo, this.radius = 18, this.emoji, this.badge, this.width, this.height, this.showLanguageBadge = true});
  final Repo repo;
  final double radius;
  final String? emoji;
  final Widget? badge;
  final double? width;
  final double? height;
  final bool showLanguageBadge;
  static const Map<String, String> _glyphs = {
    'mochidiffusion': '🐱', 'openmtp': '🔄', 'magic-wormhole': '🪱', 'ruff': '🐍', 'awesome': '😎', 'public-apis': '🔌',
    'freecodecamp': '🎓', 'immich': '🖼️', 'open-webui': '💬', 'comfyui': '🧩', 'syncthing': '🔄', 'excalidraw': '✏️',
    'jellyfin': '🎬', 'tauri': '🦀', 'shadcn-ui': '🧱', 'free-programming-books': '📚', 'coding-interview-university': '📝', 'browser-use': '🌐', 'legacy-tool': '🧰', };
  // 白色圆点 @0.16 → 0x29FFFFFF；@0.12 → 0x1FFFFFFF，避免 build 内 withValues 分配。
  static const _dotBig = DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0x29FFFFFF)), child: SizedBox(width: 110, height: 110));
  static const _dotSmall = DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0x1FFFFFFF)), child: SizedBox(width: 90, height: 90));

  @override Widget build(BuildContext context) {
    final colors = AppColors.covers[repo.coverIndex % AppColors.covers.length];
    final glyph = emoji ?? _glyphs[repo.id] ?? '📦';
    final initial = repo.owner.isEmpty ? '?' : repo.owner.characters.first.toUpperCase();
    final small = height != null && height! < 56;
    final glyphSize = small ? 22.0 : 28.0;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: SizedBox(
      width: width,
      height: height,
      child: Container(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors), boxShadow: AppShadows.soft),
      child: Stack(fit: height == null && width == null ? StackFit.expand : StackFit.passthrough, children: [
        Positioned(right: -24, top: -24, child: _dotBig),
        Positioned(left: -18, bottom: -30, child: _dotSmall),
        Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(glyph, style: TextStyle(fontSize: glyphSize, height: 1.0)),
          if (!small) ...[const SizedBox(height: 2), Text(initial, style: appText(size: 11, weight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)))],
        ])),
        if (showLanguageBadge && (repo.language ?? '').isNotEmpty)
          Positioned(left: 10, top: 8, child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.languageColor(repo.language), shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(repo.language!, style: appText(size: 10, weight: FontWeight.w600, color: Colors.white)),
          ])),
        if (badge != null) Positioned(right: 8, top: 8, child: badge!),
      ]),
      ),
    ));
  }
}

/// 封面：优先加载 GitHub OpenGraph 预览图；加载中 / 失败回退 [CoverArt] 兜底卡片。
/// 注意：[Image.network] 的 errorBuilder / loadingBuilder 只构建占位 widget，不在这里发真实请求。
class RepoCover extends StatelessWidget {
  const RepoCover({super.key, required this.repo, this.radius = 18, this.width, this.height, this.badge, this.emoji});
  final Repo repo;
  final double radius;
  final double? width;
  final double? height;
  final Widget? badge;
  final String? emoji;

  /// GitHub OpenGraph 预览图地址（owner/name 为 slug，无需编码）。
  static String ogImageUrl(Repo repo) => 'https://opengraph.githubassets.com/1/${repo.owner}/${repo.name}';

  @override Widget build(BuildContext context) {
    final fallback = CoverArt(repo: repo, radius: radius, width: width, height: height, emoji: emoji, badge: badge);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          ogImageUrl(repo),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          loadingBuilder: (context, child, progress) => progress == null ? child : fallback,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      ),
    );
  }
}

/// 仓库真实 Logo：优先 GitHub owner 头像；加载失败 / 无网时回退字母头像，不抛异常。
class RepoLogo extends StatelessWidget {
  const RepoLogo({super.key, required this.repo, this.size = 40, this.radius = 10});
  final Repo repo;
  final double size;
  final double radius;

  @override Widget build(BuildContext context) {
    final fallback = AppAvatar(text: repo.owner.isEmpty ? '?' : repo.owner, colorIndex: repo.coverIndex, size: size, square: true);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          'https://github.com/${repo.owner}.png?size=80',
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      ),
    );
  }
}

/// 双列瀑布流卡片（Round-8 压成 3 层）：封面 4:3 → 标题 2 行 → 语言点 + 简名 + Star。
/// [likes] / [tagline] / [showGenuine] 签名保留兼容，不再渲染点赞行 / 摘要 / 标签 / 水军鉴定。
class RepoCard extends StatelessWidget {
  const RepoCard({super.key, required this.repo, this.onTap, this.likes, this.tagline, this.showGenuine = true});
  final Repo repo;
  final VoidCallback? onTap;
  final int? likes;
  final String? tagline;
  final bool showGenuine;

  /// 卡片标题：去掉「仓库名 - 」前缀（简名已在底栏单独一行），只留一句话价值，避免两行内被截断。
  String _cardTitle(String? tagline) {
    final raw = tagline ?? repo.titleZh;
    final prefix = '${repo.name} - ';
    return raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${repo.titleZh}，${repo.fullName}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: GlassCard(
          padding: const EdgeInsets.all(8),
          radius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 4 / 3, child: RepoCover(repo: repo, radius: 12)),
              const SizedBox(height: 8),
              Text(_cardTitle(tagline), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.title),
              const SizedBox(height: 6),
              Row(children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.languageColor(repo.language), shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Expanded(child: Text(repo.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.small)),
                const SizedBox(width: 4),
                Flexible(child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.star_rounded, size: 12, color: AppColors.inkTertiary),
                  const SizedBox(width: 2),
                  Flexible(child: Text(formatCompactNumber(repo.stats.stars), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.num.copyWith(fontSize: 10, color: AppColors.inkSecondary))),
                ])),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// 热榜高密度一行榜单（Round-8）：排名 + 真实 Logo + 名称/一句话价值 + 右侧涨星胶囊与 Star。
/// [deltaPrefix] 为区间涨星前缀（如「今日」「3天」「7天」）；传 null 表示总榜，不展示涨星。
class RepoRankTile extends StatelessWidget {
  const RepoRankTile({super.key, required this.ranked, this.onTap, this.showDelta = true, this.deltaPrefix});
  final RankedRepo ranked;
  final VoidCallback? onTap;
  final bool showDelta;
  final String? deltaPrefix;

  String _valueLine(Repo repo) {
    final prefix = '${repo.name} - ';
    return repo.titleZh.startsWith(prefix) ? repo.titleZh.substring(prefix.length) : repo.titleZh;
  }

  @override Widget build(BuildContext context) {
    final repo = ranked.repo;
    final showDeltaNow = showDelta && ranked.delta > 0 && deltaPrefix != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        radius: 18,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(width: 22, child: Text('${ranked.rank}', style: appText(size: 16, weight: FontWeight.w800, color: ranked.rank <= 3 ? AppColors.brand : AppColors.inkTertiary))),
            const SizedBox(width: 10),
            RepoLogo(repo: repo, size: 40, radius: 10),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(repo.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(_valueLine(repo), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
            ])),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
              if (showDeltaNow) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: Text('$deltaPrefix${formatDelta(ranked.delta)}', style: AppTextStyles.num.copyWith(fontSize: 11, color: AppColors.brand)),
                ),
                const SizedBox(height: 4),
              ],
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star_rounded, size: 12, color: AppColors.inkTertiary),
                const SizedBox(width: 2),
                Text(formatCompactNumber(repo.stats.stars), style: AppTextStyles.num.copyWith(fontSize: 11, color: AppColors.inkSecondary)),
              ]),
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
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [Text(value, style: AppTextStyles.num.copyWith(fontSize: 18, color: color ?? AppColors.ink)), const SizedBox(height: 2), Text(label, style: AppTextStyles.tiny)]);
}
