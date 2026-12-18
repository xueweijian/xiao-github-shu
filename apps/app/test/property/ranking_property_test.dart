// 热榜单调与涨星语义（I2 / I3）+ Bug 回归 #3：HotRange 全覆盖。
import 'dart:math' show min;

import 'package:glados/glados.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/utils/ranking.dart';

void main() {
  group('Bug #3 HotRange 全覆盖', () {
    test('每个枚举值都被 buildRanking 接受且返回非空榜单', () {
      for (final range in HotRange.values) {
        final ranked = buildRanking(seedRepos, range);
        expect(ranked, isNotEmpty, reason: '$range 结果为空');
      }
    });

    test('rank 从 1 连续递增', () {
      for (final range in HotRange.values) {
        final ranked = buildRanking(seedRepos, range);
        for (var i = 0; i < ranked.length; i++) {
          expect(ranked[i].rank, i + 1, reason: '$range rank 不连续');
        }
      }
    });
  });

  group('I2 热榜单调', () {
    test('total 按 stars 非增；delta 非负', () {
      final ranked = buildRanking(seedRepos, HotRange.total);
      for (var i = 1; i < ranked.length; i++) {
        expect(ranked[i].repo.stats.stars,
            lessThanOrEqualTo(ranked[i - 1].repo.stats.stars));
        expect(ranked[i].delta, greaterThanOrEqualTo(0));
      }
    });

    for (final range in [HotRange.day1, HotRange.day3, HotRange.day7, HotRange.arena]) {
      test('$range 按 delta 非增，同 delta 按 stars 非增', () {
        final ranked = buildRanking(seedRepos, range);
        for (var i = 1; i < ranked.length; i++) {
          final a = ranked[i - 1];
          final b = ranked[i];
          expect(b.delta, lessThanOrEqualTo(a.delta), reason: '$range delta 未非增');
          if (a.delta == b.delta) {
            expect(b.repo.stats.stars, lessThanOrEqualTo(a.repo.stats.stars),
                reason: '$range 同 delta 时 stars 未非增');
          }
          expect(b.delta, greaterThanOrEqualTo(0));
        }
      });
    }

    test('darkHorse 全量 stars<50000 且按 delta/stars 非增', () {
      final ranked = buildRanking(seedRepos, HotRange.darkHorse);
      for (final e in ranked) {
        expect(e.repo.stats.stars, lessThan(50000));
      }
      for (var i = 1; i < ranked.length; i++) {
        final va = ranked[i - 1].delta / (ranked[i - 1].repo.stats.stars < 1 ? 1 : ranked[i - 1].repo.stats.stars);
        final vb = ranked[i].delta / (ranked[i].repo.stats.stars < 1 ? 1 : ranked[i].repo.stats.stars);
        expect(vb, lessThanOrEqualTo(va));
      }
    });

    test('榜单长度 = min(limit, 候选数)', () {
      for (final range in HotRange.values) {
        final candidates = range == HotRange.darkHorse
            ? seedRepos.where((r) => r.stats.stars < 50000).length
            : seedRepos.length;
        for (final limit in [1, 5, 30]) {
          final ranked = buildRanking(seedRepos, range, limit: limit);
          expect(ranked.length, min(limit, candidates), reason: '$range limit=$limit 长度不符');
        }
      }
    });
  });

  group('I3 涨星语义', () {
    test('空快照 / days<=0 返回 0', () {
      expect(starDelta(const [], 7), 0);
      expect(starDelta(seedRepos.first.snapshots, 0), 0);
      expect(starDelta(seedRepos.first.snapshots, -3), 0);
    });

    Glados<List<int>>(any.listWithLength(7, any.intInRange(0, 500)))
        .test('相同快照涨星为 0', (growth) {
      final snaps = [
        StarSnapshot(date: '2026-12-10', stars: growth.fold<int>(0, (a, b) => a + b)),
        StarSnapshot(date: '2026-12-17', stars: growth.fold<int>(0, (a, b) => a + b)),
      ];
      expect(starDelta(snaps, 7), 0);
    });

    Glados2<int, List<int>>(
      any.intInRange(0, 100000),
      any.listWithLength(7, any.intInRange(0, 500)),
    ).test('单调增快照：窗口越长 delta 不更小', (stars, growth) {
      var cur = stars;
      final snaps = <StarSnapshot>[StarSnapshot(date: '2026-12-10', stars: cur)];
      for (final g in growth) {
        cur += g;
        snaps.add(StarSnapshot(date: '2026-12-17', stars: cur));
      }
      final d1 = starDelta(snaps, 1);
      final d7 = starDelta(snaps, 7);
      expect(d7, greaterThanOrEqualTo(d1), reason: '长窗口 delta 反而更小');
    });

    Glados2<int, List<int>>(
      any.intInRange(0, 100000),
      any.listWithLength(7, any.intInRange(0, 500)),
    ).test('starVelocity == delta / days', (stars, growth) {
      var cur = stars;
      final snaps = <StarSnapshot>[StarSnapshot(date: '2026-12-10', stars: cur)];
      for (final g in growth) {
        cur += g;
        snaps.add(StarSnapshot(date: '2026-12-17', stars: cur));
      }
      for (final days in [1, 3, 7]) {
        expect(starVelocity(snaps, days), closeTo(starDelta(snaps, days) / days, 1e-9));
      }
      expect(starVelocity(snaps, 0), 0);
    });
  });
}
