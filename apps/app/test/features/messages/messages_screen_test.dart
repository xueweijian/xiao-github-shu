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

  testWidgets('分类 Tab 按类型过滤；未读统计卡展示各类型未读数', (tester) async {
    final router = createRouter(initialLocation: '/messages');
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // 四张未读统计卡：新星 / PR / 发版 / 其他
    expect(find.byKey(const ValueKey('stat-新星')), findsOneWidget);
    expect(find.byKey(const ValueKey('stat-PR')), findsOneWidget);
    expect(find.byKey(const ValueKey('stat-发版')), findsOneWidget);
    expect(find.byKey(const ValueKey('stat-其他')), findsOneWidget);

    // 切到 PR 分类，只保留 PR 消息
    await tester.tap(find.text('🛠PR'));
    await tester.pump();

    expect(find.text('你 Star 的仓库有新 PR 等你评审'), findsOneWidget);
    expect(find.text('新星速递：今日涨星 +590'), findsNothing);
    expect(find.text('你关注的项目发布了新版本'), findsNothing);
  });
}
