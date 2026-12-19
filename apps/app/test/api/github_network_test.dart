// 网络与数据正确性回归：镜像源 baseUrl 生效 / 默认回退 / 代理配置归一化 /
// 远端失败枚举化且原始异常不上屏。
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/errors.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_api.dart';
import 'package:gituncle/core/api/github_network_config.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/data/local_store.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Map<String, dynamic> kRepoJson = {
  'id': 12345,
  'full_name': 'owner/repo',
  'name': 'repo',
  'owner': {'login': 'owner'},
  'description': 'A demo repo',
  'stargazers_count': 1200,
  'forks_count': 80,
  'language': 'Dart',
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

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    LocalStore.init(await SharedPreferences.getInstance());
  });

  group('镜像源 baseUrl', () {
    test('配置镜像后请求 URL 前缀为镜像地址', () async {
      late RequestOptions captured;
      final dio = Dio(BaseOptions(headers: const {'User-Agent': 'gituncle'}))
        ..httpClientAdapter = _StubAdapter((opts) {
          captured = opts;
          return _json(kSearchJson);
        });
      final api = GithubApi(dio, baseUrl: 'https://ghproxy.example.com/api');

      await api.searchRepos(q: 'stars:>50', sort: 'stars', order: 'desc', perPage: 20, page: 1);

      expect(captured.uri.toString(), startsWith('https://ghproxy.example.com/api/search/repositories'));
    });

    test('未配置 baseUrl 时回退官方默认 api.github.com', () async {
      late RequestOptions captured;
      final dio = Dio(BaseOptions(headers: const {'User-Agent': 'gituncle'}))
        ..httpClientAdapter = _StubAdapter((opts) {
          captured = opts;
          return _json(kSearchJson);
        });
      final api = GithubApi(dio);

      await api.searchRepos(q: 'stars:>50');

      expect(captured.uri.toString(), startsWith('https://api.github.com/search/repositories'));
    });
  });

  group('GithubNetworkConfig 归一化', () {
    test('运行时 > dart-define > 默认；尾部斜杠去除；非法 scheme 回退默认', () {
      final a = GithubNetworkConfig.resolve(runtimeBaseUrl: 'https://mirror.example.com/');
      expect(a.apiBaseUrl, 'https://mirror.example.com');

      final b = GithubNetworkConfig.resolve(dartDefineBaseUrl: 'https://define.example.com/');
      expect(b.apiBaseUrl, 'https://define.example.com');

      final c = GithubNetworkConfig.resolve();
      expect(c.apiBaseUrl, kDefaultGithubApiBaseUrl);

      final d = GithubNetworkConfig.resolve(runtimeBaseUrl: 'ftp://bad-scheme');
      expect(d.apiBaseUrl, kDefaultGithubApiBaseUrl);

      final e = GithubNetworkConfig.resolve(runtimeBaseUrl: '  https://runtime.example.com  ', dartDefineBaseUrl: 'https://define.example.com');
      expect(e.apiBaseUrl, 'https://runtime.example.com');
    });

    test('运行时手填代理优先于环境变量；未填则为 null', () {
      final a = GithubNetworkConfig.resolve(runtimeProxy: '127.0.0.1:7890');
      expect(a.proxy, '127.0.0.1:7890');
      final b = GithubNetworkConfig.resolve(runtimeProxy: '');
      expect(b.proxy, isNull);
    });
  });

  group('githubNetworkConfigProvider 持久化', () {
    test('默认读取官方地址；保存后运行时生效；清除后回退默认', () {
      final container = ProviderContainer();
      expect(container.read(githubNetworkConfigProvider).apiBaseUrl, kDefaultGithubApiBaseUrl);

      container.read(githubNetworkConfigProvider.notifier).save(
            baseUrl: 'https://mirror.example.com/',
            proxy: '127.0.0.1:7890',
          );
      final after = container.read(githubNetworkConfigProvider);
      expect(after.apiBaseUrl, 'https://mirror.example.com');
      expect(after.proxy, '127.0.0.1:7890');

      container.read(githubNetworkConfigProvider.notifier).clear();
      final cleared = container.read(githubNetworkConfigProvider);
      expect(cleared.apiBaseUrl, kDefaultGithubApiBaseUrl);
      expect(cleared.proxy, isNull);
    });
  });

  group('失败分类与脱敏', () {
    test('classifyRepoError 映射：离线 / 超时 / 限流 / 服务端 / 未知', () {
      RequestOptions opts() => RequestOptions(path: '/search/repositories');
      expect(classifyRepoError(DioException(requestOptions: opts(), type: DioExceptionType.connectionError, error: 'Failed host lookup: api.github.com')), RepoFeedError.offline);
      expect(classifyRepoError(DioException(requestOptions: opts(), type: DioExceptionType.connectionTimeout)), RepoFeedError.timeout);
      expect(classifyRepoError(DioException(requestOptions: opts(), type: DioExceptionType.receiveTimeout)), RepoFeedError.timeout);
      expect(classifyRepoError(DioException(requestOptions: opts(), type: DioExceptionType.badResponse, response: Response(statusCode: 429, requestOptions: opts()))), RepoFeedError.rateLimited);
      expect(classifyRepoError(DioException(requestOptions: opts(), type: DioExceptionType.badResponse, response: Response(statusCode: 503, requestOptions: opts()))), RepoFeedError.server);
      expect(classifyRepoError(StateError('boom')), RepoFeedError.unknown);
    });

    test('DNS 失败兜底：error 为短中文文案，不含 DioException / SocketException / Failed host lookup', () async {
      final dnsError = DioException(
        requestOptions: RequestOptions(path: '/search/repositories'),
        type: DioExceptionType.connectionError,
        error: const SocketExceptionStub('Failed host lookup: api.github.com'),
      );
      final repo = RepoRepository(FakeRepoRemoteSource(error: dnsError), fallback: const []);

      final res = await repo.trending();

      expect(res.source, 'seed');
      expect(res.errorKind, RepoFeedError.offline);
      expect(res.error, '离线·本地数据');
      expect(res.error, isNot(contains('DioException')));
      expect(res.error, isNot(contains('SocketException')));
      expect(res.error, isNot(contains('Failed host lookup')));
      expect(res.error, isNot(contains('api.github.com')));
    });

    test('超时 / 限流 / 5xx 兜底文案均为短中文，不泄露原始异常', () async {
      RequestOptions opts() => RequestOptions(path: '/repos/o/r');
      final cases = <RepoFeedError, Object>{
        RepoFeedError.timeout: DioException(requestOptions: opts(), type: DioExceptionType.sendTimeout),
        RepoFeedError.rateLimited: DioException(requestOptions: opts(), type: DioExceptionType.badResponse, response: Response(statusCode: 429, requestOptions: opts())),
        RepoFeedError.server: DioException(requestOptions: opts(), type: DioExceptionType.badResponse, response: Response(statusCode: 500, requestOptions: opts())),
      };
      for (final entry in cases.entries) {
        final repo = RepoRepository(FakeRepoRemoteSource(error: entry.value), fallback: const []);
        final res = await repo.fetch('owner/repo');
        expect(res.source, 'seed');
        expect(res.errorKind, entry.key);
        expect(res.error, entry.key.label);
        expect(res.error, isNot(contains('DioException')));
      }
    });
  });
}

/// 测试占位：模拟 SocketException 的错误信息，验证文案不会回传主机名。
class SocketExceptionStub {
  const SocketExceptionStub(this.message);
  final String message;
  @override
  String toString() => message;
}
