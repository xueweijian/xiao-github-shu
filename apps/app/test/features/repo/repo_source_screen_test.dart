import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/repo_source_screen.dart';

void main() {
  testWidgets('源码页发送评论后评论出现在列表中', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoSourceScreen(repoId: 'openmtp'))),
    );

    const text = '测试评论：楼下接好';
    await tester.enterText(find.byType(TextField).last, text);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    await tester.scrollUntilVisible(find.text(text), 200.0, scrollable: find.byType(Scrollable).first);
    expect(find.text(text), findsOneWidget);
  });
}
