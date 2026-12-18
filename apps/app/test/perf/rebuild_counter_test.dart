// 重建计数方法演示：如何检测「整页 setState」造成的过度重建。
// 策略对照：
//  1. whole-page：根 State 调 setState，整棵子树都拿到新 widget 实例；
//  2. local：根不重建，局部 ValueNotifier 只驱动订阅者（ValueListenableBuilder）更新。
// 用 perf_harness 的 widget 实例快照做代理计数，证明局部订阅重建面远小于整页 setState。
// 页面层优化建议见 docs/06-optimization.md 第 5 节（features 页面不在本任务改动范围）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'perf_harness.dart';

class _WholePage extends StatefulWidget {
  const _WholePage();
  @override
  State<_WholePage> createState() => _WholePageState();
}

class _WholePageState extends State<_WholePage> {
  int _count = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const Text('header-static'),
          Text('count: $_count'),
          ElevatedButton(onPressed: () => setState(() => _count++), child: const Text('＋')),
        ],
      ),
    );
  }
}

class _LocalPage extends StatefulWidget {
  const _LocalPage();
  @override
  State<_LocalPage> createState() => _LocalPageState();
}

class _LocalPageState extends State<_LocalPage> {
  final _notifier = ValueNotifier<int>(0);
  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const Text('header-static'),
          ValueListenableBuilder<int>(
            valueListenable: _notifier,
            builder: (_, v, _) => Text('count: $v'),
          ),
          ElevatedButton(
            onPressed: () => _notifier.value++,
            child: const Text('＋'),
          ),
        ],
      ),
    );
  }
}

Future<int> _tapAndCountRebuilt(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(MaterialApp(home: widget));
  await tester.pump();
  final before = snapshotWidgets(tester);
  await tester.tap(find.text('＋'));
  await tester.pump();
  return diffRebuilds(tester, before).rebuilt;
}

void main() {
  testWidgets('整页 setState 重建面 > 局部订阅重建面', (tester) async {
    final whole = await _tapAndCountRebuilt(tester, const _WholePage());

    await tester.pumpWidget(const SizedBox());
    final local = await _tapAndCountRebuilt(tester, const _LocalPage());

    writePerfJson('rebuild-counter', <String, Object?>{
      'wholePageSetStateRebuilt': whole,
      'localNotifyRebuilt': local,
      'ratio': whole == 0 ? null : (whole / local).toStringAsFixed(2),
    });

    // 局部订阅应只重建订阅者；整页 setState 至少重建头部+计数+按钮三处。
    expect(local, lessThan(whole));
  });
}
