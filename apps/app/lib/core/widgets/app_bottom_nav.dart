import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// 底部悬浮胶囊 Tab（设计稿：发现 / 热榜 / ⊕发布 / 许愿池 / 我的）
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: Icons.explore_rounded, label: '发现'),
    (icon: Icons.local_fire_department_rounded, label: '热榜'),
    (icon: Icons.add_rounded, label: '发布'),
    (icon: Icons.auto_awesome_rounded, label: '许愿池'),
    (icon: Icons.person_rounded, label: '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: AppShadows.floating,
            border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: i == 2 ? _centerButton(i) : _navItem(i),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i) {
    final selected = currentIndex == i;
    final item = _items[i];
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(horizontal: selected ? 12 : 8, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? AppColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, size: 20, color: selected ? Colors.white : AppColors.inkTertiary),
                if (selected) ...[
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: appText(size: 12, weight: FontWeight.w700, color: Colors.white)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _centerButton(int i) {
    final selected = currentIndex == i;
    return Semantics(
      button: true,
      label: '发布',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: selected ? [AppColors.brand, AppColors.brandDeep] : [const Color(0xFF2A2D34), const Color(0xFF14161A)]),
              boxShadow: AppShadows.brandGlow,
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}
