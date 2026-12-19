import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_api.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/providers/catalog.dart';

void main() {
  test('dioProvider：4s 短超时 + UA / Accept 头注入', () {
    final container = ProviderContainer();
    final dio = container.read(dioProvider);

    expect(dio.options.connectTimeout, const Duration(seconds: 4));
    expect(dio.options.receiveTimeout, const Duration(seconds: 4));
    expect(dio.options.headers['User-Agent'], 'gituncle');
    expect(dio.options.headers['Accept'], 'application/vnd.github+json');
    expect(dio.interceptors, isNotEmpty);
  });

  test('provider 链路：api → remoteSource → repository 类型正确', () {
    final container = ProviderContainer();

    expect(container.read(githubApiProvider), isA<GithubApi>());
    expect(container.read(repoRemoteSourceProvider), isA<GithubRepoRemoteSource>());
    expect(container.read(repoRepositoryProvider), isA<RepoRepository>());
  });

  test('repoRemoteSourceProvider 可被 FakeRepoRemoteSource 覆盖注入', () {
    final fake = FakeRepoRemoteSource(repos: []);
    final container = ProviderContainer(
      overrides: [repoRemoteSourceProvider.overrideWithValue(fake)],
    );

    expect(container.read(repoRemoteSourceProvider), same(fake));
    expect(container.read(repoRepositoryProvider), isA<RepoRepository>());
  });

  test('hotReposProvider：远端成功用远端列表，兜底回退本地 allRepos', () async {
    final remote = repoFromDto(GithubRepoDto.fromJson(const {
      'id': 1,
      'full_name': 'demo/remote',
      'name': 'remote',
      'owner': {'login': 'demo'},
      'description': 'remote',
      'stargazers_count': 9000,
      'forks_count': 3,
      'language': 'Dart',
    }));

    final ok = ProviderContainer(overrides: [
      repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(repos: [remote])),
    ]);
    await ok.read(trendingFeedProvider.future);
    expect(ok.read(hotReposProvider), [remote]);

    final fail = ProviderContainer(overrides: [
      repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(error: Exception('offline'))),
    ]);
    await fail.read(trendingFeedProvider.future);
    expect(fail.read(hotReposProvider), fail.read(allReposProvider));
  });

  group('repoDetailProvider 详情远端通路', () {
    Repo remoteRepo() => repoFromDto(GithubRepoDto.fromJson(const {
      'id': 9001,
      'full_name': 'astral-sh/ruff',
      'name': 'ruff',
      'owner': {'login': 'astral-sh'},
      'description': 'remote ruff description',
      'stargazers_count': 60000,
      'forks_count': 3200,
      'language': 'Rust',
    }));

    test('种子先行：远端未返回时渲染本地种子；远端成功后升级为远端仓库', () async {
      final remote = remoteRepo();
      final fake = FakeRepoRemoteSource(byFullName: (_) => remote);
      final container = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(fake),
      ]);

      final initial = container.read(repoDetailProvider('ruff'));
      expect(initial.repo?.id, 'ruff');
      expect(initial.isRemote, false);
      expect(initial.remoteLoading, true);

      await container.read(repoDetailRemoteProvider('ruff').future);

      final upgraded = container.read(repoDetailProvider('ruff'));
      expect(upgraded.isRemote, true);
      expect(upgraded.repo?.fullName, 'astral-sh/ruff');
      expect(upgraded.repo?.stats.stars, 60000);
      expect(upgraded.error, isNull);
    });

    test('远端失败 / 超时：保持本地种子并记录短中文原因，不抛异常、不上屏原始异常', () async {
      final fake = FakeRepoRemoteSource(error: Exception('offline'));
      final container = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(fake),
      ]);

      await container.read(repoDetailRemoteProvider('ruff').future);

      final state = container.read(repoDetailProvider('ruff'));
      expect(state.repo?.id, 'ruff');
      expect(state.isRemote, false);
      expect(state.error, isNotNull);
      expect(state.error, isNot(contains('offline')));
      expect(state.error, isNot(contains('Exception')));
      expect(state.error, isNot(contains('DioException')));
    });

    test('重试：invalidate 后再次请求远端，调用计数递增', () async {
      final fake = FakeRepoRemoteSource(byFullName: (_) => remoteRepo());
      final container = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(fake),
      ]);

      await container.read(repoDetailRemoteProvider('ruff').future);
      expect(fake.repoCalls, 1);

      container.invalidate(repoDetailRemoteProvider('ruff'));
      await container.read(repoDetailRemoteProvider('ruff').future);
      expect(fake.repoCalls, 2);
    });
  });

  group('searchRemoteProvider 搜索远端通路', () {
    Repo remoteRepo() => repoFromDto(GithubRepoDto.fromJson(const {
      'id': 9002,
      'full_name': 'demo/remote-tool',
      'name': 'remote-tool',
      'owner': {'login': 'demo'},
      'description': 'remote tool',
      'stargazers_count': 4200,
      'forks_count': 200,
      'language': 'Dart',
    }));

    test('空 query 直接返回本地结果，不发远端搜索请求', () async {
      final fake = FakeRepoRemoteSource(error: Exception('should-not-fire'));
      final container = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(fake),
      ]);

      final res = await container.read(searchRemoteProvider('').future);

      expect(fake.searchCalls, 0);
      expect(res.isRemote, false);
    });

    test('远端成功：列表升级为远端 repos；远端失败：回退本地种子匹配', () async {
      final remote = remoteRepo();
      final ok = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(bySearch: (_) => [remote])),
      ]);
      final okRes = await ok.read(searchRemoteProvider('dart').future);
      expect(okRes.isRemote, true);
      expect(okRes.repos, [remote]);

      final fail = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(error: Exception('offline'))),
      ]);
      final failRes = await fail.read(searchRemoteProvider('ruff').future);
      expect(failRes.isRemote, false);
      expect(failRes.repos, contains(predicate<Repo>((r) => r.id == 'ruff')));
      expect(failRes.error, isNotNull);
      expect(failRes.error, isNot(contains('offline')));
      expect(failRes.error, isNot(contains('Exception')));
    });

    test('远端返回空列表：回退本地种子匹配', () async {
      final container = ProviderContainer(overrides: [
        repoRemoteSourceProvider.overrideWithValue(FakeRepoRemoteSource(repos: [])),
      ]);

      final res = await container.read(searchRemoteProvider('ruff').future);

      expect(res.isRemote, false);
      expect(res.repos, contains(predicate<Repo>((r) => r.id == 'ruff')));
      expect(res.error, contains('空列表'));
    });
  });
}
