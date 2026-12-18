import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/features/search/presentation/search_screen.dart';

void main() {
  testWidgets('SearchScreen 空输入展示热搜标签与入口', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const SearchScreen())),
    );
    await tester.pump();

    expect(find.text('热搜标签'), findsOneWidget);
    expect(find.text('Awesome 宝藏合集'), findsOneWidget);
  });

  testWidgets('SearchScreen 输入关键词后展示匹配结果', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const SearchScreen())),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'ruff');
    await tester.pump();

    expect(find.text('ruff'), findsWidgets);
  });

  testWidgets('SearchScreen 空输入展示社区求助广场，帮帮TA 弹出演示 toast', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const SearchScreen())),
    );
    await tester.pump();

    expect(find.text('社区求助广场'), findsOneWidget);
    expect(find.text('帮帮TA'), findsNWidgets(3));

    await tester.tap(find.text('帮帮TA').first);
    await tester.pump();

    expect(find.text('已接下求助（演示）'), findsOneWidget);
  });
}
