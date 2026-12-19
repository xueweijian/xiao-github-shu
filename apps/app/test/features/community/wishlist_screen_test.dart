import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/features/community/presentation/wishlist_screen.dart';

GoRouter _router() => GoRouter(
      initialLocation: '/wishlist',
      routes: [
        GoRoute(path: '/wishlist', builder: (_, _) => const WishlistScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('settings-destination'))),
      ],
    );

void main() {
  testWidgets('只保留许愿池主列表，不再出现电子宠物 / 卷王榜 / 猎人榜', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    expect(find.text('许愿池'), findsWidgets);
    expect(find.text('电子宠物'), findsNothing);
    expect(find.text('卷王榜'), findsNothing);
    expect(find.text('猎人榜'), findsNothing);
  });

  testWidgets('未登录点 +1 助力 → 登录引导，不写入助力', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    final container = ProviderScope.containerOf(tester.element(find.byType(WishlistScreen)));
    expect(container.read(appStateProvider).isLoggedIn, isFalse);

    final support = find.text('+1 助力').first;
    await tester.ensureVisible(support);
    await tester.tap(support);
    await tester.pump();

    expect(find.text('登录后可助力愿望'), findsOneWidget);
    expect(container.read(appStateProvider).supportedWishIds, isEmpty);
    expect(find.text('已助力'), findsNothing);
  });

  testWidgets('已登录助力后按钮变为已助力', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    final container = ProviderScope.containerOf(tester.element(find.byType(WishlistScreen)));
    container.read(appStateProvider.notifier).loginWithPat(login: 'octocat', pat: 'ghp_x');
    await tester.pump();

    final support = find.text('+1 助力').first;
    await tester.ensureVisible(support);
    await tester.tap(support);
    await tester.pump();

    expect(find.text('已助力'), findsWidgets);
    expect(container.read(appStateProvider).supportedWishIds, isNotEmpty);
  });

  testWidgets('愿望状态 / 分类胶囊文案完整可见，不被裁切', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: _router())));

    expect(find.text('求立项'), findsWidgets);
    expect(find.text('有人立项'), findsOneWidget);
    expect(find.text('影音'), findsOneWidget);
    expect(find.text('整活'), findsOneWidget);
  });
}
