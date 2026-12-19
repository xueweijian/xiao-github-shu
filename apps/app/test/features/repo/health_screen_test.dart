import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/repo/presentation/health_screen.dart';

void main() {
  testWidgets('体检页显示总分与存活率、部署门槛徽章', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: HealthScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.text('75'), findsOneWidget);
    expect(find.textContaining('存活率'), findsOneWidget);
    expect(find.textContaining('部署门槛'), findsOneWidget);
    // 徽章胶囊完整文案可见，不被纵向裁切
    expect(find.textContaining('生龙活虎'), findsOneWidget);
    expect(find.textContaining('小白双击可用'), findsOneWidget);
  });

  testWidgets('体检页显示与同类项目对比区块', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: HealthScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.textContaining('同类对比'), findsOneWidget);
    expect(find.textContaining('68'), findsOneWidget);
  });

  testWidgets('体检页最后一条建议可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: HealthScreen(repoId: 'mochidiffusion'))),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(HealthScreen)));
    final report = container.read(healthReportProvider('mochidiffusion'));

    await tester.scrollUntilVisible(find.text(report!.verdict), 200.0);
    await tester.pump();

    expect(find.text(report.verdict), findsOneWidget);
  });
}
