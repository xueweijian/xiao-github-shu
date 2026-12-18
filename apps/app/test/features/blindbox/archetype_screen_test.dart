import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/blindbox/presentation/archetype_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('成分名片展示主称号', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const ArchetypeScreen()),
      ),
    );

    expect(find.text('AI 炼丹师 × 赛博仓鼠'), findsOneWidget);
    expect(find.text('生成分享图'), findsOneWidget);
  });

  testWidgets('成分标签胶囊文案完整可见，不被裁切', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const ArchetypeScreen()),
      ),
    );

    expect(find.text('#深夜逛开源'), findsOneWidget);
    expect(find.text('#AI重度用户'), findsOneWidget);
    expect(find.text('#工具收集癖'), findsOneWidget);
    expect(find.text('#自部署上瘾'), findsOneWidget);
  });

  testWidgets('成分占比三条进度条和为 100；含伪二维码绘制', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const ArchetypeScreen()),
      ),
    );

    expect(find.text('开源萌新'), findsOneWidget);
    expect(find.text('捡垃圾大师'), findsOneWidget);
    expect(find.text('卷王'), findsOneWidget);

    // 仅回收「成分明细」卡片内的三条百分比，之和 = 100
    final card = find.byKey(const ValueKey('archetype-bars'));
    final text = tester
        .widgetList<Text>(find.descendant(of: card, matching: find.byType(Text)))
        .map((w) => w.data ?? '')
        .join(' ');
    final actual = RegExp(r'(\d+)%').allMatches(text).map((m) => int.parse(m.group(1)!));
    expect(actual.length, 3);
    expect(actual.reduce((a, b) => a + b), 100);

    // 伪二维码 CustomPaint
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
