import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/providers/app_state.dart';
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
      'full_name': 'MochiDiffusion/MochiDiffusion',
      'name': 'MochiDiffusion',
      'owner': {'login': 'MochiDiffusion'},
      'description': 'remote tool description',
      'stargazers_count': 4200,
      'forks_count': 200,
      'language': 'Dart',
    }));

void main() {
  testWidgets('标题拆为主名 + 副标题两行，不再出现孤字整行', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    // 主名与副标题独立成 Text，不再是合并后的单行标题。
    expect(find.text('MochiDiffusion - 纯本地跑 AI 画图'), findsNothing);
    expect(find.text('纯本地跑 AI 画图'), findsOneWidget);
  });

  testWidgets('详情页显示标题与 Star 按钮，点击后写入状态且底栏同步为已 Star', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    final container = ProviderScope.containerOf(tester.element(find.byType(RepoDetailScreen)));
    // 已登录态下 Star 才写入状态；未登录仅弹登录引导。
    container.read(appStateProvider.notifier).loginWithPat(login: 'octocat', pat: 'ghp_x');
    await tester.pump();

    final starLabel = find.textContaining('★ Star ·');
    await tester.scrollUntilVisible(starLabel, 200.0, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(starLabel, findsOneWidget);

    await tester.tap(starLabel);
    await tester.pump();

    expect(container.read(appStateProvider).starredIds, contains('mochidiffusion'));
    expect(find.textContaining('★ 已 Star ·'), findsOneWidget);
    // 底栏 Star 项与顶部 CTA 同源。
    expect(find.text('已 Star'), findsOneWidget);
  });

  testWidgets('更多操作底部抽屉展示打开仓库 / 复制命令 / 查看 Release 真动作', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    // RoundIconButton 仅在 Semantics 上挂 label，按语义标签定位「更多」。
    await tester.tap(find.bySemanticsLabel('更多'));
    await tester.pump();

    expect(find.text('在 GitHub 打开'), findsOneWidget);
    expect(find.text('复制安装命令'), findsOneWidget);
    expect(find.text('查看官方 Release'), findsOneWidget);
  });

  testWidgets('页面不含演示提示与假轮播圆点', (tester) async {
    await tester.pumpWidget(_wrap(_offlineFake(), 'mochidiffusion'));
    await tester.pump();

    expect(find.text('Demo 已启动（演示环境）'), findsNothing);
    expect(find.textContaining('演示'), findsNothing);
    expect(find.byKey(const ValueKey('cover-dots')), findsNothing);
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

  group('远端详情接入', () {
    testWidgets('远端成功：来源 chip 标 GitHub 实时并展示远端仓库', (tester) async {
      final fake = FakeRepoRemoteSource(byFullName: (_) => _remoteRepo());
      await tester.pumpWidget(_wrap(fake, 'mochidiffusion'));
      await _pumpUntil(tester, () => find.text('GitHub 实时').evaluate().isNotEmpty, reason: '远端详情到达');

      expect(find.text('GitHub 实时'), findsOneWidget);
      expect(find.textContaining('remote tool description'), findsOneWidget);
      expect(find.textContaining('本地种子兜底'), findsNothing);
    });

    testWidgets('远端失败：标本地种子兜底并附失败原因，重试后再次请求', (tester) async {
      final fake = FakeRepoRemoteSource(error: Exception('offline'));
      await tester.pumpWidget(_wrap(fake, 'mochidiffusion'));
      await _pumpUntil(tester, () => find.textContaining('本地数据').evaluate().isNotEmpty, reason: '失败提示出现');

      expect(find.text('本地种子兜底'), findsOneWidget);
      expect(find.textContaining('本地数据'), findsOneWidget);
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

      // 延迟未到：种子副标题先渲染，不空白
      expect(find.text('纯本地跑 AI 画图'), findsOneWidget);

      await _pumpUntil(tester, () => find.text('GitHub 实时').evaluate().isNotEmpty, reason: '远端详情到达');
      expect(find.text('GitHub 实时'), findsOneWidget);
      expect(find.textContaining('remote tool description'), findsOneWidget);
    });
  });

  group('详情页底部入口接通', () {
    testWidgets('AI 伴读源码 / 傻瓜式下载部署 / 项目体检 点击均跳转对应页面', (tester) async {
      final router = GoRouter(
        initialLocation: '/repo/mochidiffusion',
        routes: [
          GoRoute(path: '/repo/:id', builder: (_, s) => RepoDetailScreen(repoId: s.pathParameters['id']!)),
          GoRoute(path: '/repo/:id/code', builder: (_, s) => Scaffold(body: Text('code-${s.pathParameters['id']}'))),
          GoRoute(path: '/repo/:id/download', builder: (_, s) => Scaffold(body: Text('download-${s.pathParameters['id']}'))),
          GoRoute(path: '/repo/:id/health', builder: (_, s) => Scaffold(body: Text('health-${s.pathParameters['id']}'))),
        ],
      );

      await tester.pumpWidget(ProviderScope(
        overrides: [repoRemoteSourceProvider.overrideWithValue(_offlineFake())],
        child: MaterialApp.router(routerConfig: router),
      ));
      await tester.pump();

      Future<void> tapEntry(String label, String expectedScreenText) async {
        final finder = find.text(label);
        await tester.scrollUntilVisible(finder, 200.0, scrollable: find.byType(Scrollable).first);
        await tester.pump();
        await tester.tap(finder);
        await tester.pumpAndSettle();
        expect(find.text(expectedScreenText), findsOneWidget, reason: '$label 未跳转到 $expectedScreenText');
        router.go('/repo/mochidiffusion');
        await tester.pumpAndSettle();
      }

      await tapEntry('AI 伴读源码', 'code-mochidiffusion');
      await tapEntry('傻瓜式下载 / 部署', 'download-mochidiffusion');
      await tapEntry('项目体检', 'health-mochidiffusion');
    });
  });
}
