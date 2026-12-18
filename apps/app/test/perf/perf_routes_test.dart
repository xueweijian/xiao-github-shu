// 指标 A：28 条路由逐条 pumpWidget，记录首帧墙钟、element 树规模、图层数。
// 口径：Stopwatch 包住首次 pumpWidget（含框架首帧构建/布局/绘制提交）；
// 之后再补两帧 300ms 让进场动画/路由就绪，element/layer 计数在补帧后读取。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'perf_harness.dart';

void main() {
  testWidgets('A: 28 路由首帧构建基准', (tester) async {
    final rows = <Map<String, Object?>>[];

    for (final (name, location) in perfRoutes) {
      final sw = Stopwatch()..start();
      final container = await pumpPerfApp(tester, location);
      sw.stop();
      final firstFrameUs = sw.elapsedMicroseconds;

      // 补帧：让路由/进场动画到达稳态，再读树规模。
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final exception = tester.takeException();
      rows.add(<String, Object?>{
        'route': name,
        'location': location,
        'firstFrameUs': firstFrameUs,
        'firstFrameMs': (firstFrameUs / 1000).toStringAsFixed(2),
        'elements': elementCount(tester),
        'layers': layerCount(tester),
        'exception': exception?.toString(),
      });

      container.dispose();
      await tester.pumpWidget(const SizedBox());
    }

    final totalUs = rows.fold<int>(0, (a, r) => a + (r['firstFrameUs'] as int));
    writePerfJson('routes', <String, Object?>{
      'routeCount': rows.length,
      'totalFirstFrameUs': totalUs,
      'medianFirstFrameUs': median([for (final r in rows) r['firstFrameUs'] as int]),
      'meanFirstFrameUs': mean([for (final r in rows) r['firstFrameUs'] as int]),
      'rows': rows,
    });

    // 基准自检：28 条路由都被测量；任何路由抛异常都在 JSON 里留痕，不在此断言失败。
    expect(rows.length, perfRoutes.length);
  });
}
