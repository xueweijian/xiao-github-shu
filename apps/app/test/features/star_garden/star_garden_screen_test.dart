import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/features/star_garden/presentation/star_garden_screen.dart';

void main() {
  testWidgets('Star 宝库按分组展示已 Star 仓库', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(appStateProvider.notifier).toggleStar('mochidiffusion');
    container.read(appStateProvider.notifier).toggleStar('ruff');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: StarGardenScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('AI 自动归类你的 Star'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('MochiDiffusion'), 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(find.text('MochiDiffusion'), findsOneWidget);
    expect(find.text('ruff'), findsOneWidget);
  });

  testWidgets('智能文件夹四张分组卡展示分类与计数，点击按分类过滤', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(appStateProvider.notifier).toggleStar('mochidiffusion');
    container.read(appStateProvider.notifier).toggleStar('ruff');

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MaterialApp(home: StarGardenScreen())),
    );
    await tester.pump();

    expect(find.text('AI 炼丹神器'), findsOneWidget);
    expect(find.text('NAS 自部署'), findsOneWidget);
    expect(find.text('摸鱼效率工具'), findsOneWidget);
    expect(find.text('已进 ICU 停更预警'), findsOneWidget);
    expect(find.text('最近更新 · Changelog 省流快报'), findsOneWidget);

    await tester.tap(find.text('AI 炼丹神器'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('MochiDiffusion'), 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(find.text('MochiDiffusion'), findsOneWidget);
    expect(find.text('ruff'), findsNothing);
  });

  testWidgets('Star 数以 k 格式化展示', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(appStateProvider.notifier).toggleStar('mochidiffusion');

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MaterialApp(home: StarGardenScreen())),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('8k'), 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(find.text('8k'), findsOneWidget);
  });

  testWidgets('空态展示去发现页入口', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: StarGardenScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('还没有 Star 仓库'), findsOneWidget);
    expect(find.text('去发现页逛逛'), findsOneWidget);
  });

  testWidgets('空态下方展示示例归类并标注「示例」', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: StarGardenScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('示例归类'), findsOneWidget);
    expect(find.text('openmtp'), findsOneWidget);
    expect(find.text('示例'), findsWidgets);
  });
}
