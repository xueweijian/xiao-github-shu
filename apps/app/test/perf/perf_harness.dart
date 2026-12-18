// 性能基准共用夹具：28 路由清单、pump 入口、element/layer 计数、JSON 落盘。
// 说明：本文件只服务 test/perf 基准；不加载截图字体（字体加载属独立观察项，见 06 文档 E 节）。
library;

import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gituncle/app/router.dart';
import 'package:gituncle/app/theme/tokens.dart';

/// 28 条路由基准清单（与 test/goldens/shots_test.dart 的 _shots 保持一致）。
const List<(String, String)> perfRoutes = [
  ('01a-discover', '/discover'),
  ('01b-hot', '/hot'),
  ('02a-hardware', '/hardware'),
  ('02b-download', '/repo/mochidiffusion/download'),
  ('03a-arena', '/arena'),
  ('03b-alternatives', '/alternatives'),
  ('04a-detail', '/repo/mochidiffusion'),
  ('04b-source', '/repo/openmtp/source'),
  ('05a-codereader', '/repo/mochidiffusion/code'),
  ('05b-visualizations', '/visualizations'),
  ('06a-stargarden', '/star-garden'),
  ('06b-health', '/repo/legacy-tool/health'),
  ('07a-publish', '/publish'),
  ('07b-publish-ai', '/publish/ai'),
  ('08a-blindbox', '/blindbox'),
  ('08b-archetype', '/archetype'),
  ('09a-publish-select', '/publish/select'),
  ('09b-wishlist', '/wishlist'),
  ('10a-notes', '/notes'),
  ('10b-note-editor', '/notes/editor?id=n1'),
  ('11a-profile', '/me'),
  ('11b-bloggers', '/bloggers'),
  ('12a-search', '/search'),
  ('12b-collections', '/collections'),
  ('13a-messages', '/messages'),
  ('13b-teamup', '/team-up'),
  ('14a-welcome', '/welcome'),
  ('14b-auth', '/auth/github'),
];

/// 用给定初始路由挂起整棵 App（独立 ProviderContainer），返回 container 供收尾释放。
Future<ProviderContainer> pumpPerfApp(WidgetTester tester, String location) async {
  final container = ProviderContainer();
  final router = createRouter(initialLocation: location);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        routerConfig: router,
      ),
    ),
  );
  return container;
}

/// 当前 element 树规模（含离屏不参与命中的节点跳过）。
int elementCount(WidgetTester tester) =>
    collectAllElementsFrom(tester.binding.rootElement!, skipOffstage: true).length;

/// 当前图层数（RepaintBoundary / Opacity / Transform 等会新增图层）。
int layerCount(WidgetTester tester) => tester.layers.length;

/// 把基准结果写入 JSON：
///  - PERF_JSON 存在时单文件覆盖；否则按 PERF_DIR（默认 artifacts/bench）落 `perf-<metric>.json`。
void writePerfJson(String metric, Map<String, Object?> payload) {
  final out = Platform.environment['PERF_JSON'];
  final dir = Platform.environment['PERF_DIR'] ?? 'artifacts/bench';
  final file = out != null ? File(out) : File('$dir/perf-$metric.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'metric': metric,
      'timestamp': DateTime.now().toIso8601String(),
      ...payload,
    }),
  );
}

double median(List<int> values) {
  if (values.isEmpty) return 0;
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd ? sorted[mid].toDouble() : (sorted[mid - 1] + sorted[mid]) / 2;
}

double mean(List<int> values) =>
    values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;

/// 快照当前树中每个 Element 持有的 widget 实例引用。
/// 代理口径：const widget 实例是规范共享的；一旦子树重建，非 const 位置会产生新 widget 实例。
Map<Element, Object?> snapshotWidgets(WidgetTester tester) {
  final map = <Element, Object?>{};
  void walk(Element e) {
    map[e] = e.widget;
    e.visitChildElements(walk);
  }
  tester.binding.rootElement!.visitChildElements(walk);
  return map;
}

/// 对比快照：统计 (a) 快照中仍存在但 widget 实例变了的 element 数（代理「重建」），
/// (b) 快照之后新增的 element 数。返回两者与稳定 element 总数。
({int rebuilt, int added, int stable}) diffRebuilds(
  WidgetTester tester,
  Map<Element, Object?> before,
) {
  var rebuilt = 0;
  var added = 0;
  var stable = 0;
  void walk(Element e) {
    final previous = before[e];
    if (previous == null) {
      added++;
    } else if (!identical(previous, e.widget)) {
      rebuilt++;
    } else {
      stable++;
    }
    e.visitChildElements(walk);
  }
  tester.binding.rootElement!.visitChildElements(walk);
  return (rebuilt: rebuilt, added: added, stable: stable);
}
