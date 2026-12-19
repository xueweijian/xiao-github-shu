import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/features/welcome/presentation/oauth_consent_screen.dart';

void main() {
  testWidgets('PAT 引导页展示生成步骤与前往设置按钮，不含伪造授权文案', (tester) async {
    final router = GoRouter(
      initialLocation: '/auth/github',
      routes: [
        GoRoute(path: '/auth/github', builder: (_, _) => const OAuthConsentScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('settings-destination'))),
      ],
    );

    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: router)));

    expect(find.text('用 PAT 登录 GitHub'), findsOneWidget);
    expect(find.textContaining('Personal access tokens'), findsOneWidget);
    expect(find.textContaining('ghp_'), findsOneWidget);
    // 不再有伪造的 OAuth 账户与授权成功按钮。
    expect(find.text('@geek_user'), findsNothing);
    expect(find.text('确认授权并登录'), findsNothing);
  });

  testWidgets('点击前往设置页粘贴 PAT 跳转到 /settings', (tester) async {
    final router = GoRouter(
      initialLocation: '/auth/github',
      routes: [
        GoRoute(path: '/auth/github', builder: (_, _) => const OAuthConsentScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('settings-destination'))),
      ],
    );

    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: router)));

    await tester.tap(find.text('前往设置页粘贴 PAT'));
    await tester.pumpAndSettle();

    expect(find.text('settings-destination'), findsOneWidget);
  });
}
