import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/search/presentation/search_screen.dart';

Widget _wrap(FakeRepoRemoteSource fake) => ProviderScope(
      overrides: [repoRemoteSourceProvider.overrideWithValue(fake)],
      child: const MaterialApp(home: SearchScreen()),
    );

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

FakeRepoRemoteSource _offlineFake() => FakeRepoRemoteSource(error: Exception('offline'));

/// 确定性等待：按固定步长推进假时钟，直到 [condition] 成立（与 discover 测试同一套约定）。
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  int maxSteps = 120,
  String reason = '',
}) async {
  for (var i = 0; i < maxSteps; i++) {
    if (condition()) return;
    await tester.pump(const Duration(milliseconds: 10));
  }
  fail('pumpUntil 超时（$maxSteps × 10ms）：$reason');
}

Repo _remoteRepo() => repoFromDto(GithubRepoDto.fromJson(const {
      'id': 9002,
      'full_name': 'demo/remote-tool',
      'name': 'remote-tool',
      'owner': {'login': 'demo'},
      'description': 'remote tool',
      'stargazers_count': 4200,
      'forks_count': 200,
      'language': 'Dart',
    }));

void main() {
  testWidgets('SearchScreen 空输入展示热搜标签与入口', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake()));
    await tester.pump();

    expect(find.text('热搜标签'), findsOneWidget);
    expect(find.text('Awesome 宝藏合集'), findsOneWidget);
  });

  testWidgets('SearchScreen 输入关键词后展示匹配结果', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake()));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'ruff');
    await tester.pump();

    expect(find.text('ruff'), findsWidgets);
  });

  testWidgets('搜索结果列表项可滚动到可见区域，不被底部遮挡', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake()));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'ruff');
    await tester.pump();

    await tester.scrollUntilVisible(find.textContaining('比原生快百倍'), 200.0,
        scrollable: find.byWidget(_mainScroll(tester)));
    await tester.pump();

    expect(find.textContaining('比原生快百倍'), findsOneWidget);
  });

  testWidgets('SearchScreen 空输入展示社区求助广场求助帖，无接演示按钮', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake()));
    await tester.pump();

    expect(find.text('社区求助广场'), findsOneWidget);
    expect(find.text('摄影师阿飞'), findsOneWidget);
    expect(find.text('后端阿凯'), findsOneWidget);
    expect(find.text('设计小周'), findsOneWidget);
    expect(find.text('帮帮TA'), findsNothing);
  });

  group('远端搜索接入', () {
    testWidgets('空 query 不触发远端搜索请求', (tester) async {
      final fake = FakeRepoRemoteSource(error: Exception('should-not-fire'));
      await tester.pumpWidget(_wrap(fake));
      await tester.pump();

      expect(fake.searchCalls, 0);
    });

    testWidgets('远端成功：结果列表升级为远端仓库', (tester) async {
      final fake = FakeRepoRemoteSource(bySearch: (_) => [_remoteRepo()]);
      await tester.pumpWidget(_wrap(fake));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'dart');
      await _pumpUntil(tester, () => find.text('GitHub 实时').evaluate().isNotEmpty, reason: '远端搜索到达');

      expect(find.text('remote-tool'), findsWidgets);
      expect(find.text('GitHub 实时'), findsOneWidget);
    });

    testWidgets('远端失败：回退本地种子匹配结果', (tester) async {
      final fake = FakeRepoRemoteSource(error: Exception('offline'));
      await tester.pumpWidget(_wrap(fake));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'ruff');
      await _pumpUntil(tester, () => find.textContaining('本地种子兜底').evaluate().isNotEmpty, reason: '兜底提示出现');

      expect(find.text('ruff'), findsWidgets);
      expect(find.text('本地种子兜底'), findsOneWidget);
    });
  });
}
