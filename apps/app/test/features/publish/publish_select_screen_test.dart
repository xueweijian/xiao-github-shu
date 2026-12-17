import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
