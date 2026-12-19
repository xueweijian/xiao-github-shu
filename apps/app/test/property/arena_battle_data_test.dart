// 斗兽场数据一致性守护：标题与对战项目一致、评论按场独立、无写死模板套话。
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/data/seed_data.dart';

void main() {
  group('斗兽场数据一致性', () {
    test('标题中的两个项目名 == 对战卡左右项目名', () {
      expect(seedBattles, isNotEmpty);
      for (final b in seedBattles) {
        final parts = b.title.trim().split(RegExp(r'\s+vs\s+', caseSensitive: false));
        expect(parts.length, 2, reason: '标题格式应为「A vs B」：${b.title}');
        expect(parts[0].trim(), b.left.name, reason: '标题左侧与 left 不一致（${b.id}）');
        expect(parts[1].trim(), b.right.name, reason: '标题右侧与 right 不一致（${b.id}）');
      }
    });

    test('两场 PK 的评论互不相同：用户/点赞组合与文本均不重复', () {
      expect(seedBattles.length, greaterThanOrEqualTo(2));
      final a = seedBattles[0].comments;
      final c = seedBattles[1].comments;
      expect(a, isNotEmpty);
      expect(c, isNotEmpty);

      final aTexts = a.map((e) => e.text).toSet();
      final cTexts = c.map((e) => e.text).toSet();
      expect(aTexts.intersection(cTexts), isEmpty, reason: '两场评论文本重复');

      final aKeys = a.map((e) => '${e.authorName}:${e.likes}').toSet();
      final cKeys = c.map((e) => '${e.authorName}:${e.likes}').toSet();
      expect(aKeys.intersection(cKeys), isEmpty, reason: '两场评论用户/点赞组合完全相同');
    });

    test('每场评论 2-3 条，作者/点赞合法，且不含写死模板套话', () {
      for (final b in seedBattles) {
        expect(b.comments.length, greaterThanOrEqualTo(2), reason: '${b.id} 评论条数过少');
        expect(b.comments.length, lessThanOrEqualTo(3), reason: '${b.id} 评论条数过多');
        for (final c in b.comments) {
          expect(c.authorName, isNot(isEmpty));
          expect(c.avatar, isNot(isEmpty));
          expect(c.likes, greaterThanOrEqualTo(0));
          expect(c.text, isNot(contains('多端同步无感')));
          expect(c.text, isNot(contains('值得一试')));
        }
      }
    });

    test('雷达维度与分值按场独立，两场配置不完全相同', () {
      expect(seedBattles.length, greaterThanOrEqualTo(2));
      final a = seedBattles[0];
      final c = seedBattles[1];
      expect(a.dimensions, isNot(equals(c.dimensions)));
      expect(
        [...a.leftScores, ...a.rightScores],
        isNot(equals([...c.leftScores, ...c.rightScores])),
      );
      expect(a.leftScores.length, a.dimensions.length);
      expect(a.rightScores.length, a.dimensions.length);
      expect(c.leftScores.length, c.dimensions.length);
      expect(c.rightScores.length, c.dimensions.length);
    });
  });
}
