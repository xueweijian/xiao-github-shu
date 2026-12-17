import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/features/welcome/presentation/oauth_consent_screen.dart';

void main() {
  testWidgets('确认授权后写入 githubConnected 状态', (tester) async {
    final router = GoRouter(
      initialLocation: '/auth/github',
      routes: [
        GoRoute(path: '/auth/github', builder: (_, _) => const OAuthConsentScreen()),
        GoRoute(path: '/discover', builder: (_, _) => const Scaffold(body: Text('discover'))),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );

    expect(find.text('GitHub 授权'), findsOneWidget);
    await tester.tap(find.text('确认授权并登录'));
    await tester.pump();

    final container = ProviderScope.containerOf(tester.element(find.byType(OAuthConsentScreen)));
    expect(container.read(appStateProvider).githubConnected, isTrue);
  });
}
