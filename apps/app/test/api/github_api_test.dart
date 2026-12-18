import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/github_api.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/api/repo_repository.dart';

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

/// 自定义适配器：拦截请求并返回固定 JSON，同时记录 [RequestOptions] 供断言。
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

Dio _dioWith(_StubAdapter adapter, {Map<String, String>? headers}) => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: headers ??
            const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'gituncle',
            },
      ),
    )..httpClientAdapter = adapter;

void main() {
  test('GET /search/repositories：路径 / query / 头 正确，返回映射后结果', () async {
    late RequestOptions captured;
    final dio = _dioWith(
      _StubAdapter((opts) {
        captured = opts;
        return _json(kSearchJson);
      }),
    );
    final api = GithubApi(dio);

    final res = await api.searchRepos(
      q: 'created:>2026-12-11 stars:>50',
      sort: 'stars',
      order: 'desc',
      perPage: 20,
      page: 1,
    );

    expect(captured.method, 'GET');
    expect(captured.path, '/search/repositories');
    expect(captured.queryParameters['q'], 'created:>2026-12-11 stars:>50');
    expect(captured.queryParameters['sort'], 'stars');
    expect(captured.queryParameters['order'], 'desc');
    expect(captured.queryParameters['per_page'], 20);
    expect(captured.queryParameters['page'], 1);
    expect(captured.headers['User-Agent'], 'gituncle');
    expect(captured.headers['Accept'], 'application/vnd.github+json');

    expect(res, isA<GithubSearchResultDto>());
    expect(res.items, hasLength(1));
    expect(res.items.first.fullName, 'owner/repo');
  });

  test('GET /repos/{owner}/{repo}：repoByFullName 路径为 /repos/owner/repo', () async {
    late RequestOptions captured;
    final dio = _dioWith(
      _StubAdapter((opts) {
        captured = opts;
        return _json(kRepoJson);
      }),
    );
    final source = GithubRepoRemoteSource(GithubApi(dio));

    final repo = await source.repoByFullName('owner/repo');

    expect(captured.path, '/repos/owner/repo');
    expect(repo, isNotNull);
    expect(repo!.fullName, 'owner/repo');
    expect(repo.name, 'repo');
    expect(repo.stats.stars, 1200);
    expect(repo.stats.forks, 80);
  });

  test('GET /users/{login}：路径与用户字段解析', () async {
    late RequestOptions captured;
    final dio = _dioWith(
      _StubAdapter((opts) {
        captured = opts;
        return _json({
          'login': 'octocat',
          'avatar_url': 'https://avatars/octocat',
          'name': 'The Octocat',
          'followers': 42,
          'bio': 'Hi',
        });
      }),
    );
    final api = GithubApi(dio);

    final user = await api.getUser('octocat');

    expect(captured.path, '/users/octocat');
    expect(user.login, 'octocat');
    expect(user.followers, 42);
  });
}
