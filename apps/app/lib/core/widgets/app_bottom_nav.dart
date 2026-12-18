// 底部悬浮胶囊 Tab：发现 / 热榜 / ⊕发布 / 许愿池 / 我的
// Round-3 性能：渐变/半透明底色提为静态常量，减少 build 内分配。
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [(Icons.explore_rounded, '发现'), (Icons.local_fire_department_rounded, '热榜'), (Icons.add_rounded, '发布'), (Icons.auto_awesome_rounded, '许愿池'), (Icons.person_rounded, '我的')];
  // 底栏底色 white @0.96 → 0xF5FFFFFF；白边 @0.90 → 0xE6FFFFFF。
  static const Color _kBarBackground = Color(0xF5FFFFFF);
  static const Border _kBarBorder = Border.fromBorderSide(BorderSide(color: Color(0xE6FFFFFF)));
  static const LinearGradient _kCenterDefault = LinearGradient(colors: [Color(0xFF2A2D34), Color(0xFF14161A)]);
  static const LinearGradient _kCenterActive = LinearGradient(colors: [AppColors.brand, AppColors.brandDeep]);

  @override Widget build(BuildContext context) => SafeArea( top: false, child: Padding( padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: Container( height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(color: _kBarBackground, borderRadius: BorderRadius.circular(AppRadius.pill), boxShadow: AppShadows.floating, border: _kBarBorder),
            child: Row(children: [for (var i = 0; i < _items.length; i++) Expanded(child: i == 2 ? _center(i) : _item(i))]), ), ), );

  Widget _tap(int i, String label, Widget child, {bool selected = false}) => Semantics( button: true, selected: selected, label: label,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => onTap(i), child: Center(child: child)), );

  Widget _item(int i) {
    final selected = currentIndex == i;
    final (icon, label) = _items[i];
    return _tap( i, label, AnimatedContainer( duration: const Duration(milliseconds: 180), padding: EdgeInsets.symmetric(horizontal: selected ? 12 : 8, vertical: 7),
        decoration: BoxDecoration(color: selected ? AppColors.ink : Colors.transparent, borderRadius: BorderRadius.circular(AppRadius.pill)), child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 20, color: selected ? Colors.white : AppColors.inkTertiary),
          if (selected) ...[const SizedBox(width: 4), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: appText(size: 12, weight: FontWeight.w700, color: Colors.white)))],
        ]), ), selected: selected, );
  }

  Widget _center(int i) => _tap( i, '发布', Container( width: 44, height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: currentIndex == i ? _kCenterActive : _kCenterDefault, boxShadow: AppShadows.brandGlow),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 26), ), );
}
