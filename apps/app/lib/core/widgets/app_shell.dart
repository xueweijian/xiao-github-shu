// 基础 UI 组件：背景 / 卡片 / 胶囊 / 徽章 / 按钮 / 头像 / 顶栏 / 空态。
// Round-3 性能：build 内不再每次分配半透明 Color/Border/渐变；启用态按钮去掉 Opacity 层。
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

// 预计算常量：避免 build 内 withValues(alpha:) 每次新建 Color / Border。
// Round-8 iOS 26：内容层零玻璃 —— 纯白底 + 0.5px 发丝线，不再用厚白半透明叠层。
const Color _kCardSurface = Color(0xFFFFFFFF);
const Border _kCardBorder = Border.fromBorderSide(BorderSide(color: AppColors.hairline, width: 0.5));
const List<Color> _kButtonDefaultColors = [Color(0xFF2A2D34), Color(0xFF111318)];
const LinearGradient _kButtonDefaultGradient = LinearGradient(colors: _kButtonDefaultColors);

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, this.colors = AppColors.bgGradient, this.child});
  final List<Color> colors;
  final Widget? child;
  @override
  Widget build(BuildContext context) => DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)), child: child ?? const SizedBox.expand());
}

/// 白色大圆角卡片（设计稿最常用容器）。
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(AppSpacing.lg), this.margin = EdgeInsets.zero, this.radius = AppRadius.xl, this.color, this.border, this.onTap, this.shadow = true, this.clipBehavior = Clip.none});
  final Widget child;
  final EdgeInsetsGeometry padding, margin;
  final double radius;
  final Color? color;
  final BoxBorder? border;
  final VoidCallback? onTap;
  final bool shadow;
  final Clip clipBehavior;
  @override Widget build(BuildContext context) {
    final box = Container(margin: margin, padding: padding, decoration: BoxDecoration(color: color ?? _kCardSurface, borderRadius: BorderRadius.circular(radius), border: border ?? _kCardBorder, boxShadow: shadow ? AppShadows.hairline : null), child: child);
    if (onTap == null) return box;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), clipBehavior: clipBehavior, child: Material(color: Colors.transparent, child: InkWell(onTap: onTap, child: box)));
  }
}

/// 胶囊 chip：选中墨色实底白字；可带 emoji/icon/渐变。
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.selected = false, this.onTap, this.emoji, this.icon, this.colors, this.foreground, this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8), this.fontSize = 13, this.border = true});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? emoji;
  final IconData? icon;
  final List<Color>? colors;
  final Color? foreground;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final bool border;
  @override Widget build(BuildContext context) {
    final fg = foreground ?? (selected ? Colors.white : AppColors.ink);
    final chip = Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: padding,
      decoration: BoxDecoration(color: colors != null ? null : (selected ? AppColors.ink : AppColors.surface), gradient: colors == null ? null : LinearGradient(colors: colors!), borderRadius: BorderRadius.circular(AppRadius.pill), border: border && !selected && colors == null ? Border.all(color: AppColors.hairline, width: 0.5) : null),
      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
        if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 13, height: 1)), const SizedBox(width: 4)],
        if (icon != null) ...[Icon(icon, size: 15, color: fg), const SizedBox(width: 4)],
        // 固定行高占位，避免窄高胶囊里 CJK 字形按主字体度量塌缩被纵向裁切；
        // 用 Flexible 让文字在窄约束下可收缩（否则 Row 内不可收缩文本会溢出）。
        Flexible(child: SizedBox(height: 20, child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: appText(size: fontSize, weight: selected ? FontWeight.w700 : FontWeight.w500, color: fg)))),
      ]),
    );
    return onTap == null ? chip : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: chip);
  }
}

enum TagTone { neutral, brand, info, success, purple, dark }

/// 小标签：#AI / 已加入。
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.label, this.onTap, this.tone = TagTone.neutral, this.fontSize = 11});
  final String label;
  final VoidCallback? onTap;
  final TagTone tone;
  final double fontSize;

  static const Map<TagTone, (Color, Color)> _tones = {
    TagTone.neutral: (AppColors.surfaceMuted, AppColors.inkSecondary),
    TagTone.brand: (AppColors.brandSoft, AppColors.brandDeep),
    TagTone.info: (AppColors.infoSoft, AppColors.info),
    TagTone.success: (AppColors.successSoft, Color(0xFF15803D)),
    TagTone.purple: (AppColors.purpleSoft, AppColors.purple),
    TagTone.dark: (AppColors.ink, Colors.white),
  };

  @override Widget build(BuildContext context) {
    final (bg, fg) = _tones[tone]!;
    // 根因（Round-8）：早前 Container 带 `alignment: Alignment.center`，在 Wrap 给的
    // 松约束（maxWidth = 整行宽）下会撑满整行宽度再居中 → 每个标签独占一行竖排。
    // 修法：去掉 alignment，用 Row(min) 作为子节点把宽度收缩到内容宽度；minHeight 24
    // 仅保证纵向不裁切，Row 交叉居中替代 alignment 的纵向居中。
    final tag = Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
        Flexible(child: Text(label, style: appText(size: fontSize, weight: FontWeight.w600, color: fg), maxLines: 1, overflow: TextOverflow.ellipsis)),
      ]),
    );
    return onTap == null ? tag : GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: tag);
  }
}

/// 区块标题：左标题(+副标题) + 右侧操作。
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.trailing, this.padding = EdgeInsets.zero});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  @override Widget build(BuildContext context) => Padding(padding: padding, child: Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppTextStyles.h3), if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: AppTextStyles.small)]])),
    ?trailing, ]));
}

/// 主按钮：渐变胶囊。
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onTap, this.icon, this.emoji, this.colors = _kButtonDefaultColors, this.height = 52, this.enabled = true, this.loading = false, this.foreground = Colors.white, this.expand = true, this.trailing});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? emoji;
  final List<Color> colors;
  final double height;
  final bool enabled, loading, expand;
  final Color foreground;
  final Widget? trailing;
  @override Widget build(BuildContext context) {
    final ok = enabled && !loading && onTap != null;
    final gradient = identical(colors, _kButtonDefaultColors) ? _kButtonDefaultGradient : LinearGradient(colors: colors);
    final btn = Container(height: height, padding: const EdgeInsets.symmetric(horizontal: 22), decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(AppRadius.pill), boxShadow: ok ? AppShadows.floating : null), child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
      if (loading) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) else if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 16)) else if (icon != null) Icon(icon, size: 18, color: foreground),
      const SizedBox(width: 8), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.button.copyWith(color: foreground))), if (trailing != null) ...[const SizedBox(width: 8), trailing!], ]));
    // 启用态不再包 Opacity（opacity=1 仍会多挂一层 OpacityLayer）；仅禁用/加载态降透明度。
    if (!ok) return Opacity(opacity: 0.45, child: btn);
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: btn);
  }
}

/// 圆形字母头像（渐变底，不依赖外链图片）。
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.text, this.colorIndex = 0, this.size = 36, this.square = false});
  final String text;
  final int colorIndex;
  final double size;
  final bool square;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, alignment: Alignment.center, decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[colorIndex % AppColors.covers.length]), borderRadius: BorderRadius.circular(square ? size * 0.28 : size)), child: Text(text.isEmpty ? '?' : text.characters.first, style: appText(size: size * 0.44, weight: FontWeight.w700, color: Colors.white)));
}

/// 封面右上角 Star 胶囊。
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, required this.text, this.dark = true});
  final String text;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: dark ? AppColors.overlay : AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.pill)), child: Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.star_rounded, size: 12, color: dark ? Colors.white : AppColors.amber), const SizedBox(width: 3),
    Text(text, style: AppTextStyles.num.copyWith(fontSize: 11, color: dark ? Colors.white : AppColors.ink)), ]));
}

/// 圆形图标按钮。
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onTap, required this.label, this.size = 40, this.background, this.color, this.iconSize});
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final double size;
  final Color? background, color;
  final double? iconSize;
  @override
  Widget build(BuildContext context) => Semantics(button: true, label: label, child: GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: Container(width: size, height: size, decoration: BoxDecoration(color: background ?? AppColors.surface.withValues(alpha: 0.9), shape: BoxShape.circle, boxShadow: AppShadows.soft), child: Icon(icon, size: iconSize ?? size * 0.52, color: color ?? AppColors.ink))));
}

/// 页面顶栏：返回圆钮 + 居中标题 + 右侧操作。
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, this.title, this.showBack = true, this.onBack, this.leading, this.trailing, this.centerTitle = true});
  final String? title;
  final bool showBack, centerTitle;
  final VoidCallback? onBack;
  final Widget? leading, trailing;
  @override Widget build(BuildContext context) => SizedBox(height: 52, child: Row(children: [
    if (leading != null) leading! else if (showBack) RoundIconButton(icon: Icons.chevron_left_rounded, onTap: onBack ?? () => Navigator.of(context).maybePop(), label: '返回') else const SizedBox(width: 40),
    Expanded(child: title == null ? const SizedBox.shrink() : Text(title!, textAlign: centerTitle ? TextAlign.center : TextAlign.left, style: AppTextStyles.h3)), trailing ?? const SizedBox(width: 40),
  ]));
}

/// 空状态。
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.emoji, required this.title, this.description, this.action});
  final String emoji, title;
  final String? description;
  final Widget? action;
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Text(emoji, style: const TextStyle(fontSize: 40)), const SizedBox(height: 12), Text(title, style: AppTextStyles.bodyStrong, textAlign: TextAlign.center),
    if (description != null) ...[const SizedBox(height: 6), Text(description!, style: AppTextStyles.small, textAlign: TextAlign.center)], if (action != null) ...[const SizedBox(height: 16), action!],
  ])));
}

/// 页头大标题。
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.trailing, this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 12)});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  @override Widget build(BuildContext context) => Padding(padding: padding, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppTextStyles.h1), if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: AppTextStyles.small)]])),
    ?trailing, ]));
}
