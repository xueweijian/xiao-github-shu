import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/community/presentation/team_up_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('点「申请加入」后变为「已申请」', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const TeamUpScreen()),
      ),
    );

    final join = find.text('申请加入').first;
    await tester.ensureVisible(join);
    await tester.tap(join);
    await tester.pump();

    expect(find.text('已申请'), findsWidgets);
  });

  testWidgets('求贤帖列表展示种子帖子，无演示 Issue 入口', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const TeamUpScreen()),
      ),
    );

    expect(find.text('菜谱收藏夹'), findsOneWidget);
    expect(find.text('Markdown 周报生成器'), findsOneWidget);
    expect(find.text('查看 Issue'), findsNothing);
  });
}
