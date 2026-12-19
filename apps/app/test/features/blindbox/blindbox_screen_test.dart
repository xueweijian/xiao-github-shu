import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/blindbox/presentation/blindbox_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('开盒后揭晓仓库名与详情入口', (tester) async {
    final container = ProviderContainer();
    final repo = container.read(blindboxProvider);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const BlindboxScreen()),
      ),
    );

    await tester.tap(find.text('开盒'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.textContaining(repo.name), findsWidgets);
    expect(find.text('去项目详情'), findsOneWidget);
  });

  testWidgets('开盒后展示「今日抽中」英雄卡：再抽一次与摸鱼指数五星', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final repo = container.read(blindboxProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: MaterialApp(home: const BlindboxScreen())),
    );

    await tester.tap(find.text('开盒'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('今日抽中：'), findsOneWidget);
    expect(find.textContaining(repo.titleZh), findsWidgets);
    expect(find.text('再抽一次'), findsOneWidget);
    expect(find.textContaining('摸鱼指数'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));

    await tester.tap(find.text('再抽一次'));
    await tester.pump();

    expect(find.text('去项目详情'), findsOneWidget);
  });

  testWidgets('吃瓜博物馆展示 3 条吃瓜卡，无围观演示按钮', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const BlindboxScreen()),
      ),
    );

    expect(find.text('GitHub 吃瓜博物馆'), findsOneWidget);
    expect(find.text('离谱整活：在 PDF 文件里成功运行 Doom'), findsOneWidget);
    expect(find.text('考古模式：从 80 行脚本到 5 万星的传奇'), findsOneWidget);
    expect(find.text('烂梗搬运：把 README 写成玄幻小说'), findsOneWidget);
    expect(find.text('围观'), findsNothing);
  });

  testWidgets('吃瓜博物馆最后一项可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const BlindboxScreen()),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('烂梗搬运：把 README 写成玄幻小说'), 200.0);
    await tester.pump();

    expect(find.text('烂梗搬运：把 README 写成玄幻小说'), findsOneWidget);
  });
}
