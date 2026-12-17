import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../models/models.dart';
import '../utils/format.dart';
import 'app_shell.dart';

/// 渐变封面：无图项目用渐变色 + 大 emoji 生成海报（不依赖外链图片，离线可复现）
class CoverArt extends StatelessWidget {
  const CoverArt({super.key, required this.repo, this.radius = 18, this.emoji, this.badge, this.height});

  final Repo repo;
  final double radius;
  final String? emoji;
  final Widget? badge;
  final double? height;

  static const Map<String, String> _glyphs = {
    'mochidiffusion': '🐱',
    'openmtp': '🔄',
    'magic-wormhole': '🪱',
    'ruff': '🐍',
    'awesome': '😎',
    'public-apis': '🔌',
    'freecodecamp': '🎓',
    'immich': '🖼️',
    'open-webui': '💬',
    'comfyui': '🧩',
    'syncthing': '🔄',
    'excalidraw': '✏️',
    'jellyfin': '🎬',
    'tauri': '🦀',
    'shadcn-ui': '🧱',
    'free-programming-books': '📚',
    'coding-interview-university': '📝',
    'browser-use': '🌐',
    'legacy-tool': '🧰',
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.covers[repo.coverIndex % AppColors.covers.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: height,
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)),
        child: Stack(
          fit: height == null ? StackFit.expand : StackFit.passthrough,
          children: [
            Positioned(
              right: -24,
              top: -24,
              child: Container(width: 110, height: 110, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.16))),
            ),
            Positioned(
              left: -18,
              bottom: -30,
              child: Container(width: 90, height: 90, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12))),
            ),
            Center(
              child: Text(emoji ?? _glyphs[repo.id] ?? '📦', style: const TextStyle(fontSize: 44)),
            ),
            Positioned(left: 10, bottom: 8, child: TagPill(label: repo.category.label, fontSize: 10)),
            if (badge != null) Positioned(right: 8, top: 8, child: badge!),
          ],
        ),
      ),
    );
  }
}

/// 双列瀑布流卡片（设计稿 01：封面 → 标题 → AI说人话 → 标签 → 水军鉴定 + 点赞）
class RepoCard extends StatelessWidget {
  const RepoCard({super.key, required this.repo, this.onTap, this.likes, this.tagline, this.showGenuine = true});

  final Repo repo;
  final VoidCallback? onTap;
  final int? likes;

  /// 覆盖显示的「AI说人话」一行；缺省用 repo.titleZh
  final String? tagline;
  final bool showGenuine;

  @override
  Widget build(BuildContext context) {
    final likeCount = likes ?? repo.likes;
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
              AspectRatio(
                aspectRatio: 1.12,
                child: CoverArt(
                  repo: repo,
                  badge: StarBadge(text: formatCount(repo.stats.stars)),
                ),
              ),
              const SizedBox(height: 10),
              Text(tagline ?? repo.titleZh, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.title),
              const SizedBox(height: 4),
              Text(
                repo.summaryZh.startsWith('AI说人话') ? repo.summaryZh : 'AI说人话：${repo.summaryZh}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.small.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [for (final t in repo.tags.take(3)) TagPill(label: formatTag(t), fontSize: 10)],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (showGenuine)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TagPill(
                          label: '水军鉴定 ${repo.genuine}%真',
                          tone: repo.genuine >= 95 ? TagTone.success : TagTone.brand,
                          fontSize: 10,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  const Icon(Icons.favorite_rounded, size: 13, color: AppColors.brand),
                  const SizedBox(width: 3),
                  Text(formatCount(likeCount), style: AppTextStyles.tiny.copyWith(color: AppColors.inkSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 热榜行卡片（设计稿 01 右：排名 + 封面 + 作者/仓库 + AI说人话 + 标签 + 右侧 Star 与今日涨星）
class RepoRankTile extends StatelessWidget {
  const RepoRankTile({super.key, required this.ranked, this.onTap, this.showDelta = true});

  final RankedRepo ranked;
  final VoidCallback? onTap;
  final bool showDelta;

  @override
  Widget build(BuildContext context) {
    final repo = ranked.repo;
    final top3 = ranked.rank <= 3;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        radius: AppRadius.xl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 22,
              child: Text(
                '${ranked.rank}',
                style: appText(size: 18, weight: FontWeight.w800, color: top3 ? AppColors.brand : AppColors.inkTertiary),
              ),
            ),
            CoverArt(repo: repo, radius: 12, height: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(repo.owner, style: AppTextStyles.tiny.copyWith(color: AppColors.inkSecondary)),
                  Text(repo.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    repo.summaryZh.startsWith('AI说人话') ? repo.summaryZh : 'AI说人话：${repo.summaryZh}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.small,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      if (repo.genuine >= 95) const TagPill(label: '100%纯血开源', tone: TagTone.success, fontSize: 10),
                      for (final t in repo.tags.take(2)) TagPill(label: formatTag(t), fontSize: 10),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, size: 14, color: AppColors.ink),
                    const SizedBox(width: 2),
                    Text(formatCount(repo.stats.stars), style: appText(size: 13, weight: FontWeight.w800)),
                  ],
                ),
                if (showDelta) ...[
                  const SizedBox(height: 2),
                  Text(
                    ranked.delta > 0 ? '今日${formatDelta(ranked.delta)}' : formatDelta(ranked.delta),
                    style: appText(size: 11, weight: FontWeight.w600, color: AppColors.brand),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 语言占比条
class LanguageBar extends StatelessWidget {
  const LanguageBar({super.key, required this.languages, this.height = 4});

  final List<LanguageSlice> languages;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (languages.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (final slice in languages)
              Expanded(
                flex: slice.percent.round().clamp(1, 1000),
                child: Container(color: AppColors.languageColor(slice.language)),
              ),
          ],
        ),
      ),
    );
  }
}

/// 部署门槛徽章
class DeployBadge extends StatelessWidget {
  const DeployBadge({super.key, required this.level, this.compact = false});

  final DeployLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (emoji, tone) = switch (level) {
      DeployLevel.doubleClick => ('🖱️', TagTone.success),
      DeployLevel.cli => ('⌨️', TagTone.info),
      DeployLevel.docker => ('🐳', TagTone.purple),
      DeployLevel.build => ('🔧', TagTone.neutral),
    };
    return TagPill(label: '${compact ? '' : '部署门槛 · '}$emoji ${level.label}', tone: tone);
  }
}

/// 存活率徽章
class HealthBadge extends StatelessWidget {
  const HealthBadge({super.key, required this.level});

  final HealthLevel level;

  @override
  Widget build(BuildContext context) {
    final (emoji, tone) = switch (level) {
      HealthLevel.thriving => ('💪', TagTone.success),
      HealthLevel.chill => ('🍵', TagTone.info),
      HealthLevel.icu => ('🏥', TagTone.brand),
      HealthLevel.abandoned => ('👻', TagTone.neutral),
    };
    return TagPill(label: '存活率 · $emoji ${level.label}', tone: tone);
  }
}

/// 作者行：头像 + 登录名 + 可选附加
class AuthorRow extends StatelessWidget {
  const AuthorRow({super.key, required this.author, this.subtitle, this.trailing, this.avatarSize = 22, this.square = false});

  final Author author;
  final String? subtitle;
  final Widget? trailing;
  final double avatarSize;
  final bool square;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppAvatar(text: author.avatarText, colorIndex: author.colorIndex, size: avatarSize, square: square),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(author.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.label),
              if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.tiny),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// 两个数字的统计小块
class StatBlock extends StatelessWidget {
  const StatBlock({super.key, required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: appText(size: 18, weight: FontWeight.w800, color: color ?? AppColors.ink)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.tiny),
      ],
    );
  }
}
