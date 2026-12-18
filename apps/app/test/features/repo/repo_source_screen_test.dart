import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/repo/presentation/repo_source_screen.dart';

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

Widget _wrap(String repoId) => ProviderScope(
      overrides: [repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(error: Exception('offline')))],
      child: MaterialApp(home: RepoSourceScreen(repoId: repoId)),
    );

void main() {
  testWidgets('源码页发送评论后评论出现在列表中', (tester) async {
    await tester.pumpWidget(_wrap('openmtp'));
    await tester.pump();

    const text = '测试评论：楼下接好';
    await tester.enterText(find.byType(TextField).last, text);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    await tester.scrollUntilVisible(find.text(text), 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    expect(find.text(text), findsOneWidget);
  });

  testWidgets('评论区可按最新/最热切换排序', (tester) async {
    await tester.pumpWidget(_wrap('openmtp'));
    await tester.pump();

    // c1 赞 23（较早），c2 赞 11（最新）
    final hot = find.textContaining('M3 的机器上终于不用再装');
    final latest = find.textContaining('飞牛 NAS 上装了个 Docker 版');

    await tester.scrollUntilVisible(find.text('最热'), 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    await tester.tap(find.text('最热'));
    await tester.pump();
    await tester.scrollUntilVisible(hot, 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    await tester.scrollUntilVisible(latest, 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    expect(tester.getRect(hot).top < tester.getRect(latest).top, true);

    await tester.scrollUntilVisible(find.text('最新'), 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    await tester.tap(find.text('最新'));
    await tester.pump();
    await tester.scrollUntilVisible(latest, 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    await tester.scrollUntilVisible(hot, 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    expect(tester.getRect(latest).top < tester.getRect(hot).top, true);
  });
}
