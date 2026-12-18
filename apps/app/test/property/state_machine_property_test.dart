// 状态机属性（I7）：对合、幂等、计数与唯一性。
import 'package:glados/glados.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'support/gen.dart';

void main() {
  ProviderContainer makeContainer() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    return c;
  }

  group('I7 切换类操作对合（involution）', () {
    Glados<String>(fuzzTextGen()).test('toggleLike 连点两次恢复原状', (id) {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final before = c.read(appStateProvider).likedIds;
      controller.toggleLike(id);
      controller.toggleLike(id);
      expect(c.read(appStateProvider).likedIds, before, reason: 'toggleLike 未对合');
    });

    Glados<String>(fuzzTextGen()).test('toggleSave 连点两次恢复原状', (id) {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final before = c.read(appStateProvider).savedIds;
      controller.toggleSave(id);
      controller.toggleSave(id);
      expect(c.read(appStateProvider).savedIds, before, reason: 'toggleSave 未对合');
    });

    Glados<String>(fuzzTextGen()).test('toggleStar 连点两次恢复原状', (id) {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final before = c.read(appStateProvider).starredIds;
      controller.toggleStar(id);
      controller.toggleStar(id);
      expect(c.read(appStateProvider).starredIds, before, reason: 'toggleStar 未对合');
    });

    Glados<String>(fuzzTextGen()).test('toggleFollowAuthor 连点两次恢复原状', (login) {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final before = c.read(appStateProvider).followedAuthors;
      controller.toggleFollowAuthor(login);
      controller.toggleFollowAuthor(login);
      expect(c.read(appStateProvider).followedAuthors, before, reason: 'toggleFollowAuthor 未对合');
    });

    Glados<String>(fuzzTextGen()).test('toggleStar 返回值 == 调用后集合是否包含该 id', (id) {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final added = controller.toggleStar(id);
      final after = c.read(appStateProvider).starredIds.contains(id);
      expect(added, after);
    });
  });

  group('I7 评论', () {
    test('非空文本使顶层评论 +1；空 / 空白不改变状态', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      const repoId = 'openmtp';
      final before = controller.commentsFor(repoId).length;

      controller.addComment(repoId, '  一条新评论  ');
      expect(controller.commentsFor(repoId).length, before + 1);

      controller.addComment(repoId, '');
      controller.addComment(repoId, '   \t\n ');
      expect(controller.commentsFor(repoId).length, before + 1);
    });

    test('回复不改变顶层条数，目标评论 replies +1', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      const repoId = 'openmtp';
      const parentId = 'c1';
      final beforeTop = controller.commentsFor(repoId).length;
      final parentBefore =
          controller.commentsFor(repoId).firstWhere((x) => x.id == parentId);
      final repliesBefore = parentBefore.replies.length;

      controller.addComment(repoId, '回复内容', replyToId: parentId);
      final afterTop = controller.commentsFor(repoId).length;
      final parentAfter =
          controller.commentsFor(repoId).firstWhere((x) => x.id == parentId);
      expect(afterTop, beforeTop);
      expect(parentAfter.replies.length, repliesBefore + 1);
    });

    test('toggleCommentLike 只 +1', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      const repoId = 'openmtp';
      const commentId = 'c2';
      final before = controller
          .commentsFor(repoId)
          .firstWhere((x) => x.id == commentId)
          .likes;
      controller.toggleCommentLike(repoId, commentId);
      final after = controller
          .commentsFor(repoId)
          .firstWhere((x) => x.id == commentId)
          .likes;
      expect(after, before + 1);
    });
  });

  group('I7 许愿 / 组队 / 投票幂等', () {
    test('supportWish 同一 wishId 连点两次 supporters 只 +1', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      const wishId = 'w1';
      controller.supportWish(wishId);
      controller.supportWish(wishId);
      final after = c.read(appStateProvider).wishes.firstWhere((w) => w.id == wishId);
      final seeded = seedWishes.firstWhere((w) => w.id == wishId);
      expect(after.supporters, seeded.supporters + 1);
    });

    test('joinTeamUp 同一 id 连点两次 applicants 只 +1', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      const teamId = 't1';
      controller.joinTeamUp(teamId);
      controller.joinTeamUp(teamId);
      final after = c.read(appStateProvider).teamUps.firstWhere((t) => t.id == teamId);
      final seeded = seedTeamUps.firstWhere((t) => t.id == teamId);
      expect(after.applicants, seeded.applicants + 1);
    });

    test('voteBattle 重复投同侧只记一票（覆盖不累加）', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      const battleId = 'b1';
      final seedBattle = seedBattles.firstWhere((b) => b.id == battleId);
      controller.voteBattle(battleId, 'left');
      controller.voteBattle(battleId, 'left');
      expect(c.read(appStateProvider).votedBattle[battleId], 'left');
      final voted = c.read(battlesProvider).firstWhere((b) => b.id == battleId);
      expect(voted.leftVotes, seedBattle.leftVotes + 1);
      expect(voted.rightVotes, seedBattle.rightVotes);
    });
  });

  group('I7 笔记', () {
    test('saveNote 新建使条数 +1；同 id 再存不增加；deleteNote 后不存在', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      // 首次 saveNote 会先把种子笔记灌入状态，故基线取 seedNotes 条数。
      final baseline = seedNotes.length;

      final note = controller.saveNote(repoId: 'openmtp', title: '标题', content: '内容');
      expect(c.read(appStateProvider).notes.length, baseline + 1);

      controller.saveNote(id: note.id, repoId: 'openmtp', title: '标题2', content: '内容2');
      expect(c.read(appStateProvider).notes.length, baseline + 1);

      controller.deleteNote(note.id);
      expect(c.read(appStateProvider).notes.any((n) => n.id == note.id), isFalse);
    });
  });

  group('I7 愿望与发布', () {
    test('addWish 空白不生效', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final before = c.read(appStateProvider).wishes.length;
      controller.addWish('');
      controller.addWish('   \n');
      expect(c.read(appStateProvider).wishes.length, before);
    });

    test('publishRepo 同名不重复入库；fullName == owner/name', () {
      final c = makeContainer();
      final controller = c.read(appStateProvider.notifier);
      final before = c.read(appStateProvider).published.length;

      final repo = controller.publishRepo(
        owner: 'fuzz-owner',
        name: 'fuzz-name',
        titleZh: 'fuzz',
        summaryZh: 'fuzz',
        tags: ['fuzz'],
      );
      expect(repo.fullName, 'fuzz-owner/fuzz-name');
      expect(c.read(appStateProvider).published.length, before + 1);

      final again = controller.publishRepo(
        owner: 'fuzz-owner',
        name: 'fuzz-name',
        titleZh: 'fuzz',
        summaryZh: 'fuzz',
        tags: ['fuzz'],
      );
      expect(again.id, repo.id);
      expect(c.read(appStateProvider).published.length, before + 1);
    });
  });
}
