import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/core/widgets/app_shell.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';
import 'package:gituncle/features/discover/presentation/discover_screen.dart';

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
      child: const MaterialApp(home: DiscoverScreen()),
    );

/// 既有用例：注入确定性失败假远端，走本地种子兜底（行为与接入前一致）。
Widget _wrapSeed() => _wrap(FakeRepoRemoteSource(error: Exception('offline')));

void main() {
  testWidgets('DiscoverScreen 渲染出 RepoCard 与分类胶囊', (tester) async {
    await tester.pumpWidget(_wrapSeed());
    await tester.pump();

    expect(find.byType(RepoCard), findsWidgets);
    expect(find.byType(Pill), findsWidgets);
    expect(find.text('发现'), findsOneWidget);
  });

  testWidgets('DiscoverScreen 切换 FeedTab 后仍渲染卡片', (tester) async {
    await tester.pumpWidget(_wrapSeed());
    await tester.pump();

    await tester.tap(find.text('关注'));
    await tester.pump();

    expect(find.byType(RepoCard), findsWidgets);
  });

  testWidgets('DiscoverScreen 顶部宣传横幅含 slogan 与规范小字', (tester) async {
    await tester.pumpWidget(_wrapSeed());
    await tester.pump();

    expect(find.text('把 GitHub 做成小红书：iOS 2026 苹果设计规范'), findsOneWidget);
    expect(find.text('Designed for Apple Devices · iOS 2026 视觉规范'), findsOneWidget);
  });

  testWidgets('远端成功：先显示种子，pump 后升级为远端列表并显示「GitHub 实时」', (tester) async {
    final remote = _remoteRepo('zzz-remote-demo', 99000);
    final fake = FakeRepoRemoteSource(repos: [remote], delay: const Duration(milliseconds: 60));

    await tester.pumpWidget(_wrap(fake));
    await tester.pump();

    // 延迟期间：种子先行，远端标题不出现，页面不空白。
    expect(find.text('zzz-remote-demo'), findsNothing);
    expect(find.byType(RepoCard), findsWidgets);

    // 远端结果到达：升级为远端列表。
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('zzz-remote-demo'), findsOneWidget);
    expect(find.text('GitHub 实时'), findsOneWidget);
    expect(find.text('本地种子兜底'), findsNothing);
  });

  testWidgets('远端失败：保留种子、显示「本地种子兜底」与错误提示，重试再次调用', (tester) async {
    final fake = FakeRepoRemoteSource(error: Exception('boom-network'));

    await tester.pumpWidget(_wrap(fake));
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('本地种子兜底'), findsOneWidget);
    expect(find.text('GitHub 实时'), findsNothing);
    expect(find.byType(RepoCard), findsWidgets);
    expect(find.textContaining('boom-network'), findsOneWidget);
    expect(fake.trendingCalls, 1);

    await tester.tap(find.text('重试'));
    await tester.pump(const Duration(milliseconds: 20));

    expect(fake.trendingCalls, 2);
  });

  testWidgets('远端延迟期间：页面仍显示种子，不出现空白', (tester) async {
    final remote = _remoteRepo('zzz-late-demo', 88000);
    final fake = FakeRepoRemoteSource(repos: [remote], delay: const Duration(milliseconds: 300));

    await tester.pumpWidget(_wrap(fake));
    await tester.pump();

    expect(find.text('zzz-late-demo'), findsNothing);
    expect(find.byType(RepoCard), findsWidgets);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('zzz-late-demo'), findsOneWidget);
    expect(find.text('GitHub 实时'), findsOneWidget);
  });
}
