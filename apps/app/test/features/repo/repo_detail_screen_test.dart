import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/repo/presentation/repo_detail_screen.dart';

void main() {
  testWidgets('封面下方展示轮播圆点指示器', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoDetailScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.byKey(const ValueKey('cover-dots')), findsOneWidget);
  });

  testWidgets('详情页显示标题与 Star 按钮，点击后切换 Star 状态', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoDetailScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.text('MochiDiffusion - 纯本地跑 AI 画图'), findsOneWidget);

    final starLabel = find.textContaining('★ Star ·');
    await tester.scrollUntilVisible(starLabel, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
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

  testWidgets('详情页避坑宝典卡片按部署门槛与协议给出提示', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoDetailScreen(repoId: 'mochidiffusion'))),
    );

    final tips = find.textContaining('避坑宝典');
    await tester.scrollUntilVisible(tips, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(tips, findsOneWidget);
    expect(find.textContaining('二次开发需注意开源传染性'), findsOneWidget);
  });

  testWidgets('详情页一键体验 Demo 按钮点击弹出演示提示', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: RepoDetailScreen(repoId: 'mochidiffusion'))),
    );

    final demo = find.textContaining('一键体验 Demo');
    await tester.scrollUntilVisible(demo, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(demo, findsOneWidget);

    await tester.tap(demo);
    await tester.pump();

    expect(find.text('Demo 已启动（演示环境）'), findsOneWidget);
  });
}
