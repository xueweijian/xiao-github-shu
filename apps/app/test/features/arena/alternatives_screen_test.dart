import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/features/arena/presentation/alternatives_screen.dart';

void main() {
  testWidgets('平替页渲染全部映射，输入关键词后过滤结果', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: AlternativesScreen())));

    expect(find.textContaining(seedAlternatives.first.paidName), findsWidgets);
    expect(find.textContaining('Notion'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'photoshop');
    await tester.pump();

    expect(find.textContaining('syncthing'), findsOneWidget);
    expect(find.textContaining('Notion'), findsNothing);
  });

  testWidgets('热门平替标签点击填入搜索框并过滤', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: AlternativesScreen())));

    await tester.tap(find.text('Photoshop'));
    await tester.pump();

    expect(find.textContaining('syncthing'), findsOneWidget);
    expect(find.textContaining('Notion'), findsNothing);
  });
}
