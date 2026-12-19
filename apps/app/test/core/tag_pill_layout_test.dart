// P1-6 根因回归：TagPill 不得在 Wrap 给的松约束下撑满整行宽度。
//
// 根因：早前 `Container(alignment: Alignment.center)` 在 Wrap 的 loose constraints
// （maxWidth = 整行宽）下会撑满整行再居中 → 每个标签独占一行、竖排排列。
// 修法：去掉 alignment，Row(mainAxisSize: min) 把宽度收缩到内容宽度。
// 本用例断言：3 个标签宽度之和 < 200，且 top dy 相同（同一行）。
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/widgets/app_shell.dart';

void main() {
  testWidgets('Wrap 内 3 个 TagPill 收缩到内容宽度、同一行排列（不竖排）', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Wrap(
          spacing: 8,
          children: [TagPill(label: 'AI'), TagPill(label: '绘画'), TagPill(label: 'mac')],
        ),
      ),
    ));

    final pills = find.byType(TagPill);
    expect(pills, findsNWidgets(3));

    double sumWidth = 0;
    double? rowTop;
    for (var i = 0; i < 3; i++) {
      final rect = tester.getRect(pills.at(i));
      sumWidth += rect.width;
      rowTop ??= rect.top;
      expect(rect.top, rowTop, reason: '第 $i 个标签不在同一行（疑似竖排）');
    }
    expect(sumWidth, lessThan(200), reason: '标签宽度之和 $sumWidth 撑满了整行');
  });
}
