import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/profile/presentation/profile_screen.dart';

void main() {
  testWidgets('统计行标签与设计一致：关注 / 粉丝 / Star / 私人笔记', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ProfileScreen())));

    expect(find.text('关注'), findsOneWidget);
    expect(find.text('粉丝'), findsOneWidget);
    expect(find.text('私人笔记'), findsOneWidget);
    expect(find.text('连击天数'), findsNothing);
    expect(find.text('我的私人笔记 & 收藏夹'), findsOneWidget);
  });

  testWidgets('我的页展示用户名与快捷入口', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ProfileScreen())));

    expect(find.text('小 github 叔'), findsOneWidget);
    expect(find.text('私密笔记'), findsOneWidget);
    expect(find.text('宝藏博主'), findsOneWidget);
    expect(find.text('GitUncle v0.1.0 · Flutter'), findsOneWidget);
  });

  testWidgets('我的页大事订阅三个开关可本地切换', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ProfileScreen())));
    await tester.pump();

    expect(find.text('宝藏博主发新项目'), findsOneWidget);
    expect(find.text('我 Star 的项目发版'), findsOneWidget);
    expect(find.text('关注项目冲上热榜'), findsOneWidget);
    expect(find.text('只推大事，不刷屏'), findsOneWidget);

    final sw = find.byType(Switch).first;
    expect(tester.widget<Switch>(sw).value, isTrue);
    await tester.tap(sw);
    await tester.pump();
    expect(tester.widget<Switch>(sw).value, isFalse);
  });
}
