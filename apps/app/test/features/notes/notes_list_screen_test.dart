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
}
