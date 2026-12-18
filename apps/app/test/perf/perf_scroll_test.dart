// 指标 B：discover / hot 列表滚动帧耗时 + 重建代理计数。
// 帧耗时：每次「拖动 80px + pump 一帧」包 Stopwatch，单位 µs；
// 重建代理：对比拖动前后 Element 持有的 widget 实例引用（identical）。
// 口径边界：flutter_tester 无 GPU，帧时间只反映构建/布局/绘制提交的 CPU 侧开销，
// 不含光栅化与上屏；真实 p90/p99 帧时间需真机 integration_test（见 06 文档下一步）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'perf_harness.dart';

const _targets = <String, String>{
  'discover': '/discover',
  'hot': '/hot',
};

void main() {
  for (final entry in _targets.entries) {
    testWidgets('B: ${entry.key} 滚动帧耗时与重建代理', (tester) async {
      await pumpPerfApp(tester, entry.value);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final before = snapshotWidgets(tester);
      final frameTimes = <int>[];
      final finder = find.byType(Scrollable).first;
      final sw = Stopwatch();

      for (var i = 0; i < 8; i++) {
        sw.start();
        await tester.drag(finder, const Offset(0, -80), touchSlopY: 0);
        await tester.pump();
        sw.stop();
        frameTimes.add(sw.elapsedMicroseconds);
        sw.reset();
      }

      final rebuild = diffRebuilds(tester, before);
      writePerfJson('scroll-${entry.key}', <String, Object?>{
        'location': entry.value,
        'frames': frameTimes.length,
        'frameTimesUs': frameTimes,
        'medianFrameUs': median(frameTimes),
        'meanFrameUs': mean(frameTimes),
        'maxFrameUs': frameTimes.isEmpty ? 0 : frameTimes.reduce((a, b) => a > b ? a : b),
        'rebuiltElements': rebuild.rebuilt,
        'addedElements': rebuild.added,
        'stableElements': rebuild.stable,
        'elements': elementCount(tester),
        'layers': layerCount(tester),
      });

      expect(frameTimes.length, 8);
    });
  }
}
