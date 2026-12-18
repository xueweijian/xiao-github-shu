import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/github_dto.dart';

const Map<String, dynamic> kSampleRepoJson = {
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

void main() {
  group('GithubRepoDto 解析', () {
    test('完整字段正确映射', () {
      final dto = GithubRepoDto.fromJson(kSampleRepoJson);
      expect(dto.id, 12345);
      expect(dto.fullName, 'owner/repo');
      expect(dto.name, 'repo');
      expect(dto.owner.login, 'owner');
      expect(dto.owner.avatarUrl, 'https://avatars/owner');
      expect(dto.description, 'A demo repo');
      expect(dto.stargazersCount, 1200);
      expect(dto.forksCount, 80);
      expect(dto.language, 'Dart');
      expect(dto.license?.spdxId, 'MIT');
      expect(dto.topics, ['cli', 'dart']);
      expect(dto.createdAt, '2024-01-02T03:04:05Z');
      expect(dto.updatedAt, '2026-12-10T01:02:03Z');
      expect(dto.htmlUrl, 'https://github.com/owner/repo');
    });

    test('null / 缺失字段容错：不抛异常且走默认值', () {
      const Map<String, dynamic> json = {
        'id': 9,
        'full_name': 'o/r',
        'name': 'r',
        'owner': {'login': 'o'},
        'description': null,
        'stargazers_count': null,
        'forks_count': null,
        'language': null,
        'license': null,
        'topics': null,
        'created_at': null,
        'updated_at': null,
        'html_url': null,
      };
      final dto = GithubRepoDto.fromJson(json);
      expect(dto.description, isNull);
      expect(dto.stargazersCount, 0);
      expect(dto.forksCount, 0);
      expect(dto.language, isNull);
      expect(dto.license, isNull);
      expect(dto.topics, isEmpty);
      expect(dto.createdAt, isNull);
      expect(dto.updatedAt, isNull);
      expect(dto.htmlUrl, isNull);
    });
  });

  group('GithubSearchResultDto / GithubUserDto 解析', () {
    test('搜索结果聚合字段', () {
      const json = {
        'total_count': 1,
        'incomplete_results': false,
        'items': [kSampleRepoJson],
      };
      final res = GithubSearchResultDto.fromJson(json);
      expect(res.totalCount, 1);
      expect(res.incompleteResults, false);
      expect(res.items, hasLength(1));
      expect(res.items.first.fullName, 'owner/repo');
    });

    test('用户字段', () {
      const json = {
        'login': 'octocat',
        'avatar_url': 'https://avatars/octocat',
        'name': 'The Octocat',
        'followers': 42,
        'bio': 'Hi',
      };
      final user = GithubUserDto.fromJson(json);
      expect(user.login, 'octocat');
      expect(user.name, 'The Octocat');
      expect(user.followers, 42);
      expect(user.bio, 'Hi');
    });
  });
}
