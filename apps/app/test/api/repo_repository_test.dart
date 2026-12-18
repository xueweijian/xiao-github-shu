import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_api.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/models/models.dart';

const Map<String, dynamic> kRepoJson = {
  'id': 12345,
  'full_name': 'owner/repo',
  'name': 'repo',
  'owner': {'login': 'owner', 'avatar_url': 'https://avatars/owner'},
  'description': 'A demo repo',
  'stargazers_count': 1200,
  'forks_count': 80,
  'language': 'Dart',
  'license': {'spdx_id': 'MIT'},
  'topics': ['cli', 'dart'],
  'created_at': '2024-01-02T03:04:05Z',
  'updated_at': '2026-12-10T01:02:03Z',
  'html_url': 'https://github.com/owner/repo',
};

final Map<String, dynamic> kSearchJson = {
  'total_count': 1,
  'incomplete_results': false,
  'items': [kRepoJson],
};

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      Future.value(handler(options));

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? data) => ResponseBody.fromString(
      jsonEncode(data),
      200,
      headers: {'content-type': ['application/json']},
    );

Repo _sampleRepo() => repoFromDto(GithubRepoDto.fromJson(kRepoJson));

void main() {
  group('GithubRepoRemoteSource', () {
    test('trending() 调用搜索接口并映射为 Repo 列表', () async {
      late RequestOptions captured;
      final dio = Dio(
        BaseOptions(headers: const {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'gituncle',
        }),
      )..httpClientAdapter = _StubAdapter((opts) {
          captured = opts;
          return _json(kSearchJson);
        });
      final source = GithubRepoRemoteSource(GithubApi(dio));

      final repos = await source.trending(days: 7, limit: 20);

      expect(captured.path, '/search/repositories');
      expect(captured.queryParameters['sort'], 'stars');
      expect(captured.queryParameters['q'], contains('created:>'));
      expect(captured.queryParameters['q'], contains('stars:>50'));
      expect(repos, hasLength(1));
      expect(repos.first.fullName, 'owner/repo');
      expect(repos.first.stats.stars, 1200);
    });
  });

  group('RepoRepository 兜底策略', () {
    test('远端成功 → source=remote', () async {
      final repo = _sampleRepo();
      final repoRepository = RepoRepository(
        FakeRepoRemoteSource(repos: [repo]),
        fallback: [repo],
      );

      final res = await repoRepository.trending();

      expect(res.source, 'remote');
      expect(res.error, isNull);
      expect(res.repos, [repo]);
    });

    test('远端抛 DioException（超时/500）→ 兜底种子，source=seed 且 error 非空，不抛异常', () async {
      final fallback = [_sampleRepo()];
      final err = DioException(
        requestOptions: RequestOptions(path: '/search/repositories'),
        type: DioExceptionType.connectionTimeout,
        error: 'timeout',
      );
      final repoRepository = RepoRepository(
        FakeRepoRemoteSource(error: err),
        fallback: fallback,
      );

      // 仓储层永不抛异常：await 直接完成，结果走种子兜底。
      final res = await repoRepository.trending();
      expect(res.source, 'seed');
      expect(res.error, isNotNull);
      expect(res.repos, fallback);
    });

    test('远端返回空列表 → 兜底种子', () async {
      final fallback = [_sampleRepo()];
      final repoRepository = RepoRepository(
        FakeRepoRemoteSource(repos: []),
        fallback: fallback,
      );

      final res = await repoRepository.trending();

      expect(res.source, 'seed');
      expect(res.error, contains('空列表'));
      expect(res.repos, fallback);
    });

    test('fetch(fullName) 远端查不到 → 种子按全名匹配兜底', () async {
      final fallback = [_sampleRepo()];
      final repoRepository = RepoRepository(
        FakeRepoRemoteSource(repos: []),
        fallback: fallback,
      );

      final res = await repoRepository.fetch('owner/repo');

      expect(res.source, 'seed');
      expect(res.repos, hasLength(1));
      expect(res.repos.first.fullName, 'owner/repo');
    });

    test('fetch(fullName) 远端命中 → source=remote', () async {
      final repo = _sampleRepo();
      final repoRepository = RepoRepository(
        FakeRepoRemoteSource(repos: [repo], byFullName: (_) => repo),
        fallback: [repo],
      );

      final res = await repoRepository.fetch('owner/repo');

      expect(res.source, 'remote');
      expect(res.repos, [repo]);
    });
  });

  group('FakeRepoRemoteSource 行为', () {
    test('按固定列表返回；byFullName 覆盖单仓查询', () async {
      final repo = _sampleRepo();
      final fake = FakeRepoRemoteSource(
        repos: [repo],
        byFullName: (name) => name == 'owner/repo' ? repo : null,
      );

      final trending = await fake.trending();
      expect(trending, [repo]);
      expect(await fake.repoByFullName('owner/repo'), repo);
      expect(await fake.repoByFullName('nope/nope'), isNull);
    });

    test('配置 error 时所有调用抛出该异常', () async {
      final fake = FakeRepoRemoteSource(error: StateError('boom'));

      expect(() => fake.trending(), throwsStateError);
      expect(() => fake.repoByFullName('a/b'), throwsStateError);
    });

    test('配置 delay 时按延迟返回', () async {
      final fake = FakeRepoRemoteSource(
        repos: [_sampleRepo()],
        delay: const Duration(milliseconds: 10),
      );
      final sw = Stopwatch()..start();
      await fake.trending();
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(8));
    });

    test('计数器记录 trending / 单仓调用次数', () async {
      final fake = FakeRepoRemoteSource(repos: [_sampleRepo()]);

      await fake.trending();
      await fake.trending();
      await fake.repoByFullName('owner/repo');

      expect(fake.trendingCalls, 2);
      expect(fake.repoCalls, 1);
    });
  });

  group('BFF 映射幂等性', () {
    test('同一 DTO 映射两次，关键字段完全相等', () {
      final dto = GithubRepoDto.fromJson(kRepoJson);
      final a = repoFromDto(dto);
      final b = repoFromDto(dto);

      expect(a.id, b.id);
      expect(a.owner, b.owner);
      expect(a.name, b.name);
      expect(a.descriptionEn, b.descriptionEn);
      expect(a.titleZh, b.titleZh);
      expect(a.summaryZh, b.summaryZh);
      expect(a.tags, b.tags);
      expect(a.category, b.category);
      expect(a.language, b.language);
      expect(a.license, b.license);
      expect(a.stats.stars, b.stats.stars);
      expect(a.stats.forks, b.stats.forks);
      expect(a.coverIndex, b.coverIndex);
      expect(a.createdAt, b.createdAt);
      expect(a.updatedAt, b.updatedAt);
      expect(a.snapshots.last.stars, b.snapshots.last.stars);
      expect(a.deployLevel, b.deployLevel);
      expect(a.health, b.health);
      expect(a.author.login, b.author.login);
      expect(a.likes, b.likes);
      expect(a.genuine, b.genuine);
      expect(a.demoUrl, b.demoUrl);
    });

    test('兜底默认值符合约定：category=recommend / license 未知 / deploy=cli / health=thriving / genuine=90', () {
      const Map<String, dynamic> minimal = {
        'id': 7,
        'full_name': 'o/min',
        'name': 'min',
        'owner': {'login': 'o'},
      };
      final repo = repoFromDto(GithubRepoDto.fromJson(minimal));

      expect(repo.category, RepoCategory.recommend);
      expect(repo.license, '未知');
      expect(repo.deployLevel, DeployLevel.cli);
      expect(repo.health, HealthLevel.thriving);
      expect(repo.genuine, 90);
      expect(repo.languages, isEmpty);
      expect(repo.snapshots, isEmpty);
    });
  });
}
