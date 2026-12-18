import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_api.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/api/repo_repository.dart';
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
}
