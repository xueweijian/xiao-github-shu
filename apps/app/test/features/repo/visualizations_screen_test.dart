import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/visualizations_screen.dart';

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

void main() {
  testWidgets('可视化页默认展示 MCP 配置，切换到字体预览后有内容', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: VisualizationsScreen())),
    );

    expect(find.text('一键复制 MCP 配置 JSON'), findsOneWidget);

    await tester.tap(find.text('字体预览'));
    await tester.pump();

    expect(find.text('Maple Mono'), findsOneWidget);
  });

  testWidgets('可视化卡片可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: VisualizationsScreen())),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('一键复制 MCP 配置 JSON'), 200.0,
        scrollable: find.byWidget(_mainScroll(tester)));
    await tester.pump();

    expect(find.text('一键复制 MCP 配置 JSON'), findsOneWidget);
  });

  testWidgets('3D 模型卡片可拖拽旋转并显示当前角度', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: VisualizationsScreen())),
    );

    await tester.tap(find.text('3D 模型'));
    await tester.pump();

    expect(find.textContaining('拖动预览'), findsOneWidget);
    await tester.drag(find.byType(CustomPaint).first, const Offset(120, 0));
    await tester.pump();

    expect(find.textContaining('转向'), findsOneWidget);
  });
}
