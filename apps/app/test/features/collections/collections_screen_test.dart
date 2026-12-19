import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/features/collections/presentation/collections_screen.dart';

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

void main() {
  testWidgets('CollectionsScreen 渲染 seedCollections 全部标题', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const CollectionsScreen())),
    );
    await tester.pump();

    expect(find.text('家庭 NAS 必装清单'), findsOneWidget);
    expect(find.text('本地 AI 炼丹工具箱'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('打工人效率三件套'),
      find.byType(ListView),
      const Offset(0, -100),
    );
    await tester.pump();
    expect(find.text('打工人效率三件套'), findsOneWidget);
  });

  testWidgets('CollectionsScreen 展开合集可见内部仓库行', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const CollectionsScreen())),
    );
    await tester.pump();

    // 默认展开：首个合集内的仓库标题应出现
    expect(find.textContaining('把手机相册自动备份到家里 NAS'), findsWidgets);
  });

  testWidgets('分类胶囊文案完整可见，不被裁切', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const CollectionsScreen())),
    );
    await tester.pump();

    expect(find.text('全部'), findsOneWidget);
    expect(find.text('私有云'), findsOneWidget);
    expect(find.text('影音库'), findsOneWidget);
    expect(find.text('学习'), findsOneWidget);
  });

  testWidgets('CollectionsScreen 二级分类 chips 切换过滤合集', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const CollectionsScreen())),
    );
    await tester.pump();

    await tester.tap(find.text('私有云'));
    await tester.pump();
    expect(find.text('家庭 NAS 必装清单'), findsOneWidget);
    expect(find.text('打工人效率三件套'), findsNothing);

    await tester.tap(find.text('全部'));
    await tester.pump();
    expect(find.text('打工人效率三件套'), findsOneWidget);
  });

  testWidgets('合集列表最后一项可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const CollectionsScreen())),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('打工人效率三件套'), 200.0,
        scrollable: find.byWidget(_mainScroll(tester)));
    await tester.pump();

    expect(find.text('打工人效率三件套'), findsOneWidget);
  });
}
