// 精简 UI 工具箱（Round-2 代码减半）：把 28 屏共有的样板收拢成短函数。
// 约定：页面里用 vgap/hgap/t/card/subPage/tabPage/chips/listOf 组装，不再手写 Scaffold/Column 样板。
// Round-3 性能：默认间距/分隔件提为 const 静态实例，减少 build 内 SizedBox 分配。
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import 'app_shell.dart';

const SizedBox _kDefaultVGap = SizedBox(height: AppSpacing.sm);
const SizedBox _kDefaultHGap = SizedBox(width: AppSpacing.sm);
const SizedBox _kDefaultGap = SizedBox(height: AppSpacing.sm);

/// 垂直间距（默认 8）
Widget vgap([double v = AppSpacing.sm]) => v == AppSpacing.sm ? _kDefaultVGap : SizedBox(height: v);

/// 水平间距（默认 8）
Widget hgap([double v = AppSpacing.sm]) => v == AppSpacing.sm ? _kDefaultHGap : SizedBox(width: v);

/// 单行省略文本
Widget t(String text, TextStyle style, {int? max = 1, TextAlign? align}) => Text(text, style: style, maxLines: max, overflow: max == null ? null : TextOverflow.ellipsis, textAlign: align);

/// 可伸缩单行省略文本（包一层 Expanded，放进 Row 用）
Widget et(String text, TextStyle style, {int max = 1}) => Expanded(child: t(text, style, max: max));

/// 竖排
Widget col(List<Widget> children, {CrossAxisAlignment align = CrossAxisAlignment.start, MainAxisAlignment main = MainAxisAlignment.start}) =>
    Column(crossAxisAlignment: align, mainAxisAlignment: main, mainAxisSize: MainAxisSize.min, children: children);

/// 横排
Widget row(List<Widget> children, {MainAxisAlignment main = MainAxisAlignment.start, CrossAxisAlignment align = CrossAxisAlignment.center}) =>
    Row(mainAxisAlignment: main, crossAxisAlignment: align, children: children);

/// 撑满剩余空间的横排（最常用的 Row）
Widget fill(Widget child) => Expanded(child: child);

/// 白色卡片 + 竖排内容（GlassCard + Column 的合体）
Widget card(List<Widget> children, {CrossAxisAlignment align = CrossAxisAlignment.start, EdgeInsets? padding, VoidCallback? onTap, Color? color}) =>
    GlassCard(padding: padding ?? const EdgeInsets.all(AppSpacing.md), onTap: onTap, color: color, child: col(children, align: align));

/// 二级页面脚手架：渐变底 + SafeArea + 顶栏 + 内容
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.body, this.trailing, this.onBack, this.padding, this.scroll = false, this.subtitle});

  final String title;
  final Widget body;
  final Widget? trailing;
  final VoidCallback? onBack;
  final EdgeInsetsGeometry? padding;

  /// true 时 body 放进 ListView（自动加 padding）
  final bool scroll;
  final String? subtitle;

  @override Widget build(BuildContext context) {
    final content = scroll ? ListView(padding: padding ?? const EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, AppSpacing.xxl), children: [body]) : body;
    return Scaffold( body: GradientBackground( child: SafeArea( child: Column( children: [ Padding( padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                child: AppTopBar(title: title, trailing: trailing, onBack: onBack), ),
              if (subtitle != null) Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 6), child: Align(alignment: Alignment.centerLeft, child: t(subtitle!, AppTextStyles.small, max: 2))),
              Expanded(child: content), ], ), ), ), );
  }
}

/// Tab 页脚手架：渐变底 + SafeArea(top) + 底部给悬浮底栏留 96
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.children, this.scroll = false, this.bottom = 96});

  final List<Widget> children;
  final bool scroll;
  final double bottom;

  @override Widget build(BuildContext context) {
    return Scaffold( body: GradientBackground( child: SafeArea( bottom: false, child: scroll ? ListView(padding: EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, bottom), children: children)
              : Column(children: [...children, SizedBox(height: bottom)]), ), ), );
  }
}

/// 标准滚动列表（带 8pt 间隔与页边距），Tab 页用 bottom: 96
Widget listOf(int count, Widget Function(BuildContext, int) item, {double bottom = 96, double top = 4, double gap = AppSpacing.sm}) {
  final separator = gap == AppSpacing.sm ? _kDefaultGap : SizedBox(height: gap);
  return ListView.separated(
      padding: EdgeInsets.fromLTRB(AppSpacing.page, top, AppSpacing.page, bottom), itemCount: count, separatorBuilder: (_, _) => separator, itemBuilder: item, );
}

/// 横向胶囊选择器（单选）
class ChipRow<T> extends StatelessWidget {
  const ChipRow({super.key, required this.values, required this.selected, required this.label, required this.onChanged, this.emoji, this.pad = const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 0)});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final String Function(T)? emoji;
  final ValueChanged<T> onChanged;
  final EdgeInsetsGeometry pad;

  @override Widget build(BuildContext context) {
    return SizedBox( height: 40, child: ListView.separated( scrollDirection: Axis.horizontal, padding: pad, itemCount: values.length, separatorBuilder: (_, _) => hgap(6), itemBuilder: (_, i) {
          final v = values[i];
          return Pill(label: label(v), emoji: emoji?.call(v), selected: v == selected, onTap: () => onChanged(v));
        }, ), );
  }
}

/// 小号灰字提示行
Widget hint(String text) => Padding(padding: const EdgeInsets.only(top: 4), child: t(text, AppTextStyles.tiny, max: 2));

/// 标签横向流式换行容器：`Wrap(spacing: 8, runSpacing: 8)`，按宽度自动折行多列。
/// 供各页面渲染标签集合；其他 agent 新页面请优先用本 helper，不要再用 Column 竖排标签。
///
/// [tags] 标签文案；[tone] 标签配色；[fontSize] 字号；[onTap] 可选点击回调（逐个标签同回调）。
Widget tagWrap(List<String> tags, {TagTone tone = TagTone.neutral, double fontSize = 11, VoidCallback? onTap}) => Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [for (final t in tags) TagPill(label: t, tone: tone, fontSize: fontSize, onTap: onTap)],
    );

/// 状态标签（成功/品牌/中性），用于「已加入 / 已申请 / 已助力」这类
Widget stateTag(bool done, String doneLabel, String todoLabel, {VoidCallback? onTodo, IconData? icon}) =>
    done ? TagPill(label: doneLabel, tone: TagTone.success) : Pill(label: todoLabel, icon: icon, onTap: onTodo, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), fontSize: 12);

/// 圆形 emoji 图标块（快捷入口/功能卡用）
Widget emojiTile(String emoji, {double size = 36, Color? bg}) => Container( width: size, height: size, alignment: Alignment.center,
      decoration: BoxDecoration(color: bg ?? AppColors.surfaceMuted, borderRadius: BorderRadius.circular(size * 0.3)), child: Text(emoji, style: TextStyle(fontSize: size * 0.5)), );

/// SnackBar 快捷方式
void toast(BuildContext context, String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1500)));
