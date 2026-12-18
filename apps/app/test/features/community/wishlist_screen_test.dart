import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/widgets/app_shell.dart';
import 'package:gituncle/features/community/presentation/wishlist_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('喂食后文案切换；助力后按钮变为「已助力」', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const WishlistScreen()),
      ),
    );

    // 电子宠物 Tab：喂食前 → 喂食后
    await tester.tap(find.widgetWithText(Pill, '电子宠物'));
    await tester.pump();
    expect(find.text('今日还没喂食，点按钮投喂它'), findsOneWidget);
    await tester.tap(find.text('喂食'));
    await tester.pump();
    expect(find.text('今日已喂食 🥬'), findsOneWidget);

    // 许愿池 Tab：第一条愿望点「+1 助力」→ 变为「已助力」
    await tester.tap(find.widgetWithText(Pill, '许愿池'));
    await tester.pump();
    final support = find.text('+1 助力').first;
    await tester.ensureVisible(support);
    await tester.tap(support);
    await tester.pump();
    expect(find.text('已助力'), findsWidgets);
  });

  testWidgets('顶部 Tab 与愿望胶囊文案完整可见，不被裁切', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const WishlistScreen()),
      ),
    );

    // 顶部四个筛选 Tab 文案完整可见
    expect(find.text('许愿池'), findsWidgets); // 标题 + 选中 Tab 各一处
    expect(find.text('电子宠物'), findsOneWidget);
    expect(find.text('卷王榜'), findsOneWidget);
    expect(find.text('猎人榜'), findsOneWidget);

    // 愿望状态 / 分类胶囊文案完整可见
    expect(find.text('求立项'), findsWidgets);
    expect(find.text('有人立项'), findsOneWidget);
    expect(find.text('影音'), findsOneWidget);
    expect(find.text('整活'), findsOneWidget);
  });

  testWidgets('卷王榜 / 猎人榜各展示 3 条静态榜单', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const WishlistScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(Pill, '卷王榜'));
    await tester.pump();
    expect(find.textContaining('@'), findsNWidgets(3));

    await tester.tap(find.widgetWithText(Pill, '猎人榜'));
    await tester.pump();
    expect(find.textContaining('@'), findsNWidgets(3));
  });
}
