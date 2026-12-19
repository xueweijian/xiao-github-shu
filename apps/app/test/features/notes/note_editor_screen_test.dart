import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/notes/presentation/note_editor_screen.dart';

void main() {
  testWidgets('新建笔记保存后笔记数 +1', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/notes/editor',
      routes: [
        GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('notes'))),
        GoRoute(path: '/notes/editor', builder: (_, _) => const NoteEditorScreen()),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.enterText(find.byType(TextField).first, '测试标题');
    await tester.enterText(find.byType(TextField).at(1), 'AI, 待试');
    await tester.enterText(find.byType(TextField).last, '测试正文');
    expect(find.text('保存'), findsOneWidget, reason: '编辑器只保留一个保存按钮');
    await tester.tap(find.text('保存').first);
    await tester.pump();

    expect(container.read(notesProvider).length, 4);
  });

  testWidgets('粗体按钮在光标处插入 **粗体** 标记', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: NoteEditorScreen())));

    await tester.tap(find.bySemanticsLabel('粗体'));
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField).last);
    expect(field.controller!.text, '**粗体**');
  });
}
