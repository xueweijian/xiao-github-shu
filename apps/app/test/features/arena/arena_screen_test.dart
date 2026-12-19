import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/features/arena/presentation/arena_screen.dart';

void main() {
  testWidgets('斗兽场渲染对战标题与 VS，投票后显示已站队', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ArenaScreen())));

    final battle = seedBattles.first;
    expect(find.text(battle.title), findsOneWidget);
    expect(find.text('VS'), findsWidgets);

    final voteButton = find.text('投 ${battle.left.name}');
    expect(voteButton, findsOneWidget);

    await tester.ensureVisible(voteButton);
    await tester.pumpAndSettle();
    await tester.tap(voteButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('你已站队'), findsOneWidget);
  });

  testWidgets('评论区发送观点后追加到本地列表', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ArenaScreen())));

    await tester.enterText(find.byType(TextField).first, '我站左边，理由充分');
    await tester.ensureVisible(find.text('发送').first);
    await tester.pump();
    await tester.tap(find.text('发送').first);
    await tester.pump();

    expect(find.text('我站左边，理由充分'), findsOneWidget);
    expect(find.textContaining('条观点'), findsWidgets);
  });

  testWidgets('首场 PK 展示种子评论，不出现写死模板套话', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ArenaScreen())));

    final first = seedBattles.first;
    for (final c in first.comments) {
      expect(find.text(c.text), findsOneWidget, reason: '种子评论未渲染：${c.text}');
    }

    // 禁止写死模板文案「多端同步无感」
    expect(find.textContaining('多端同步无感'), findsNothing);
  });
}
