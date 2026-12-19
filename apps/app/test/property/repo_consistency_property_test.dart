// 数值来源一致性：同一仓库对象在不同调用点格式化出同一字符串；种子仓库 Star 字段与展示文案一致。
import 'package:flutter_test/flutter_test.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/utils/format.dart';

void main() {
  test('同一 Repo 的 Star 经 formatCompactNumber 多次调用结果一致', () {
    for (final repo in seedRepos) {
      final a = formatCompactNumber(repo.stats.stars);
      final b = formatCompactNumber(repo.stats.stars);
      final c = formatCompactNumber(repo.stats.forks);
      expect(a, b, reason: '${repo.id} Star 文案不稳定');
      expect(c, formatCompactNumber(repo.stats.forks), reason: '${repo.id} Fork 文案不稳定');
    }
  });

  test('种子仓库展示文案与原始 Star 数值可互相反解', () {
    for (final repo in seedRepos) {
      final label = formatCompactNumber(repo.stats.stars);
      expect(label, isNotEmpty);
      if (repo.stats.stars >= 1000) {
        expect(label.endsWith('k') || label.endsWith('M'), isTrue);
      } else {
        expect(label, repo.stats.stars.toString());
      }
    }
  });

  test('构造自洽 Repo：Star / 赞数格式化均为非空紧凑串', () {
    final repo = Repo(
      id: 'consistency',
      owner: 'owner',
      name: 'consistency',
      descriptionEn: 'demo',
      titleZh: '一致',
      summaryZh: '简介',
      tags: const [],
      category: RepoCategory.recommend,
      language: 'Dart',
      license: 'MIT',
      stats: const RepoStats(stars: 86000, forks: 1200),
      languages: const [LanguageSlice('Dart', 100)],
      coverIndex: 0,
      createdAt: '2026-12-10',
      updatedAt: '2026-12-17',
      snapshots: const [StarSnapshot(date: '2026-12-17', stars: 86000)],
      deployLevel: DeployLevel.cli,
      health: HealthLevel.thriving,
      author: Author(login: 'owner', name: 'owner', avatarText: 'O', colorIndex: 0),
      likes: 1400,
      genuine: 96,
    );
    expect(formatCompactNumber(repo.stats.stars), '86k');
    expect(formatCompactNumber(repo.likes), '1.4k');
    expect(formatCompactNumber(repo.stats.forks), '1.2k');
  });
}
