import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/seed_data.dart';
import '../models/models.dart';

/// 全局可变的用户态（内存态 + 可选本地持久化）。
/// 所有写操作集中在这里，页面只读 [AppState] 并调用 [AppController] 的方法。
class AppState {
  const AppState({
    this.likedIds = const {},
    this.starredIds = const {},
    this.savedIds = const {},
    this.followedAuthors = const {'astral-sh', 'immich-app', 'excalidraw'},
    this.notes = const [],
    this.comments = const {},
    this.wishes = const [],
    this.supportedWishIds = const {},
    this.teamUps = const [],
    this.published = const [],
    this.joinedTeamUpIds = const {},
    this.readMessageIds = const {},
    this.myStarTags = const {},
    this.votedBattle = const {},
    this.githubConnected = false,
    this.onboardingSeen = false,
    this.userLogin = 'geek_user',
    this.userName = '小 github 叔',
    this.notesInitialized = false,
    this.wishesInitialized = false,
    this.teamUpsInitialized = false,
    this.commentsInitialized = false,
  });

  final Set<String> likedIds;
  final Set<String> starredIds;
  final Set<String> savedIds;
  final Set<String> followedAuthors;
  final List<PrivateNote> notes;
  final Map<String, List<Comment>> comments;
  final List<WishItem> wishes;
  final Set<String> supportedWishIds;
  final List<TeamUpPost> teamUps;
  final List<Repo> published;
  final Set<String> joinedTeamUpIds;
  final Set<String> readMessageIds;

  /// Star 宝库的手动归类：repoId → 标签
  final Map<String, String> myStarTags;

  /// 斗兽场投票：battleId → 'left' | 'right'
  final Map<String, String> votedBattle;
  final bool githubConnected;
  final bool onboardingSeen;
  final String userLogin;
  final String userName;

  // 以下四个是「是否已灌入种子」的懒加载标记
  final bool notesInitialized;
  final bool wishesInitialized;
  final bool teamUpsInitialized;
  final bool commentsInitialized;

  AppState copyWith({
    Set<String>? likedIds,
    Set<String>? starredIds,
    Set<String>? savedIds,
    Set<String>? followedAuthors,
    List<PrivateNote>? notes,
    Map<String, List<Comment>>? comments,
    List<WishItem>? wishes,
    Set<String>? supportedWishIds,
    List<TeamUpPost>? teamUps,
    List<Repo>? published,
    Set<String>? joinedTeamUpIds,
    Set<String>? readMessageIds,
    Map<String, String>? myStarTags,
    Map<String, String>? votedBattle,
    bool? githubConnected,
    bool? onboardingSeen,
    String? userLogin,
    String? userName,
    bool? notesInitialized,
    bool? wishesInitialized,
    bool? teamUpsInitialized,
    bool? commentsInitialized,
  }) {
    return AppState(
      likedIds: likedIds ?? this.likedIds,
      starredIds: starredIds ?? this.starredIds,
      savedIds: savedIds ?? this.savedIds,
      followedAuthors: followedAuthors ?? this.followedAuthors,
      notes: notes ?? this.notes,
      comments: comments ?? this.comments,
      wishes: wishes ?? this.wishes,
      supportedWishIds: supportedWishIds ?? this.supportedWishIds,
      teamUps: teamUps ?? this.teamUps,
      published: published ?? this.published,
      joinedTeamUpIds: joinedTeamUpIds ?? this.joinedTeamUpIds,
      readMessageIds: readMessageIds ?? this.readMessageIds,
      myStarTags: myStarTags ?? this.myStarTags,
      votedBattle: votedBattle ?? this.votedBattle,
      githubConnected: githubConnected ?? this.githubConnected,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      userLogin: userLogin ?? this.userLogin,
      userName: userName ?? this.userName,
      notesInitialized: notesInitialized ?? this.notesInitialized,
      wishesInitialized: wishesInitialized ?? this.wishesInitialized,
      teamUpsInitialized: teamUpsInitialized ?? this.teamUpsInitialized,
      commentsInitialized: commentsInitialized ?? this.commentsInitialized,
    );
  }
}

class AppController extends Notifier<AppState> {
  @override
  AppState build() {
    // 首帧默认带 2 条收藏，让「我的收藏」不是空页
    return const AppState(savedIds: {'mochidiffusion', 'immich'});
  }

  void _persist() {
    LocalStore.writeJson('app_state', {
      'likedIds': state.likedIds.toList(),
      'starredIds': state.starredIds.toList(),
      'savedIds': state.savedIds.toList(),
      'followedAuthors': state.followedAuthors.toList(),
      'myStarTags': state.myStarTags,
      'githubConnected': state.githubConnected,
      'onboardingSeen': state.onboardingSeen,
      'userLogin': state.userLogin,
      'userName': state.userName,
    });
  }

  void restoreFromLocal() {
    final raw = LocalStore.readJson('app_state');
    if (raw is! Map) return;
    Set<String> setOf(Object? v) => (v is List) ? v.map((e) => '$e').toSet() : <String>{};
    state = state.copyWith(
      likedIds: setOf(raw['likedIds']),
      starredIds: setOf(raw['starredIds']),
      savedIds: setOf(raw['savedIds']),
      followedAuthors: raw['followedAuthors'] == null ? state.followedAuthors : setOf(raw['followedAuthors']),
      myStarTags: (raw['myStarTags'] is Map)
          ? (raw['myStarTags'] as Map).map((k, v) => MapEntry('$k', '$v'))
          : state.myStarTags,
      githubConnected: raw['githubConnected'] == true,
      onboardingSeen: raw['onboardingSeen'] == true,
      userLogin: (raw['userLogin'] as String?) ?? state.userLogin,
      userName: (raw['userName'] as String?) ?? state.userName,
    );
  }

  Set<String> _toggle(Set<String> source, String id) {
    final next = {...source};
    if (!next.add(id)) next.remove(id);
    return next;
  }

  void toggleLike(String repoId) {
    state = state.copyWith(likedIds: _toggle(state.likedIds, repoId));
    _persist();
  }

  bool toggleStar(String repoId) {
    final next = _toggle(state.starredIds, repoId);
    state = state.copyWith(starredIds: next);
    _persist();
    return next.contains(repoId);
  }

  void toggleSave(String repoId) {
    state = state.copyWith(savedIds: _toggle(state.savedIds, repoId));
    _persist();
  }

  void toggleFollowAuthor(String login) {
    state = state.copyWith(followedAuthors: _toggle(state.followedAuthors, login));
    _persist();
  }

  void connectGithub({String login = 'geek_user'}) {
    state = state.copyWith(githubConnected: true, userLogin: login, onboardingSeen: true);
    _persist();
  }

  void disconnectGithub() {
    state = state.copyWith(githubConnected: false);
    _persist();
  }

  void markOnboardingSeen() {
    state = state.copyWith(onboardingSeen: true);
    _persist();
  }

  void setMyStarTag(String repoId, String tag) {
    final next = {...state.myStarTags, repoId: tag};
    state = state.copyWith(myStarTags: next);
    _persist();
  }

  /// ---- 评论 ----
  void _ensureComments(String repoId) {
    if (state.commentsInitialized && state.comments.containsKey(repoId)) return;
    final merged = {...state.comments};
    merged.putIfAbsent(repoId, () => seedComments[repoId] ?? const []);
    state = state.copyWith(comments: merged, commentsInitialized: true);
  }

  List<Comment> commentsFor(String repoId) {
    if (state.commentsInitialized && state.comments.containsKey(repoId)) {
      return state.comments[repoId]!;
    }
    return seedComments[repoId] ?? const [];
  }

  void addComment(String repoId, String content, {String? replyToId}) {
    final text = content.trim();
    if (text.isEmpty) return;
    _ensureComments(repoId);
    final me = Author(
      login: state.userLogin,
      name: state.userName,
      avatarText: state.userName.isEmpty ? '我' : state.userName.substring(0, 1),
      colorIndex: 2,
    );
    final comment = Comment(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      repoId: repoId,
      author: me,
      content: text,
      createdAt: DateTime.now().toIso8601String(),
    );
    final existing = [...state.comments[repoId] ?? const <Comment>[]];
    if (replyToId == null) {
      existing.insert(0, comment);
    } else {
      final idx = existing.indexWhere((c) => c.id == replyToId);
      if (idx >= 0) {
        existing[idx] = existing[idx].copyWith(replies: [...existing[idx].replies, comment]);
      } else {
        existing.insert(0, comment);
      }
    }
    state = state.copyWith(comments: {...state.comments, repoId: existing});
  }

  void toggleCommentLike(String repoId, String commentId) {
    _ensureComments(repoId);
    List<Comment> mapList(List<Comment> list) => [
          for (final c in list)
            if (c.id == commentId) c.copyWith(likes: c.likes + 1) else c.copyWith(replies: mapList(c.replies)),
        ];
    // 简单实现：只对顶层评论 +1；回复递归 +1
    state = state.copyWith(comments: {...state.comments, repoId: mapList(state.comments[repoId] ?? const [])});
  }

  /// ---- 私人笔记 ----
  void _ensureNotes() {
    if (state.notesInitialized) return;
    state = state.copyWith(notes: [...seedNotes], notesInitialized: true);
  }

  PrivateNote saveNote({String? id, required String repoId, required String title, required String content, List<String> tags = const [], bool? isPinned}) {
    _ensureNotes();
    final now = DateTime.now().toIso8601String();
    final list = [...state.notes];
    final idx = id == null ? -1 : list.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      final prev = list[idx];
      final updated = prev.copyWith(
        title: title.isEmpty ? '未命名灵感' : title,
        content: content,
        updatedAt: now,
        tags: tags,
        isPinned: isPinned ?? prev.isPinned,
      );
      list[idx] = updated;
      state = state.copyWith(notes: list);
      return updated;
    }
    final note = PrivateNote(
      id: 'n-${DateTime.now().microsecondsSinceEpoch}',
      repoId: repoId,
      title: title.isEmpty ? '未命名灵感' : title,
      content: content,
      updatedAt: now,
      tags: tags,
      isPinned: isPinned ?? false,
    );
    list.insert(0, note);
    state = state.copyWith(notes: list);
    return note;
  }

  void deleteNote(String id) {
    _ensureNotes();
    state = state.copyWith(notes: state.notes.where((n) => n.id != id).toList());
  }

  void togglePinNote(String id) {
    _ensureNotes();
    state = state.copyWith(notes: [for (final n in state.notes) if (n.id == id) n.copyWith(isPinned: !n.isPinned) else n]);
  }

  /// ---- 许愿池 ----
  void _ensureWishes() {
    if (state.wishesInitialized) return;
    state = state.copyWith(wishes: [...seedWishes], wishesInitialized: true);
  }

  List<WishItem> get wishes {
    if (state.wishesInitialized) return state.wishes;
    return seedWishes;
  }

  void addWish(String content) {
    final text = content.trim();
    if (text.isEmpty) return;
    _ensureWishes();
    final item = WishItem(
      id: 'w-${DateTime.now().microsecondsSinceEpoch}',
      content: text,
      authorName: state.userName,
      supporters: 1,
      time: '刚刚',
      status: '求立项',
      category: '新愿望',
    );
    state = state.copyWith(wishes: [item, ...state.wishes], supportedWishIds: {...state.supportedWishIds, item.id});
  }

  void supportWish(String wishId) {
    _ensureWishes();
    if (state.supportedWishIds.contains(wishId)) return;
    state = state.copyWith(
      wishes: [for (final w in state.wishes) if (w.id == wishId) WishItem(id: w.id, content: w.content, authorName: w.authorName, supporters: w.supporters + 1, time: w.time, status: w.status, category: w.category) else w],
      supportedWishIds: {...state.supportedWishIds, wishId},
    );
  }

  /// ---- 组队求贤 ----
  void _ensureTeamUps() {
    if (state.teamUpsInitialized) return;
    state = state.copyWith(teamUps: [...seedTeamUps], teamUpsInitialized: true);
  }

  List<TeamUpPost> get teamUps {
    if (state.teamUpsInitialized) return state.teamUps;
    return seedTeamUps;
  }

  void joinTeamUp(String id) {
    _ensureTeamUps();
    if (state.joinedTeamUpIds.contains(id)) return;
    state = state.copyWith(
      teamUps: [for (final t in state.teamUps) if (t.id == id) TeamUpPost(id: t.id, project: t.project, authorName: t.authorName, role: t.role, description: t.description, tags: t.tags, time: t.time, applicants: t.applicants + 1) else t],
      joinedTeamUpIds: {...state.joinedTeamUpIds, id},
    );
  }

  void markMessageRead(String id) {
    state = state.copyWith(readMessageIds: {...state.readMessageIds, id});
  }

  void voteBattle(String battleId, String side) {
    state = state.copyWith(votedBattle: {...state.votedBattle, battleId: side});
  }

  /// ---- 发布项目 ----
  Repo publishRepo({
    required String owner,
    required String name,
    required String titleZh,
    required String summaryZh,
    required List<String> tags,
    String? repoId,
  }) {
    final existing = [...seedRepos, ...state.published].where((r) => r.fullName == '$owner/$name' || r.id == repoId).toList();
    if (existing.isNotEmpty) return existing.first;
    final id = 'published-$owner-$name'.toLowerCase();
    final repo = Repo(
      id: id,
      owner: owner,
      name: name,
      descriptionEn: '$name — 由 $owner 发布的开源项目',
      titleZh: titleZh.isEmpty ? name : titleZh,
      summaryZh: summaryZh.isEmpty ? '作者还没有填写简介。' : summaryZh,
      tags: tags.isEmpty ? const ['开源'] : tags,
      category: RepoCategory.recommend,
      language: 'TypeScript',
      license: 'MIT',
      stats: const RepoStats(stars: 1, forks: 0, contributors: 1),
      languages: const [LanguageSlice('TypeScript', 100)],
      coverIndex: 5,
      createdAt: '2026-12-17',
      updatedAt: '2026-12-17',
      snapshots: const [StarSnapshot(date: '2026-12-17', stars: 1)],
      deployLevel: DeployLevel.cli,
      health: HealthLevel.thriving,
      author: Author(login: state.userLogin, name: state.userName, avatarText: state.userName.isEmpty ? '我' : state.userName.substring(0, 1), colorIndex: 2),
      likes: 0,
      genuine: 100,
      isNew: true,
    );
    state = state.copyWith(published: [repo, ...state.published]);
    return repo;
  }
}

final appStateProvider = NotifierProvider<AppController, AppState>(AppController.new);
