import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/code_reader_screen.dart';

void main() {
  testWidgets('伴读页显示代码逐段解释文本', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion'))),
    );

    expect(
      find.text('先导入三个内部模块：流水线、Agent 工厂、配置类型。'),
      findsOneWidget,
    );
  });
}
