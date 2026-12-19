import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';
import 'package:gituncle/features/profile/presentation/profile_screen.dart';

GoRouter _router() => GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('settings-destination'))),
      ],
    );

void main() {
  testWidgets('未登录：显示未登录占位，Star 计数读真实长度为 0，无伪造昵称', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    expect(find.text('未登录'), findsOneWidget);
    expect(find.text('小 github 叔'), findsNothing);
    expect(find.text('@geek_user'), findsNothing);
    expect(find.text('登录后展示你的贡献热力图'), findsOneWidget);

    final blocks = tester.widgetList<StatBlock>(find.byType(StatBlock)).toList();
    final star = blocks.firstWhere((b) => b.label == 'Star');
    final follow = blocks.firstWhere((b) => b.label == '关注');
    expect(star.value, '0');
    expect(follow.value, '0');
  });

  testWidgets('九宫格保留原有入口并补许愿池 / 发布', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    expect(find.text('Star 宝库'), findsOneWidget);
    expect(find.text('宝藏博主'), findsOneWidget);
    expect(find.text('许愿池'), findsOneWidget);
    expect(find.text('发布'), findsOneWidget);
    expect(find.text('GitUncle v0.1.0 · Flutter'), findsOneWidget);
  });

  testWidgets('未登录点击大事订阅开关 → 登录引导，开关状态保持不变', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));
    await tester.pump();

    final sw = find.byType(Switch).first;
    expect(tester.widget<Switch>(sw).value, isTrue);

    await tester.tap(sw);
    await tester.pump();

    expect(find.text('登录后可订阅大事推送'), findsOneWidget);
    expect(tester.widget<Switch>(sw).value, isTrue);
  });

  testWidgets('已登录：展示 @login 与示例热力图，Star 计数来自真实集合', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    final container = ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)));
    container.read(appStateProvider.notifier).loginWithPat(login: 'octocat', name: 'Octo', pat: 'ghp_x');
    await tester.pump();

    expect(find.text('@octocat'), findsOneWidget);
    expect(find.text('登录后展示你的贡献热力图'), findsNothing);
    expect(find.text('示例热力图 · 同步 GitHub 后展示真实贡献'), findsOneWidget);

    expect(container.read(starredReposProvider).length, 0);
  });
}
