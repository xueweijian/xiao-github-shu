import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/features/hardware/presentation/download_screen.dart';

void main() {
  testWidgets('下载页识别设备、展示安装包，点下载弹出演示 SnackBar', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: DownloadScreen(repoId: kDownloadRepo.id))),
    );

    expect(find.text(seedDevice.model), findsOneWidget);
    expect(find.text('MochiDiffusion-2.4.1-arm64.dmg'), findsOneWidget);

    await tester.tap(find.text('下载').first);
    await tester.pump();

    expect(find.textContaining('已开始下载'), findsOneWidget);
  });
}
