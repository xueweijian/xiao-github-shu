// Round-8 iOS 26 悬浮玻璃底栏：4 个等宽 Tab（发现 / 热榜 / 收藏 / 我的）+ 右侧独立圆形搜索球。
// 玻璃材质：BackdropFilter 高斯模糊 + white @55% 填充 + 渐变高光内描边 + 极轻投影。
// 选中态不再用黑色实心胶囊，改为浅色轻胶囊 + ink 图标/文字，切换带轻量弹簧感。
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap, this.onSearch});

  /// 索引映射：0 发现 / 1 热榜 / 2 收藏 / 3 我的。
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onSearch;

  static const _items = [(Icons.explore_rounded, '发现'), (Icons.local_fire_department_rounded, '热榜'), (Icons.bookmark_rounded, '收藏'), (Icons.person_rounded, '我的')];

  // white @55% → 0x8CFFFFFF；高光白 @0.55 → 0x8CFFFFFF（描边）。
  static const Color _kGlassFill = Color(0x8CFFFFFF);
  static const Color _kGlassBorder = Color(0x99FFFFFF);
  static const Color _kSelectedTint = Color(0x14000000);
  static const LinearGradient _kHighlightBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xE6FFFFFF), Color(0x26FFFFFF)],
  );
  static const List<BoxShadow> _kGlassShadow = [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 6))];
  static const double _kPillRadius = 28;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(children: [
        Expanded(child: _glassPill()),
        const SizedBox(width: 12),
        _searchBall(),
      ]),
    ),
  );

  Widget _glassPill() {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(_kPillRadius), boxShadow: _kGlassShadow),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kPillRadius),
        clipBehavior: Clip.antiAlias,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: _kHighlightBorder, borderRadius: BorderRadius.circular(_kPillRadius)),
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: DecoratedBox(
                decoration: BoxDecoration(color: _kGlassFill, borderRadius: BorderRadius.circular(_kPillRadius - 1)),
                child: SizedBox(
                  height: 62,
                  child: Row(children: [for (var i = 0; i < _items.length; i++) Expanded(child: _tab(i))]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchBall() => Semantics(
    button: true,
    label: '搜索',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSearch,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _kGlassFill,
          border: Border.all(color: _kGlassBorder, width: 0.5),
          boxShadow: _kGlassShadow,
        ),
        child: const Icon(Icons.search_rounded, size: 22, color: AppColors.ink),
      ),
    ),
  );

  Widget _tab(int i) {
    final selected = currentIndex == i;
    final (icon, label) = _items[i];
    final fg = selected ? AppColors.ink : AppColors.inkTertiary;
    return Semantics(button: true, selected: selected, label: label, child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(i),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: selected ? _kSelectedTint : Colors.transparent, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AnimatedScale(
                scale: selected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Icon(icon, size: 20, color: fg),
              ),
              const SizedBox(height: 2),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: appText(size: 10, weight: selected ? FontWeight.w700 : FontWeight.w500, color: fg)),
            ]),
          ),
        ),
      ),
    ));
  }
}
