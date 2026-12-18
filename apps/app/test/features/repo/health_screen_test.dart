import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/health_screen.dart';

void main() {
  testWidgets('体检页显示总分与存活率、部署门槛徽章', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: HealthScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.text('75'), findsOneWidget);
    expect(find.textContaining('存活率'), findsOneWidget);
    expect(find.textContaining('部署门槛'), findsOneWidget);
  });

  testWidgets('体检页显示与同类项目对比区块', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: HealthScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.textContaining('同类对比'), findsOneWidget);
    expect(find.textContaining('68'), findsOneWidget);
  });
}
