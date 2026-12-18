// 结构化 / 枚举全覆盖 / 仓储兜底的确定性不变量（非 fuzz）。
//
// 与 `ranking_property_test.dart`、`seed_invariants_test.dart` 互补：这里只做
// 枚举全集穷举与纯结构断言，不生成随机输入，便于把「可形式化」的不变量落到
// 可执行检查上。对应 docs/09 中 I1（合集自洽）、I2（枚举全覆盖）、
// 仓储兜底「永不抛 + 兜底长度恒定」条目。
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/fake_remote.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/utils/ranking.dart';

void main() {
  group('合集自洽（I1 补充）', () {
    test('每个合集 items 非空、repoCount == items.length、条目均来自 seedRepos', () {
      final repoIds = seedRepos.map((r) => r.id).toSet();
      for (final c in seedCollections) {
        expect(c.items, isNotEmpty, reason: '合集 ${c.id} 为空');
        expect(c.repoCount, c.items.length,
            reason: '合集 ${c.id} repoCount=${c.repoCount} ≠ items.length=${c.items.length}');
        for (final r in c.items) {
          expect(repoIds.contains(r.id), isTrue, reason: '合集 ${c.id} 含非种子仓库 ${r.id}');
        }
      }
    });
  });

  group('枚举全覆盖（I2 补充）', () {
    test('每个 HotRange 枚举都被 buildRanking 接受并返回非空榜单', () {
      for (final range in HotRange.values) {
        final list = buildRanking(seedRepos, range);
        expect(list, isNotEmpty, reason: 'range=$range 返回空榜单');
        for (var i = 0; i < list.length; i++) {
          expect(list[i].rank, i + 1, reason: 'range=$range rank 不连续');
        }
      }
    });

    test('每个 RepoCategory / FeedTab 枚举都被 filterFeed 接受且不抛异常', () {
      for (final category in RepoCategory.values) {
        final list = filterFeed(seedRepos, tab: FeedTab.discover, category: category);
        expect(list, isNotNull, reason: 'category=$category 抛出异常');
      }
      for (final tab in FeedTab.values) {
        final list = filterFeed(seedRepos, tab: tab, category: null);
        expect(list, isNotNull, reason: 'tab=$tab 抛出异常');
      }
    });
  });

  group('仓储兜底（永不抛 + 兜底长度恒定）', () {
    test('远端抛异常时 trending/fetch 兜底种子，长度恒定且不向调用方抛异常', () async {
      final failing = FakeRepoRemoteSource(error: Exception('远端不可用'));
      final repo = RepoRepository(failing);

      final feed = await repo.trending();
      expect(feed.source, 'seed');
      expect(feed.repos.length, seedRepos.length, reason: '兜底长度 ≠ seedRepos 长度');
      expect(feed.error, isNotNull);

      final single = await repo.fetch('not-a/repo');
      expect(single.source, 'seed');
      expect(single.repos.length, seedRepos.length, reason: 'fetch 兜底长度 ≠ seedRepos 长度');
    });

    test('远端返回空列表时 trending 同样兜底种子', () async {
      final empty = FakeRepoRemoteSource();
      final repo = RepoRepository(empty);
      final feed = await repo.trending();
      expect(feed.source, 'seed');
      expect(feed.repos.length, seedRepos.length);
    });
  });
}
