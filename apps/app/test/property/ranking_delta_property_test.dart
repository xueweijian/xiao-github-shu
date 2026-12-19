// 热榜涨星语义属性：delta 为区间真实差分，且不超过总星；缺快照 delta=0。
import 'package:glados/glados.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/utils/ranking.dart';

import 'support/gen.dart';

void main() {
  group('I2 涨星边界：delta ≤ stars', () {
    for (final range in HotRange.values) {
      test('种子仓库 × $range：0 ≤ delta ≤ stars', () {
        final ranked = buildRanking(seedRepos, range);
        for (final e in ranked) {
          expect(e.delta, greaterThanOrEqualTo(0), reason: '${e.repo.id} delta 为负');
          expect(e.delta, lessThanOrEqualTo(e.repo.stats.stars), reason: '${e.repo.id} delta 超过总星');
        }
      });
    }
  });

  group('I2 差分一致性：delta = 快照差分，不等于总星', () {
    Glados2<int, List<int>>(
      any.intInRange(100, 100000),
      any.listWithLength(7, any.intInRange(0, 500)),
    ).test('day1/3/7 delta 与 starDelta 一致；total 用今日差分而非总星', (stars, growth) {
      final repo = fuzzRepo(id: 'fuzz-delta', stars: stars, growth: growth);
      final snaps = repo.snapshots;
      final now = DateTime.utc(2026, 12, 17);

      final total = buildRanking([repo], HotRange.total, today: now).first;
      expect(total.delta, starDelta(snaps, 1, today: now), reason: '总榜 delta 应为今日差分');
      expect(total.delta, isNot(equals(total.repo.stats.stars)), reason: '总榜 delta 不得等于总星');

      final d1 = buildRanking([repo], HotRange.day1, today: now).first;
      expect(d1.delta, starDelta(snaps, 1, today: now));
      final d3 = buildRanking([repo], HotRange.day3, today: now).first;
      expect(d3.delta, starDelta(snaps, 3, today: now));
      final d7 = buildRanking([repo], HotRange.day7, today: now).first;
      expect(d7.delta, starDelta(snaps, 7, today: now));
    });

    test('两天快照：delta = latest − past，且不等于总星', () {
      final snaps = [
        StarSnapshot(date: '2026-12-16', stars: 1000),
        StarSnapshot(date: '2026-12-17', stars: 1234),
      ];
      expect(starDelta(snaps, 1, today: DateTime.utc(2026, 12, 17)), 234);
      expect(234, isNot(equals(1234)));
    });
  });

  group('I2 缺快照兜底', () {
    test('空快照：所有 range delta=0', () {
      final repo = Repo(
        id: 'no-snap',
        owner: 'fuzz-owner',
        name: 'no-snap',
        descriptionEn: 'no snapshots',
        titleZh: '无快照',
        summaryZh: '简介',
        tags: const [],
        category: RepoCategory.recommend,
        language: 'Dart',
        license: 'MIT',
        stats: const RepoStats(stars: 5000, forks: 0),
        languages: const [LanguageSlice('Dart', 100)],
        coverIndex: 0,
        createdAt: '2026-12-10',
        updatedAt: '2026-12-17',
        snapshots: const [],
        deployLevel: DeployLevel.cli,
        health: HealthLevel.thriving,
        author: Author(login: 'fuzz-owner', name: 'fuzz-owner', avatarText: 'F', colorIndex: 0),
        likes: 0,
        genuine: 96,
      );
      for (final range in HotRange.values) {
        final ranked = buildRanking([repo], range);
        expect(ranked.first.delta, 0, reason: '$range 缺快照 delta 应为 0');
      }
    });
  });
}
