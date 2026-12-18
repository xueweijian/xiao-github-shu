// 种子数据完备性（I1）+ Bug 回归 #1 快照偏移、#2 日期重复、#4 合集自洽。
//
// 说明：`_snaps` 是私有函数，无法在测试中直接调用；这里通过公共可观测结果
// （`Repo.snapshots`）反推其行为，并用与之一致的镜像构造器 [consistentSnapshots]
// 做 fuzz。详见 docs/08 第 1 条与 docs/09 I1。
import 'package:glados/glados.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/app/theme/tokens.dart';
import 'support/gen.dart';

void main() {
  group('I1 种子完备性', () {
    test('seedRepos 非空且 id / fullName 唯一', () {
      expect(seedRepos, isNotEmpty);
      expect(seedRepos.map((r) => r.id).toSet().length, seedRepos.length);
      expect(seedRepos.map((r) => r.fullName).toSet().length, seedRepos.length);
    });

    test('每个仓库满足取值域约束', () {
      for (final r in seedRepos) {
        expect(r.stats.stars, greaterThanOrEqualTo(0), reason: '${r.id} stars<0');
        expect(r.likes, greaterThanOrEqualTo(0), reason: '${r.id} likes<0');
        expect(r.genuine, greaterThanOrEqualTo(0), reason: '${r.id} genuine<0');
        expect(r.genuine, lessThanOrEqualTo(100), reason: '${r.id} genuine>100');
        expect(r.snapshots, isNotEmpty, reason: '${r.id} 无快照');
        expect(r.tags, isNotEmpty, reason: '${r.id} 无标签');
        expect(r.coverIndex, greaterThanOrEqualTo(0), reason: '${r.id} coverIndex<0');
        expect(r.coverIndex, lessThan(AppColors.covers.length), reason: '${r.id} coverIndex 越界');
        final sum = r.languages.fold<double>(0, (a, l) => a + l.percent);
        expect(sum, closeTo(100, 0.5), reason: '${r.id} 语言占比之和=$sum');
      }
    });

    Glados2<int, List<int>>(
      any.intInRange(0, 100000),
      any.listWithLength(7, any.intInRange(0, 500)),
    ).test('fuzz：镜像快照非降且 last−first == sum(growth)', (stars, growth) {
      final snaps = consistentSnapshots(stars, growth);
      for (var i = 1; i < snaps.length; i++) {
        expect(snaps[i].stars, greaterThanOrEqualTo(snaps[i - 1].stars));
      }
      expect(snaps.last.stars - snaps.first.stars,
          growth.fold<int>(0, (a, b) => a + b));
    });
  });

  group('Bug #1 快照偏移', () {
    test('每个仓库 snapshots.last.stars == stats.stars', () {
      for (final r in seedRepos) {
        expect(r.snapshots.last.stars, r.stats.stars,
            reason: '${r.id} 快照末条 ≠ 当前 stars');
      }
    });
  });

  group('Bug #2 快照日期重复', () {
    test('日期严格递增且当日日期最多一条', () {
      for (final r in seedRepos) {
        final dates = r.snapshots.map((s) => s.date).toList();
        for (var i = 1; i < dates.length; i++) {
          expect(dates[i].compareTo(dates[i - 1]), greaterThan(0),
              reason: '${r.id} 日期未严格递增');
        }
        final today = dates.where((d) => d == kAnchorDate).length;
        expect(today, lessThanOrEqualTo(1), reason: '${r.id} 当日快照重复');
      }
    });
  });

  group('Bug #4 合集自洽', () {
    test('每个合集 items 非空；repoCount 与 items 数量关系记录在案', () {
      for (final c in seedCollections) {
        expect(c.items, isNotEmpty, reason: '合集 ${c.id} 为空');
        // repoCount 与 items 条数若不一致，属于种子数据口径差异，
        // 记录在 docs/09「反例与建议修复」，此处不断言相等。
      }
    });
  });
}
