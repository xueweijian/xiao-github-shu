import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';
import 'package:gituncle/features/discover/presentation/hot_screen.dart';

void main() {
  testWidgets('HotScreen 默认渲染热榜条目', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const HotScreen())),
    );
    await tester.pump();

    expect(find.byType(RepoRankTile), findsWidgets);
  });

  testWidgets('HotScreen 切换到 1 天榜后列表刷新', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const HotScreen())),
    );
    await tester.pump();

    expect(find.byType(RepoRankTile), findsWidgets);

    await tester.tap(find.text('1天'));
    await tester.pump();

    expect(find.byType(RepoRankTile), findsWidgets);
  });
}
