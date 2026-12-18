import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';
import 'package:gituncle/features/discover/presentation/hot_screen.dart';

Repo _remoteRepo(String name, int stars) => repoFromDto(GithubRepoDto.fromJson({
      'id': stars,
      'full_name': 'demo/$name',
      'name': name,
      'owner': {'login': 'demo'},
      'description': 'remote $name',
      'stargazers_count': stars,
      'forks_count': 10,
      'language': 'Dart',
      'license': {'spdx_id': 'MIT'},
      'topics': const ['demo'],
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-12-17T00:00:00Z',
      'html_url': 'https://github.com/demo/$name',
    }));

Widget _wrap(FakeRepoRemoteSource fake) => ProviderScope(
      overrides: [repoRemoteSourceProvider.overrideWithValue(fake)],
      child: const MaterialApp(home: HotScreen()),
    );

/// 既有用例：注入确定性失败假远端，回退本地种子榜单（行为与接入前一致）。
Widget _wrapSeed() => _wrap(FakeRepoRemoteSource(error: Exception('offline')));

/// 确定性等待：按 10ms 步长推进假时钟，直到 [condition] 成立（避免固定 pump 窗口在 CI 上抖动）。
Future<void> _pumpUntil(WidgetTester tester, bool Function() condition, {int maxSteps = 120, String reason = ''}) async {
  for (var i = 0; i < maxSteps; i++) {
    if (condition()) return;
    await tester.pump(const Duration(milliseconds: 10));
  }
  fail('pumpUntil 超时（$maxSteps × 10ms）：$reason');
}

void main() {
  testWidgets('HotScreen 默认渲染热榜条目', (tester) async {
    await tester.pumpWidget(_wrapSeed());
    await tester.pump();

    expect(find.byType(RepoRankTile), findsWidgets);
  });

  testWidgets('HotScreen 切换到 1 天榜后列表刷新', (tester) async {
    await tester.pumpWidget(_wrapSeed());
    await tester.pump();

    expect(find.byType(RepoRankTile), findsWidgets);

    await tester.tap(find.text('1天'));
    await tester.pump();

    expect(find.byType(RepoRankTile), findsWidgets);
  });

  testWidgets('HotScreen 右上角搜索入口与前三名奖牌标识', (tester) async {
    await tester.pumpWidget(_wrapSeed());
    await tester.pump();

    expect(find.bySemanticsLabel('搜索热榜'), findsOneWidget);
    expect(find.text('🥇'), findsOneWidget);
    expect(find.text('🥈'), findsOneWidget);
    expect(find.text('🥉'), findsOneWidget);
  });

  testWidgets('热榜远端成功：榜单采用远端仓库并按 Star 降序', (tester) async {
    final low = _remoteRepo('aaa-low', 1000);
    final high = _remoteRepo('zzz-high', 90000);
    final fake = FakeRepoRemoteSource(repos: [low, high]);

    await tester.pumpWidget(_wrap(fake));
    await _pumpUntil(tester, () => find.text('zzz-high').evaluate().isNotEmpty, reason: '远端热榜到达');

    expect(find.text('zzz-high'), findsOneWidget);
    expect(find.text('aaa-low'), findsOneWidget);
    // 高星仓库排在低星仓库之上。
    expect(tester.getTopLeft(find.text('zzz-high')).dy,
        lessThan(tester.getTopLeft(find.text('aaa-low')).dy));
  });

  testWidgets('热榜远端失败：回退本地种子榜单，条目照常渲染', (tester) async {
    final fake = FakeRepoRemoteSource(error: Exception('offline'));

    await tester.pumpWidget(_wrap(fake));
    await _pumpUntil(tester, () => find.byType(RepoRankTile).evaluate().isNotEmpty, reason: '回退种子榜单渲染');

    expect(find.byType(RepoRankTile), findsWidgets);
  });
}
