import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';
import 'package:gituncle/features/profile/presentation/profile_screen.dart';
import 'package:gituncle/features/repo/presentation/repo_detail_screen.dart';

void main() {
  testWidgets('Star 在详情页顶部 CTA、底栏与个人中心计数三处同步', (tester) async {
    final router = GoRouter(
      initialLocation: '/repo/mochidiffusion',
      routes: [
        GoRoute(path: '/repo/:id', builder: (_, s) => RepoDetailScreen(repoId: s.pathParameters['id']!)),
        GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      ],
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(error: Exception('offline')))],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();

    final container = ProviderScope.containerOf(tester.element(find.byType(RepoDetailScreen)));
    // 已登录态下 Star 才会写入状态；未登录仅弹登录引导。
    container.read(appStateProvider.notifier).loginWithPat(login: 'octocat', pat: 'ghp_x');
    await tester.pump();

    expect(container.read(starredReposProvider).length, 0);

    final starLabel = find.textContaining('★ Star ·');
    await tester.scrollUntilVisible(starLabel, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(starLabel);
    await tester.pump();

    // 顶部 CTA 与底栏同源。
    expect(container.read(appStateProvider).starredIds, contains('mochidiffusion'));
    expect(find.textContaining('★ 已 Star ·'), findsOneWidget);
    expect(find.text('已 Star'), findsOneWidget);
    expect(container.read(starredReposProvider).length, 1);

    // 个人中心：Star 计数从 0 变 1。
    router.push('/profile');
    await tester.pumpAndSettle();

    final blocks = tester.widgetList<StatBlock>(find.byType(StatBlock)).toList();
    final starBlock = blocks.firstWhere((b) => b.label == 'Star');
    expect(starBlock.value, '1');
    expect(container.read(starredReposProvider).length, 1);
  });
}
