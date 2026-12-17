import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/repo_detail_screen.dart';

void main() {
  testWidgets('详情页显示标题与 Star 按钮，点击后切换 Star 状态', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoDetailScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.text('MochiDiffusion - 纯本地跑 AI 画图'), findsOneWidget);

    final starLabel = find.textContaining('★ Star ·');
    await tester.scrollUntilVisible(starLabel, 200.0, scrollable: find.byType(Scrollable).first);
    expect(starLabel, findsOneWidget);

    await tester.tap(starLabel);
    await tester.pump();

    expect(find.textContaining('★ 已 Star ·'), findsOneWidget);
  });

  testWidgets('详情页 repoId 不存在显示空态', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoDetailScreen(repoId: 'not-a-repo'))),
    );

    expect(find.text('仓库不存在'), findsOneWidget);
  });
}
