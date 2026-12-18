import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/publish/presentation/publish_ai_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('输入项目名后点生成，出现候选文案卡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishAiScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'MyRepo');
    await tester.tap(find.text('一键生成种草文案'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.textContaining('MyRepo'), findsWidgets);
    expect(find.text('复制'), findsWidgets);
    expect(find.text('用作发布'), findsWidgets);
  });

  testWidgets('切到「部署型」后文案突出三步跑起来与部署门槛', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishAiScreen()),
      ),
    );

    await tester.tap(find.text('部署型'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, 'MyRepo');
    await tester.tap(find.text('一键生成种草文案'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.textContaining('三步'), findsWidgets);
    expect(find.textContaining('部署门槛'), findsWidgets);
  });
}
