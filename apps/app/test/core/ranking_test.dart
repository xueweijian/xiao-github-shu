import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/utils/ranking.dart';

void main() {
  group('种子数据健壮性', () {
    test('19 个种子仓库且 id 唯一', () {
      expect(seedRepos.length, 19);
      expect(seedRepos.map((r) => r.id).toSet().length, seedRepos.length);
    });

    test('每仓快照最后一条 = 当前 Star，且日期升序', () {
      for (final r in seedRepos) {
        expect(r.snapshots, isNotEmpty, reason: '${r.id} 没有快照');
        expect(r.snapshots.last.stars, r.stats.stars, reason: '${r.id} 快照偏移');
        for (var i = 1; i < r.snapshots.length; i++) {
          expect(r.snapshots[i].date.compareTo(r.snapshots[i - 1].date), greaterThan(0));
          expect(r.snapshots[i].stars, greaterThanOrEqualTo(r.snapshots[i - 1].stars));
        }
      }
    });

    test('评论、笔记、战斗等辅助种子非空', () {
      expect(seedComments['mochidiffusion'], isEmpty);
      expect(seedComments['openmtp'], isNotEmpty);
      expect(seedNotes, isNotEmpty);
      expect(seedBloggers.length, greaterThanOrEqualTo(5));
      expect(seedMessages, isNotEmpty);
      expect(seedWishes, isNotEmpty);
      expect(seedTeamUps, isNotEmpty);
      expect(seedCollections, isNotEmpty);
      expect(seedBattles.length, greaterThanOrEqualTo(2));
      expect(seedAlternatives, isNotEmpty);
      expect(seedHardwareScenes, isNotEmpty);
      expect(seedDownloads, isNotEmpty);
      expect(seedCodeFiles, isNotEmpty);
      expect(seedVisualizations.length, 3);
    });

    test('健康报告工厂按仓库状态产出', () {
      final report = healthReportFor(seedRepos.first);
      expect(report.checks, isNotEmpty);
      expect(report.verdict, isNotEmpty);
      expect(report.ramMb, greaterThan(0));
    });
  });

  group('热榜计算', () {
    test('总榜按 Star 数降序', () {
      final ranking = buildRanking(seedRepos, HotRange.total);
      expect(ranking, isNotEmpty);
      for (var i = 1; i < ranking.length; i++) {
        expect(ranking[i - 1].repo.stats.stars, greaterThanOrEqualTo(ranking[i].repo.stats.stars));
      }
      expect(ranking.first.rank, 1);
    });

    test('1 天榜按近 1 天涨星降序且 delta 非负', () {
      final ranking = buildRanking(seedRepos, HotRange.day1);
      for (var i = 1; i < ranking.length; i++) {
        expect(ranking[i - 1].delta, greaterThanOrEqualTo(ranking[i].delta));
      }
      expect(ranking.first.delta, greaterThan(0));
    });

    test('黑马榜只收 5 万星以下仓库', () {
      final ranking = buildRanking(seedRepos, HotRange.darkHorse);
      expect(ranking, isNotEmpty);
      for (final r in ranking) {
        expect(r.repo.stats.stars, lessThan(50000));
      }
    });

    test('limit 生效', () {
      expect(buildRanking(seedRepos, HotRange.total, limit: 5).length, 5);
    });
  });

  group('发现流 / 搜索 / 平替', () {
    test('关注流只包含已关注作者', () {
      final list = filterFeed(seedRepos, tab: FeedTab.follow, category: null, following: {'sindresorhus'});
      expect(list, isNotEmpty);
      expect(list.every((r) => r.owner == 'sindresorhus'), isTrue);
    });

    test('分类筛选生效', () {
      final list = filterFeed(seedRepos, tab: FeedTab.discover, category: RepoCategory.ai);
      expect(list, isNotEmpty);
      expect(list.every((r) => r.category == RepoCategory.ai), isTrue);
    });

    test('最新流按更新时间降序', () {
      final list = filterFeed(seedRepos, tab: FeedTab.latest, category: null);
      for (var i = 1; i < list.length; i++) {
        expect(list[i - 1].updatedAt.compareTo(list[i].updatedAt), greaterThanOrEqualTo(0));
      }
    });

    test('搜索命中名称、空关键词返回空', () {
      expect(searchRepos(seedRepos, ''), isEmpty);
      final hits = searchRepos(seedRepos, 'immich');
      expect(hits.any((r) => r.id == 'immich'), isTrue);
      expect(searchRepos(seedRepos, '随便一个不存在的词zxcv'), isEmpty);
    });

    test('平替查询命中映射', () {
      final mapping = seedAlternatives.first;
      expect(alternativesFor(seedAlternatives, mapping.paidName), isNotEmpty);
      expect(alternativesFor(seedAlternatives, ''), isEmpty);
    });
  });
}
