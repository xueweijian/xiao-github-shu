// 发现流（I4）、搜索（I5）、平替（I6）属性。
import 'package:glados/glados.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:gituncle/core/utils/ranking.dart';
import 'support/gen.dart';

void main() {
  group('I4 发现流', () {
    test('discover + 无分类：结果包含全部仓库', () {
      final result = filterFeed(seedRepos, tab: FeedTab.discover, category: null);
      expect(result.length, seedRepos.length);
      expect(result.map((r) => r.id).toSet(), seedRepos.map((r) => r.id).toSet());
    });

    test('follow 结果 ⊆ 全部仓库且作者都在关注集合内', () {
      final following = {'MochiDiffusion', 'ruff'};
      final result = filterFeed(seedRepos, tab: FeedTab.follow, category: null, following: following);
      expect(result.every((r) => seedRepos.contains(r)), isTrue);
      expect(result.every((r) => following.contains(r.owner)), isTrue);
    });

    test('category 过滤后全部属于该分类（recommend 为全量频道）', () {
      for (final category in RepoCategory.values) {
        final result = filterFeed(seedRepos, tab: FeedTab.discover, category: category);
        // recommend 是「不筛选」的中立频道，不做分类归约断言；其余分类严格归约。
        if (category == RepoCategory.recommend) continue;
        expect(result.every((r) => r.category == category), isTrue,
            reason: '$category 混入其他分类');
      }
    });

    test('latest 按 updatedAt 非增', () {
      final result = filterFeed(seedRepos, tab: FeedTab.latest, category: null);
      for (var i = 1; i < result.length; i++) {
        expect(result[i].updatedAt.compareTo(result[i - 1].updatedAt), lessThanOrEqualTo(0));
      }
    });
  });

  group('I5 搜索', () {
    test('空 / 空白查询返回 []', () {
      expect(searchRepos(seedRepos, ''), isEmpty);
      expect(searchRepos(seedRepos, '   '), isEmpty);
      expect(searchRepos(seedRepos, '\t\n '), isEmpty);
    });

    Glados<String>(fuzzTextGen()).test('命中项的 haystack 必含关键词（大小写不敏感）', (query) {
      final keyword = query.trim().toLowerCase();
      if (keyword.isEmpty) return;
      final result = searchRepos(seedRepos, query);
      for (final r in result) {
        final haystack = [
          r.fullName,
          r.titleZh,
          r.summaryZh,
          r.descriptionEn,
          r.language ?? '',
          ...r.tags,
          r.category.label,
        ].join(' ').toLowerCase();
        expect(haystack.contains(keyword), isTrue, reason: '${r.id} 未命中 $keyword');
      }
    });

    test('用仓库 fullName 搜索必命中自己', () {
      for (final r in seedRepos) {
        final result = searchRepos(seedRepos, r.fullName);
        expect(result.contains(r), isTrue, reason: '搜不到自己：${r.fullName}');
      }
    });

    test('大小写不敏感：大写关键词同样命中', () {
      final r = seedRepos.first;
      final upper = r.fullName.toUpperCase();
      expect(searchRepos(seedRepos, upper).contains(r), isTrue);
    });
  });

  group('I6 平替', () {
    test('空查询返回 []', () {
      expect(alternativesFor(seedAlternatives, ''), isEmpty);
      expect(alternativesFor(seedAlternatives, '  '), isEmpty);
    });

    test('按 paidName 查询结果包含该映射的全部仓库', () {
      for (final m in seedAlternatives) {
        final result = alternativesFor(seedAlternatives, m.paidName);
        for (final r in m.repos) {
          expect(result.contains(r), isTrue, reason: '${m.paidName} 漏掉 ${r.fullName}');
        }
      }
    });
  });
}
