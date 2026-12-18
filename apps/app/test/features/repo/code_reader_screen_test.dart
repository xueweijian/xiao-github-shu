import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/code_reader_screen.dart';

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

void main() {
  testWidgets('伴读页显示代码逐段解释文本', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion'))),
    );

    final target = find.text('先导入三个内部模块：流水线、Agent 工厂、配置类型。');
    await tester.drag(find.byWidget(_mainScroll(tester)), const Offset(0, -250));
    await tester.pump();
    expect(target, findsOneWidget);
  });

  testWidgets('代码块上方显示 AI 一句话总结卡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.text('AI 一句话总结'), findsOneWidget);
    expect(find.textContaining('MochiDiffusion'), findsOneWidget);
  });
}
