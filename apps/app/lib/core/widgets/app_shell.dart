import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// 粉彩渐变背景（设计稿所有页面的底色）
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, this.colors = AppColors.bgGradient, this.child});

  final List<Color> colors;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
      ),
      child: child ?? const SizedBox.expand(),
    );
  }
}

/// 白色大圆角卡片（设计稿最常用的容器）
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin = EdgeInsets.zero,
    this.radius = AppRadius.xl,
    this.color,
    this.border,
    this.onTap,
    this.shadow = true,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final Color? color;
  final BoxBorder? border;
  final VoidCallback? onTap;
  final bool shadow;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: Colors.white.withValues(alpha: 0.8)),
        boxShadow: shadow ? AppShadows.card : null,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: clipBehavior,
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: card),
      ),
    );
  }
}

/// 胶囊 chip：选中为墨色实底白字，未选为白底墨字，可带 emoji 前缀
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.emoji,
    this.icon,
    this.colors,
    this.foreground,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.fontSize = 13,
    this.border = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? emoji;
  final IconData? icon;

  /// 自定义渐变底色（如主 CTA）
  final List<Color>? colors;
  final Color? foreground;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? (selected ? Colors.white : AppColors.ink);
    final bg = colors != null
        ? null
        : (selected ? AppColors.ink : AppColors.surface);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emoji != null) ...[
          Text(emoji!, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
        ],
        if (icon != null) ...[
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: appText(size: fontSize, weight: selected ? FontWeight.w700 : FontWeight.w500, color: fg),
        ),
      ],
    );

    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        gradient: colors == null ? null : LinearGradient(colors: colors!),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: border && !selected && colors == null ? Border.all(color: AppColors.line) : null,
        boxShadow: selected || colors != null ? AppShadows.soft : null,
      ),
      child: child,
    );

    if (onTap == null) return container;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: container);
  }
}

/// 标签：#AI #本地生图
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.label, this.onTap, this.tone = TagTone.neutral, this.fontSize = 11});

  final String label;
  final VoidCallback? onTap;
  final TagTone tone;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      TagTone.neutral => (AppColors.surfaceMuted, AppColors.inkSecondary),
      TagTone.brand => (AppColors.brandSoft, AppColors.brandDeep),
      TagTone.info => (AppColors.infoSoft, AppColors.info),
      TagTone.success => (AppColors.successSoft, const Color(0xFF15803D)),
      TagTone.purple => (AppColors.purpleSoft, AppColors.purple),
      TagTone.dark => (AppColors.ink, Colors.white),
    };
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(label, style: appText(size: fontSize, weight: FontWeight.w600, color: fg)),
    );
    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: child);
  }
}

enum TagTone { neutral, brand, info, success, purple, dark }

/// 区块标题：左标题 + 可选副标题 + 右侧操作
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.trailing, this.padding = EdgeInsets.zero});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTextStyles.small),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// 主按钮：渐变底 + 圆角 999，可深色 / 绿色 / 品牌渐变
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.emoji,
    this.colors = const [Color(0xFF2A2D34), Color(0xFF111318)],
    this.height = 52,
    this.enabled = true,
    this.loading = false,
    this.foreground = Colors.white,
    this.expand = true,
    this.trailing,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? emoji;
  final List<Color> colors;
  final double height;
  final bool enabled;
  final bool loading;
  final Color foreground;
  final bool expand;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && !loading && onTap != null;
    final button = Opacity(
      opacity: isEnabled ? 1 : 0.45,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: isEnabled ? AppShadows.floating : null,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            else if (emoji != null)
              Text(emoji!, style: const TextStyle(fontSize: 16))
            else if (icon != null)
              Icon(icon, size: 18, color: foreground),
            const SizedBox(width: 8),
            Text(label, style: AppTextStyles.button.copyWith(color: foreground)),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
    if (!isEnabled) return button;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: button);
  }
}

/// 圆形字母头像：用渐变底色 + 文字，不依赖外链图片
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.text, this.colorIndex = 0, this.size = 36, this.square = false});

  final String text;
  final int colorIndex;
  final double size;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.covers[colorIndex % AppColors.covers.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(square ? size * 0.28 : size),
      ),
      child: Text(
        text.isEmpty ? '?' : text.characters.first,
        style: appText(size: size * 0.44, weight: FontWeight.w700, color: Colors.white),
      ),
    );
  }
}

/// 封面右上角 Star 胶囊
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, required this.text, this.dark = true});

  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: dark ? AppColors.overlay : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 12, color: dark ? Colors.white : AppColors.amber),
          const SizedBox(width: 3),
          Text(text, style: appText(size: 11, weight: FontWeight.w700, color: dark ? Colors.white : AppColors.ink)),
        ],
      ),
    );
  }
}

/// 页面顶栏：返回圆钮 + 居中标题 + 右侧操作
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, this.title, this.showBack = true, this.onBack, this.leading, this.trailing, this.centerTitle = true});

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? leading;
  final Widget? trailing;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          if (leading != null)
            leading!
          else if (showBack)
            _CircleIconButton(icon: Icons.chevron_left_rounded, onTap: onBack ?? () => Navigator.of(context).maybePop(), label: '返回')
          else
            const SizedBox(width: 40),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Text(title!, textAlign: centerTitle ? TextAlign.center : TextAlign.left, style: AppTextStyles.h3),
          ),
          trailing ?? const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap, required this.label});

  final IconData icon;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.9), shape: BoxShape.circle, boxShadow: AppShadows.soft),
          child: Icon(icon, color: AppColors.ink, size: 24),
        ),
      ),
    );
  }
}

/// 通用圆形图标按钮（顶栏 / 卡片右上角）
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onTap, required this.label, this.size = 40, this.background, this.color, this.iconSize});

  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final double size;
  final Color? background;
  final Color? color;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: background ?? AppColors.surface.withValues(alpha: 0.9), shape: BoxShape.circle, boxShadow: AppShadows.soft),
          child: Icon(icon, size: iconSize ?? size * 0.52, color: color ?? AppColors.ink),
        ),
      ),
    );
  }
}

/// 空状态
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.emoji, required this.title, this.description, this.action});

  final String emoji;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text(title, style: AppTextStyles.bodyStrong, textAlign: TextAlign.center),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(description!, style: AppTextStyles.small, textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// 页头大标题（带可选副标题）
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.trailing, this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 12)});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h1),
                if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: AppTextStyles.small)],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
