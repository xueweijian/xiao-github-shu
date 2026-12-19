// 全局用户态（内存 + 可选 shared_preferences 持久化）。所有写操作集中在 AppController。
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/seed_data.dart';
import '../models/models.dart';


class AppState {
  const AppState({
    this.likedIds = const {}, this.starredIds = const {}, this.savedIds = const {}, this.followedAuthors = const {},
    this.notes = const [], this.comments = const {}, this.wishes = const [], this.supportedWishIds = const {}, this.teamUps = const [], this.published = const [],
    this.joinedTeamUpIds = const {}, this.readMessageIds = const {}, this.myStarTags = const {}, this.votedBattle = const {},
    this.githubConnected = false, this.onboardingSeen = false, this.userLogin = '', this.userName = '', this.githubPat = '',
    this.notesInitialized = false, this.wishesInitialized = false, this.teamUpsInitialized = false, this.commentsInitialized = false, });

  final Set<String> likedIds, starredIds, savedIds, followedAuthors, supportedWishIds, joinedTeamUpIds, readMessageIds;
  final List<PrivateNote> notes;
  final Map<String, List<Comment>> comments;
  final List<WishItem> wishes;
  final List<TeamUpPost> teamUps;
  final List<Repo> published;
  final Map<String, String> myStarTags, votedBattle;
  final bool githubConnected, onboardingSeen, notesInitialized, wishesInitialized, teamUpsInitialized, commentsInitialized;
  final String userLogin, userName, githubPat;

  /// 已登录：已连接且登录名非空。未登录不编造用户名、不假装关注了作者。
  bool get isLoggedIn => githubConnected && userLogin.isNotEmpty;

  AppState copyWith({
    Set<String>? likedIds, Set<String>? starredIds, Set<String>? savedIds, Set<String>? followedAuthors, List<PrivateNote>? notes, Map<String, List<Comment>>? comments,
    List<WishItem>? wishes, Set<String>? supportedWishIds, List<TeamUpPost>? teamUps, List<Repo>? published, Set<String>? joinedTeamUpIds, Set<String>? readMessageIds,
    Map<String, String>? myStarTags, Map<String, String>? votedBattle, bool? githubConnected, bool? onboardingSeen, String? userLogin, String? userName, String? githubPat,
    bool? notesInitialized, bool? wishesInitialized, bool? teamUpsInitialized, bool? commentsInitialized, }) => AppState(
        likedIds: likedIds ?? this.likedIds, starredIds: starredIds ?? this.starredIds, savedIds: savedIds ?? this.savedIds, followedAuthors: followedAuthors ?? this.followedAuthors,
        notes: notes ?? this.notes, comments: comments ?? this.comments, wishes: wishes ?? this.wishes, supportedWishIds: supportedWishIds ?? this.supportedWishIds,
        teamUps: teamUps ?? this.teamUps, published: published ?? this.published, joinedTeamUpIds: joinedTeamUpIds ?? this.joinedTeamUpIds, readMessageIds: readMessageIds ?? this.readMessageIds,
        myStarTags: myStarTags ?? this.myStarTags, votedBattle: votedBattle ?? this.votedBattle, githubConnected: githubConnected ?? this.githubConnected,
        onboardingSeen: onboardingSeen ?? this.onboardingSeen, userLogin: userLogin ?? this.userLogin, userName: userName ?? this.userName, githubPat: githubPat ?? this.githubPat,
        notesInitialized: notesInitialized ?? this.notesInitialized, wishesInitialized: wishesInitialized ?? this.wishesInitialized,
        teamUpsInitialized: teamUpsInitialized ?? this.teamUpsInitialized, commentsInitialized: commentsInitialized ?? this.commentsInitialized, );
}

class AppController extends Notifier<AppState> {
  @override AppState build() => const AppState(savedIds: {'mochidiffusion', 'immich'});

  void _persist() => LocalStore.writeJson('app_state', {
        'likedIds': state.likedIds.toList(), 'starredIds': state.starredIds.toList(), 'savedIds': state.savedIds.toList(), 'followedAuthors': state.followedAuthors.toList(),
        'myStarTags': state.myStarTags, 'githubConnected': state.githubConnected, 'onboardingSeen': state.onboardingSeen, 'userLogin': state.userLogin, 'userName': state.userName,
        // PAT 仅存本机本地存储；不写日志、不上传服务器。
        'githubPat': state.githubPat, });

  void _set(AppState next) {
    state = next;
    _persist();
  }

  void restoreFromLocal() {
    final raw = LocalStore.readJson('app_state');
    if (raw is! Map) return;
    Set<String> setOf(Object? v) => v is List ? v.map((e) => '$e').toSet() : <String>{};
    Map<String, String> mapOf(Object? v) => v is Map ? v.map((k, e) => MapEntry('$k', '$e')) : state.myStarTags;
    state = state.copyWith( likedIds: setOf(raw['likedIds']), starredIds: setOf(raw['starredIds']), savedIds: setOf(raw['savedIds']),
      followedAuthors: raw['followedAuthors'] == null ? state.followedAuthors : setOf(raw['followedAuthors']), myStarTags: mapOf(raw['myStarTags']),
      githubConnected: raw['githubConnected'] == true, onboardingSeen: raw['onboardingSeen'] == true,
      userLogin: (raw['userLogin'] as String?) ?? state.userLogin, userName: (raw['userName'] as String?) ?? state.userName,
      githubPat: (raw['githubPat'] as String?) ?? state.githubPat, );
  }

  Set<String> _toggle(Set<String> src, String id) => src.contains(id) ? ({...src}..remove(id)) : {...src, id};

  void toggleLike(String id) => _set(state.copyWith(likedIds: _toggle(state.likedIds, id)));
  void toggleSave(String id) => _set(state.copyWith(savedIds: _toggle(state.savedIds, id)));
  void toggleFollowAuthor(String login) => _set(state.copyWith(followedAuthors: _toggle(state.followedAuthors, login)));
  void markOnboardingSeen() => _set(state.copyWith(onboardingSeen: true));
  void setMyStarTag(String repoId, String tag) => _set(state.copyWith(myStarTags: {...state.myStarTags, repoId: tag}));
  void disconnectGithub() => _set(state.copyWith(githubConnected: false));

  bool toggleStar(String id) {
    final next = _toggle(state.starredIds, id);
    _set(state.copyWith(starredIds: next));
    return next.contains(id);
  }

  /// 用本机 PAT 登录：[login] 为 GitHub 用户名，[pat] 仅存本地存储，绝不打印日志。
  void loginWithPat({required String login, String? name, String? pat}) {
    final cleanLogin = login.trim();
    if (cleanLogin.isEmpty) return;
    _set(state.copyWith(
      githubConnected: true,
      onboardingSeen: true,
      userLogin: cleanLogin,
      userName: (name == null || name.trim().isEmpty) ? cleanLogin : name.trim(),
      githubPat: (pat ?? '').trim(),
    ));
  }

  /// 退出登录：清空登录名 / 昵称 / PAT，不保留连接态。
  void logoutGithub() => _set(state.copyWith(githubConnected: false, userLogin: '', userName: '', githubPat: ''));

  /// 兼容旧调用：新代码请走 [loginWithPat]。[login] 留空时不写入伪用户名。
  void connectGithub({String login = ''}) => _set(state.copyWith(
        githubConnected: true,
        onboardingSeen: true,
        userLogin: login.trim(),
      ));

  // ---- 评论 ----
  void _ensureComments(String repoId) {
    if (state.commentsInitialized && state.comments.containsKey(repoId)) return;
    state = state.copyWith(comments: {...state.comments, repoId: state.comments[repoId] ?? seedComments[repoId] ?? const []}, commentsInitialized: true);
  }

  List<Comment> commentsFor(String repoId) => state.commentsInitialized && state.comments.containsKey(repoId) ? state.comments[repoId]! : (seedComments[repoId] ?? const []);

  Author get _me => Author(login: state.userLogin, name: state.userName, avatarText: state.userName.isEmpty ? '我' : state.userName.substring(0, 1), colorIndex: 2);

  void addComment(String repoId, String content, {String? replyToId}) {
    final text = content.trim();
    if (text.isEmpty) return;
    _ensureComments(repoId);
    final c = Comment(id: 'c-${DateTime.now().microsecondsSinceEpoch}', repoId: repoId, author: _me, content: text, createdAt: DateTime.now().toIso8601String());
    final list = [...state.comments[repoId]!];
    final idx = replyToId == null ? -1 : list.indexWhere((e) => e.id == replyToId);
    if (idx >= 0) {
      list[idx] = list[idx].copyWith(replies: [...list[idx].replies, c]);
    } else {
      list.insert(0, c);
    }
    state = state.copyWith(comments: {...state.comments, repoId: list});
  }

  void toggleCommentLike(String repoId, String commentId) {
    _ensureComments(repoId);
    List<Comment> bump(List<Comment> l) => [for (final c in l) c.id == commentId ? c.copyWith(likes: c.likes + 1) : c.copyWith(replies: bump(c.replies))];
    state = state.copyWith(comments: {...state.comments, repoId: bump(state.comments[repoId]!)});
  }

  // ---- 笔记 ----
  void _ensureNotes() {
    if (!state.notesInitialized) state = state.copyWith(notes: [...seedNotes], notesInitialized: true);
  }

  PrivateNote saveNote({String? id, required String repoId, required String title, required String content, List<String> tags = const [], bool? isPinned}) {
    _ensureNotes();
    final list = [...state.notes];
    final idx = id == null ? -1 : list.indexWhere((n) => n.id == id);
    final t = title.isEmpty ? '未命名灵感' : title;
    if (idx >= 0) {
      list[idx] = list[idx].copyWith(title: t, content: content, updatedAt: DateTime.now().toIso8601String(), tags: tags, isPinned: isPinned ?? list[idx].isPinned);
      state = state.copyWith(notes: list);
      return list[idx];
    }
    final n = PrivateNote(id: 'n-${DateTime.now().microsecondsSinceEpoch}', repoId: repoId, title: t, content: content, updatedAt: DateTime.now().toIso8601String(), tags: tags, isPinned: isPinned ?? false);
    state = state.copyWith(notes: [n, ...list]);
    return n;
  }

  void deleteNote(String id) {
    _ensureNotes();
    state = state.copyWith(notes: state.notes.where((n) => n.id != id).toList());
  }

  void togglePinNote(String id) {
    _ensureNotes();
    state = state.copyWith(notes: [for (final n in state.notes) n.id == id ? n.copyWith(isPinned: !n.isPinned) : n]);
  }

  // ---- 许愿池 ----
  void _ensureWishes() {
    if (!state.wishesInitialized) state = state.copyWith(wishes: [...seedWishes], wishesInitialized: true);
  }

  void addWish(String content) {
    final text = content.trim();
    if (text.isEmpty) return;
    _ensureWishes();
    final w = WishItem(id: 'w-${DateTime.now().microsecondsSinceEpoch}', content: text, authorName: state.userName, supporters: 1, time: '刚刚', status: '求立项', category: '新愿望');
    state = state.copyWith(wishes: [w, ...state.wishes], supportedWishIds: {...state.supportedWishIds, w.id});
  }

  void supportWish(String id) {
    _ensureWishes();
    if (state.supportedWishIds.contains(id)) return;
    state = state.copyWith(
      wishes: [for (final w in state.wishes) w.id == id ? WishItem(id: w.id, content: w.content, authorName: w.authorName, supporters: w.supporters + 1, time: w.time, status: w.status, category: w.category) : w],
      supportedWishIds: {...state.supportedWishIds, id}, );
  }

  // ---- 组队求贤 ----
  void _ensureTeamUps() {
    if (!state.teamUpsInitialized) state = state.copyWith(teamUps: [...seedTeamUps], teamUpsInitialized: true);
  }

  void joinTeamUp(String id) {
    _ensureTeamUps();
    if (state.joinedTeamUpIds.contains(id)) return;
    state = state.copyWith(
      teamUps: [for (final x in state.teamUps) x.id == id ? TeamUpPost(id: x.id, project: x.project, authorName: x.authorName, role: x.role, description: x.description, tags: x.tags, time: x.time, applicants: x.applicants + 1) : x],
      joinedTeamUpIds: {...state.joinedTeamUpIds, id}, );
  }

  void markMessageRead(String id) => state = state.copyWith(readMessageIds: {...state.readMessageIds, id});
  void voteBattle(String battleId, String side) => state = state.copyWith(votedBattle: {...state.votedBattle, battleId: side});

  // ---- 发布 ----
  Repo publishRepo({required String owner, required String name, required String titleZh, required String summaryZh, required List<String> tags, String? repoId}) {
    final all = [...seedRepos, ...state.published];
    for (final r in all) {
      if (r.fullName == '$owner/$name' || r.id == repoId) return r;
    }
    const today = '2026-12-17';
    final repo = Repo( id: 'published-$owner-$name'.toLowerCase(), owner: owner, name: name, descriptionEn: '$name — 由 $owner 发布的开源项目', titleZh: titleZh.isEmpty ? name : titleZh,
      summaryZh: summaryZh.isEmpty ? '作者还没有填写简介。' : summaryZh, tags: tags.isEmpty ? const ['开源'] : tags, category: RepoCategory.recommend, language: 'TypeScript',
      license: 'MIT', stats: const RepoStats(stars: 1, forks: 0, contributors: 1), languages: const [LanguageSlice('TypeScript', 100)], coverIndex: 5,
      createdAt: today, updatedAt: today, snapshots: const [StarSnapshot(date: today, stars: 1)], deployLevel: DeployLevel.cli, health: HealthLevel.thriving,
      author: _me, likes: 0, genuine: 100, isNew: true, );
    state = state.copyWith(published: [repo, ...state.published]);
    return repo;
  }
}

final appStateProvider = NotifierProvider<AppController, AppState>(AppController.new);
