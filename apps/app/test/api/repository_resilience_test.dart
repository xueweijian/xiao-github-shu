// RepoRepository 韧性：缓存 TTL + SWR、并发去重、指数退避重试、限流快照跟踪。
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/errors.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/api/remote_cache.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/models/models.dart';

Repo _remoteRepo() => repoFromDto(GithubRepoDto.fromJson(const {
      'id': 7001,
      'full_name': 'owner/kit',
      'name': 'kit',
      'owner': {'login': 'owner'},
      'description': 'remote kit',
      'stargazers_count': 5555,
      'forks_count': 66,
      'language': 'Kotlin',
      'license': {'spdx_id': 'MIT'},
    }));

DioException _offlineError() => DioException(
      requestOptions: RequestOptions(path: '/search/repositories'),
      type: DioExceptionType.connectionError,
      error: 'Failed host lookup: api.github.com',
    );

/// 前 [failTimes] 次抛 [error]，之后返回固定列表的假远端。
class _FlakySource implements RepoRemoteSource {
  _FlakySource({this.repos = const [], this.error, this.failTimes = 0});

  final List<Repo> repos;
  final Object? error;
  int failTimes;
  int trendingCalls = 0;
  int repoCalls = 0;
  int searchCalls = 0;

  @override
  Future<List<Repo>> trending({int days = 7, int limit = 20}) async {
    trendingCalls++;
    await Future.microtask(() {});
    if (failTimes > 0) {
      failTimes--;
      throw error!;
    }
    return repos;
  }

  @override
  Future<Repo?> repoByFullName(String fullName) async {
    repoCalls++;
    await Future.microtask(() {});
    if (failTimes > 0) {
      failTimes--;
      throw error!;
    }
    return repos.where((r) => r.fullName == fullName).firstOrNull;
  }

  @override
  Future<List<Repo>> searchRepos(String query, {int perPage = 20}) async {
    searchCalls++;
    await Future.microtask(() {});
    if (failTimes > 0) {
      failTimes--;
      throw error!;
    }
    return repos;
  }
}

void main() {
  group('缓存 TTL', () {
    test('TTL 内二次调用命中缓存，不再触发远端', () async {
      final fake = FakeRepoRemoteSource(repos: [_remoteRepo()]);
      final repo = RepoRepository(fake);

      await repo.trending();
      final second = await repo.trending();

      expect(second.fromCache, isTrue);
      expect(fake.trendingCalls, 1);
    });

    test('过期后 read 失效，二次调用重新走远端', () async {
      var now = DateTime(2026, 12, 17, 12);
      DateTime clock() => now;
      final cache = RemoteCache(now: clock);
      final fake = FakeRepoRemoteSource(repos: [_remoteRepo()]);
      final repo = RepoRepository(fake, cache: cache, clock: clock, sleep: (_) async {});

      await repo.trending();
      now = now.add(const Duration(minutes: 6));

      final second = await repo.trending();

      expect(second.fromCache, isFalse);
      expect(fake.trendingCalls, 2);
    });

    test('陈旧缓存先返回 isStale=true，并在后台静默刷新写回', () async {
      var now = DateTime(2026, 12, 17, 12);
      DateTime clock() => now;
      final cache = RemoteCache(now: clock);
      final fake = FakeRepoRemoteSource(repos: [_remoteRepo()]);
      final repo = RepoRepository(fake, cache: cache, clock: clock, sleep: (_) async {});

      await repo.trending();
      now = now.add(const Duration(minutes: 6));

      final stale = await repo.trending();
      expect(stale.isStale, isTrue);

      // 等待后台 SWR 刷新完成。
      await Future.delayed(Duration.zero);
      await Future.microtask(() {});

      expect(fake.trendingCalls, 2);
      expect(cache.isFresh('trending'), isTrue);
    });
  });

  group('并发去重（in-flight dedupe）', () {
    test('并发 5 次 trending 只发 1 次远端请求', () async {
      final fake = FakeRepoRemoteSource(repos: [_remoteRepo()], delay: const Duration(milliseconds: 5));
      final repo = RepoRepository(fake, sleep: (_) async {});

      final results = await Future.wait(List.generate(5, (_) => repo.trending()));

      expect(fake.trendingCalls, 1);
      expect(results.every((r) => r.isRemote), isTrue);
    });
  });

  group('指数退避重试', () {
    test('前两次离线失败、第三次成功 → 返回 remote，共调用 3 次', () async {
      final flaky = _FlakySource(repos: [_remoteRepo()], error: _offlineError(), failTimes: 2);
      final repo = RepoRepository(flaky, sleep: (_) async {});

      final res = await repo.trending();

      expect(res.source, 'remote');
      expect(flaky.trendingCalls, 3);
    });

    test('三次全部失败 → 种子兜底，errorKind=offline，文案为短中文且不泄露原始异常', () async {
      final fallback = [_remoteRepo()];
      final flaky = _FlakySource(error: _offlineError(), failTimes: 3);
      final repo = RepoRepository(flaky, fallback: fallback, sleep: (_) async {});

      final res = await repo.trending();

      expect(res.source, 'seed');
      expect(res.errorKind, RepoFeedError.offline);
      expect(res.repos, fallback);
      expect(res.error, isNot(contains('DioException')));
      expect(res.error, isNot(contains('Failed host lookup')));
      expect(res.error, isNot(contains('SocketException')));
      expect(flaky.trendingCalls, 3);
    });
  });

  group('限流跟踪', () {
    test('429 响应头解析出 remaining=0 与 resetAt，errorKind=rateLimited', () async {
      final resetEpoch = DateTime.now().add(const Duration(seconds: 60)).millisecondsSinceEpoch ~/ 1000;
      final rateLimitError = DioException(
        requestOptions: RequestOptions(path: '/search/repositories'),
        type: DioExceptionType.badResponse,
        response: Response(
          statusCode: 429,
          requestOptions: RequestOptions(path: '/search/repositories'),
          headers: Headers.fromMap({
            'x-ratelimit-remaining': ['0'],
            'x-ratelimit-reset': ['$resetEpoch'],
          }),
        ),
      );
      final tracker = RateLimitTracker();
      RateLimitInfo? callbackInfo;
      final repo = RepoRepository(
        FakeRepoRemoteSource(error: rateLimitError),
        fallback: const [],
        rateLimitTracker: tracker,
        onRateLimitUpdate: (info) => callbackInfo = info,
        sleep: (_) async {},
      );

      final res = await repo.trending();

      expect(res.errorKind, RepoFeedError.rateLimited);
      expect(tracker.info.remaining, 0);
      expect(tracker.info.resetAt, DateTime.fromMillisecondsSinceEpoch(resetEpoch * 1000, isUtc: true));
      expect(callbackInfo?.remaining, 0);
      expect(callbackInfo?.resetAt, tracker.info.resetAt);
    });
  });
}
