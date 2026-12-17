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
    expect(find.text('MochiDiffusion'), findsOneWidget);
    expect(find.text('ruff'), findsOneWidget);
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
}
