import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/visualizations_screen.dart';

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
}
