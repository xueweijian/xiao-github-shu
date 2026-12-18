import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/repo/presentation/repo_detail_screen.dart';

Widget _wrap(FakeRepoRemoteSource fake, String repoId) => ProviderScope(
      overrides: [repoRemoteSourceProvider.overrideWithValue(fake)],
      child: MaterialApp(home: RepoDetailScreen(repoId: repoId)),
    );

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
      'id': 9001,
      'full_name': 'demo/remote-tool',
      'name': 'remote-tool',
      'owner': {'login': 'demo'},
      'description': 'remote tool description',
      'stargazers_count': 4200,
      'forks_count': 200,
      'language': 'Dart',
    }));

void main() {
  testWidgets('封面下方展示轮播圆点指示器', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));

    expect(find.byKey(const ValueKey('cover-dots')), findsOneWidget);
  });

  testWidgets('详情页显示标题与 Star 按钮，点击后切换 Star 状态', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    expect(find.text('MochiDiffusion - 纯本地跑 AI 画图'), findsOneWidget);

    final starLabel = find.textContaining('★ Star ·');
    await tester.scrollUntilVisible(starLabel, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(starLabel, findsOneWidget);

    await tester.tap(starLabel);
    await tester.pump();

    expect(find.textContaining('★ 已 Star ·'), findsOneWidget);
  });

  testWidgets('详情页 repoId 不存在显示空态', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'not-a-repo'));
    await tester.pump();

    expect(find.text('仓库不存在'), findsOneWidget);
  });

  testWidgets('详情页避坑宝典卡片按部署门槛与协议给出提示', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    final tips = find.textContaining('避坑宝典');
    await tester.scrollUntilVisible(tips, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(tips, findsOneWidget);
    expect(find.textContaining('二次开发需注意开源传染性'), findsOneWidget);
  });

  testWidgets('详情页一键体验 Demo 按钮点击弹出演示提示', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    final demo = find.textContaining('一键体验 Demo');
    await tester.scrollUntilVisible(demo, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(demo, findsOneWidget);

    await tester.tap(demo);
    await tester.pump();

    expect(find.text('Demo 已启动（演示环境）'), findsOneWidget);
  });

  group('远端详情接入', () {
    testWidgets('远端成功：来源 chip 标 GitHub 实时并展示远端仓库', (tester) async {
      final fake = FakeRepoRemoteSource(byFullName: (_) => _remoteRepo());
      await tester.pumpWidget(_wrap(fake, 'mochidiffusion'));
      await _pumpUntil(tester, () => find.text('GitHub 实时').evaluate().isNotEmpty, reason: '远端详情到达');

      expect(find.text('GitHub 实时'), findsOneWidget);
      expect(find.text('remote-tool'), findsWidgets);
      expect(find.textContaining('本地种子兜底'), findsNothing);
    });

    testWidgets('远端失败：标本地种子兜底并附失败原因，重试后再次请求', (tester) async {
      final fake = FakeRepoRemoteSource(error: Exception('offline'));
      await tester.pumpWidget(_wrap(fake, 'mochidiffusion'));
      await _pumpUntil(tester, () => find.textContaining('offline').evaluate().isNotEmpty, reason: '失败提示出现');

      expect(find.text('本地种子兜底'), findsOneWidget);
      expect(find.textContaining('offline'), findsOneWidget);
      expect(fake.repoCalls, 1);

      await tester.tap(find.text('重试'));
      await _pumpUntil(tester, () => fake.repoCalls == 2, reason: '重试再次请求');
      expect(fake.repoCalls, 2);
    });

    testWidgets('远端延迟期间先用种子渲染，到达后升级为远端仓库', (tester) async {
      final fake = FakeRepoRemoteSource(
        byFullName: (_) => _remoteRepo(),
        delay: const Duration(milliseconds: 20),
      );
      await tester.pumpWidget(_wrap(fake, 'mochidiffusion'));

      // 延迟未到：种子标题先渲染，不空白
      expect(find.text('MochiDiffusion - 纯本地跑 AI 画图'), findsOneWidget);

      await _pumpUntil(tester, () => find.text('GitHub 实时').evaluate().isNotEmpty, reason: '远端详情到达');
      expect(find.text('GitHub 实时'), findsOneWidget);
      expect(find.text('remote-tool'), findsWidgets);
    });
  });
}
