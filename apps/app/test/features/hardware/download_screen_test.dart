import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/features/hardware/presentation/download_screen.dart';

void main() {
  testWidgets('下载页识别设备、展示安装包，点下载跳转官方 Release', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: DownloadScreen(repoId: kDownloadRepo.id))),
    );

    expect(find.text(seedDevice.model), findsOneWidget);
    expect(find.text('MochiDiffusion-2.4.1-arm64.dmg'), findsOneWidget);

    await tester.tap(find.text('下载').first);
    await tester.pump();

    // 不再弹演示下载 toast；动作是打开官方 Release 页。
    expect(find.textContaining('已开始下载'), findsNothing);
  });

  testWidgets('顶部绿色主 CTA 指向官方 Release 安装包', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: DownloadScreen(repoId: kDownloadRepo.id))),
    );

    expect(find.textContaining('查看官方 Release 安装包'), findsOneWidget);
    expect(find.textContaining('v2.4.1'), findsWidgets);

    await tester.tap(find.textContaining('查看官方 Release 安装包'));
    await tester.pump();

    expect(find.textContaining('已开始下载'), findsNothing);
  });

  testWidgets('底部 GitHub Releases 按钮可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: DownloadScreen(repoId: kDownloadRepo.id))),
    );

    await tester.scrollUntilVisible(find.text('打开 GitHub Releases'), 200.0);
    await tester.pump();

    expect(find.text('打开 GitHub Releases'), findsOneWidget);
  });
}
