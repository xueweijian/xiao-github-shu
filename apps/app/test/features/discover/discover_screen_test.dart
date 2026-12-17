import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/widgets/app_shell.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';
import 'package:gituncle/features/discover/presentation/discover_screen.dart';

void main() {
  testWidgets('DiscoverScreen 渲染出 RepoCard 与分类胶囊', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const DiscoverScreen())),
    );
    await tester.pump();

    expect(find.byType(RepoCard), findsWidgets);
    expect(find.byType(Pill), findsWidgets);
    expect(find.text('发现'), findsOneWidget);
  });

  testWidgets('DiscoverScreen 切换 FeedTab 后仍渲染卡片', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: const DiscoverScreen())),
    );
    await tester.pump();

    await tester.tap(find.text('关注'));
    await tester.pump();

    expect(find.byType(RepoCard), findsWidgets);
  });
}
