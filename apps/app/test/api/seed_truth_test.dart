// P0-1 种子真实性守护：禁止把演示 / 伪造信息当作真实仓库事实展示。
// - openmtp 真实为 macOS 经 USB 管理安卓文件的 Electron(JS) 工具，不是网页 / 局域网秒传。
// - mochidiffusion 真实 forks ≈ 363，不是写死的 512。
// - DTO → 领域模型映射必须保真 stars / forks / language / license。
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/bff_mapper.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/github_dto.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';

Repo _byId(String id) => seedRepos.firstWhere((r) => r.id == id);

void main() {
  group('openmtp 种子事实', () {
    final repo = _byId('openmtp');

    test('语言为 JavaScript（Electron 应用）', () {
      expect(repo.language, 'JavaScript');
      expect(repo.languages.first.language, 'JavaScript');
      expect(repo.languages.fold<double>(0, (a, l) => a + l.percent), closeTo(100, 0.5));
    });

    test('标题 / 简介围绕 USB 传输安卓文件，不再出现网页 / 局域网 / 秒传 / 浏览器', () {
      final haystack = '${repo.titleZh}${repo.summaryZh}';
      for (final banned in ['网页', '局域网', '秒传', '浏览器']) {
        expect(haystack, isNot(contains(banned)), reason: 'openmtp 文案仍含禁用词「$banned」');
      }
      expect(haystack, contains('USB'));
      expect(haystack, contains('安卓'));
    });

    test('标签为 Android / USB 传输 / macOS；无网页 Demo 入口', () {
      expect(repo.tags, containsAll(['Android', 'USB 传输', 'macOS']));
      expect(repo.quickTry, isFalse);
      expect(repo.demoUrl, isNull);
    });
  });

  group('mochidiffusion 种子事实', () {
    final repo = _byId('mochidiffusion');

    test('forks 为真实值 363；Swift / GPL-3.0 / stars 保持', () {
      expect(repo.stats.forks, 363);
      expect(repo.language, 'Swift');
      expect(repo.license, 'GPL-3.0');
      expect(repo.stats.stars, greaterThanOrEqualTo(8000));
    });
  });

  group('DTO → 领域模型映射保真', () {
    test('stars / forks / language / license 与 DTO 一致', () {
      final dto = GithubRepoDto.fromJson(const {
        'id': 555,
        'full_name': 'owner/kit',
        'name': 'kit',
        'owner': {'login': 'owner'},
        'description': 'mapping check',
        'stargazers_count': 4242,
        'forks_count': 77,
        'language': 'Kotlin',
        'license': {'spdx_id': 'Apache-2.0'},
        'topics': ['cli'],
      });
      final repo = repoFromDto(dto);

      expect(repo.stats.stars, 4242);
      expect(repo.stats.forks, 77);
      expect(repo.language, 'Kotlin');
      expect(repo.license, 'Apache-2.0');
    });

    test('远端详情成功后 source=remote，数值来自远端而非种子', () async {
      final remote = repoFromDto(GithubRepoDto.fromJson(const {
        'id': 9001,
        'full_name': 'owner/remote-kit',
        'name': 'remote-kit',
        'owner': {'login': 'owner'},
        'description': 'remote',
        'stargazers_count': 9999,
        'forks_count': 888,
        'language': 'Kotlin',
        'license': {'spdx_id': 'MIT'},
      }));
      final repository = RepoRepository(FakeRepoRemoteSource(byFullName: (_) => remote), fallback: const []);

      final res = await repository.fetch('owner/remote-kit');

      expect(res.source, 'remote');
      expect(res.repos.first.stats.stars, 9999);
      expect(res.repos.first.stats.forks, 888);
      expect(res.repos.first.language, 'Kotlin');
      expect(res.repos.first.license, 'MIT');
    });
  });
}
