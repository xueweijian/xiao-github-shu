import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/app/router.dart';
import 'package:gituncle/app/theme/tokens.dart';
import 'package:gituncle/core/widgets/app_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('点击消息后未读数减少', (tester) async {
    final router = createRouter(initialLocation: '/messages');
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('未读 3 条消息'), findsOneWidget);

    await tester.tap(find.byType(GlassCard).first);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('未读 2 条消息'), findsOneWidget);
  });
}
