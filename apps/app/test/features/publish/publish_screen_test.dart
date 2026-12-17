import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/publish/presentation/publish_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('未连接 GitHub 时显示「连接 GitHub 授权」按钮', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishScreen()),
      ),
    );

    expect(find.text('连接 GitHub 授权'), findsOneWidget);
    expect(find.text('发布项目'), findsOneWidget);
    expect(find.text('从我的仓库选一个'), findsOneWidget);
    expect(find.text('手动填写发布'), findsOneWidget);
    expect(find.text('AI 种草工坊'), findsOneWidget);
  });
}
