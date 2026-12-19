import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/notes/presentation/notes_list_screen.dart';

void main() {
  testWidgets('笔记列表展示种子笔记标题', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: NotesListScreen())));

    expect(find.text('MochiDiffusion 本地出图笔记'), findsOneWidget);
    expect(find.text('给爸妈家搭 NAS 相册'), findsOneWidget);
    expect(find.text('只有你能看见'), findsOneWidget);
  });

  testWidgets('分类频道胶囊可按源码解析 / 部署日记 / 代码片段过滤笔记', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: NotesListScreen())));

    expect(find.text('全部笔记'), findsOneWidget);
    expect(find.text('源码解析'), findsOneWidget);
    expect(find.text('部署日记'), findsOneWidget);
    expect(find.text('灵感碎片'), findsOneWidget);
    expect(find.text('代码片段'), findsOneWidget);

    await tester.tap(find.text('部署日记'));
    await tester.pump();
    expect(find.text('给爸妈家搭 NAS 相册'), findsOneWidget);
    expect(find.text('MochiDiffusion 本地出图笔记'), findsNothing);

    await tester.tap(find.text('源码解析'));
    await tester.pump();
    expect(find.text('MochiDiffusion 本地出图笔记'), findsOneWidget);

    await tester.tap(find.text('代码片段'));
    await tester.pump();
    expect(find.text('周末给旧安卓机倒照片'), findsOneWidget);
  });

  testWidgets('笔记卡片底部展示私密标记与字数', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: NotesListScreen())));

    expect(find.textContaining('私密'), findsWidgets);
    expect(find.textContaining('字'), findsWidgets);
  });

  testWidgets('搜索框按标题 / 标签过滤笔记', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: NotesListScreen())));

    await tester.enterText(find.byType(TextField), 'NAS');
    await tester.pump();

    expect(find.text('给爸妈家搭 NAS 相册'), findsOneWidget);
    expect(find.text('MochiDiffusion 本地出图笔记'), findsNothing);
  });

  testWidgets('列表预览不暴露 Markdown 粗体 / 反引号原始符号', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: NotesListScreen())));

    expect(find.textContaining('**'), findsNothing);
    expect(find.textContaining('`'), findsNothing);
    // 清洗后正文关键词仍可见
    expect(find.textContaining('提示词先写构图'), findsOneWidget);
  });
}
