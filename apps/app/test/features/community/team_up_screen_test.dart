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

  testWidgets('悬赏 Issue 卡展示赏金；查看 Issue 按钮弹演示 toast', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const TeamUpScreen()),
      ),
    );

    expect(find.textContaining('悬赏 Issue'), findsOneWidget);
    expect(find.textContaining('¥'), findsWidgets);

    await tester.tap(find.text('查看 Issue'));
    await tester.pump();

    expect(find.text('已打开 Issue（演示）'), findsOneWidget);
  });
}
