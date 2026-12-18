import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/features/hardware/presentation/hardware_screen.dart';

void main() {
  testWidgets('硬件专区渲染场景、slogan 与推荐仓库卡', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HardwareScreen())));

    final scene = seedHardwareScenes.first;
    expect(find.text(scene.name), findsOneWidget);
    expect(find.text('捡垃圾也能捡出私有云'), findsOneWidget);
    expect(find.text(scene.repos.first.titleZh), findsWidgets);

    await tester.dragUntilVisible(
      find.text('我该买什么'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pump();
    expect(find.text('我该买什么'), findsOneWidget);
  });

  testWidgets('切换场景胶囊后展示对应场景的仓库', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HardwareScreen())));

    final scene = seedHardwareScenes[1];
    await tester.tap(find.text(scene.name));
    await tester.pumpAndSettle();

    expect(find.text(scene.repos.first.titleZh), findsWidgets);
  });

  testWidgets('搜索框按场景标题过滤场景胶囊', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HardwareScreen())));

    await tester.enterText(find.byType(TextField), '树莓派');
    await tester.pump();

    expect(find.text('树莓派'), findsWidgets);
    expect(find.text('N100 小主机'), findsNothing);
  });
}
