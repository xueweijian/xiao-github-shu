import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/features/publish/presentation/publish_select_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('未连接时展示去授权引导', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishSelectScreen()),
      ),
    );

    expect(find.text('选择我的仓库'), findsOneWidget);
    expect(find.text('还没有连接 GitHub'), findsOneWidget);
    expect(find.text('去授权'), findsOneWidget);
  });

  testWidgets('已连接时仓库列表最后一项可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishSelectScreen()),
      ),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(PublishSelectScreen)));
    container.read(appStateProvider.notifier).connectGithub();
    await tester.pump();

    await tester.scrollUntilVisible(find.text('term-pet'), 200.0);
    await tester.pump();

    expect(find.text('term-pet'), findsOneWidget);
  });
}
