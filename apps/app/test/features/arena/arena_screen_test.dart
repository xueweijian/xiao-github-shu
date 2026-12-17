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

    final voteButton = find.text('投 ${battle.left.name} 站队');
    expect(voteButton, findsOneWidget);

    await tester.ensureVisible(voteButton);
    await tester.pumpAndSettle();
    await tester.tap(voteButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('你已站队'), findsOneWidget);
  });
}
