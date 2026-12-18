// 派生数据 providers：页面只读这里，不直接读 seed_data。尾部是远端数据层（dio + retrofit，种子兜底）。
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/fake_remote.dart';
import '../api/github_api.dart';
import '../api/repo_repository.dart';
import '../data/seed_data.dart';
import '../models/models.dart';
import '../utils/ranking.dart';
import 'app_state.dart';

final allReposProvider = Provider<List<Repo>>((ref) => [...ref.watch(appStateProvider.select((s) => s.published)), ...seedRepos]);
final feedProvider = Provider.family<List<Repo>, ({FeedTab tab, RepoCategory? category})>((ref, a) => filterFeed(ref.watch(allReposProvider), tab: a.tab, category: a.category, following: ref.watch(appStateProvider.select((s) => s.followedAuthors))));
final hotProvider = Provider.family<List<RankedRepo>, HotRange>((ref, range) => buildRanking(ref.watch(allReposProvider), range));
final repoProvider = Provider.family<Repo?, String>((ref, id) => ref.watch(allReposProvider).where((r) => r.id == id).firstOrNull);
final repoCommentsProvider = Provider.family<List<Comment>, String>((ref, repoId) {
  final s = ref.watch(appStateProvider);
  return s.commentsInitialized && s.comments.containsKey(repoId) ? s.comments[repoId]! : (seedComments[repoId] ?? const []);
});
final notesProvider = Provider<List<PrivateNote>>((ref) => ref.watch(appStateProvider.select((s) => (s.notesInitialized ? s.notes : seedNotes))));
final noteForRepoProvider = Provider.family<PrivateNote?, String>((ref, repoId) => ref.watch(notesProvider).where((n) => n.repoId == repoId).firstOrNull);
final bloggersProvider = Provider<List<FollowedBlogger>>((ref) {
  final following = ref.watch(appStateProvider.select((s) => s.followedAuthors));
  return [for (final b in seedBloggers) FollowedBlogger(author: b.author, tagline: b.tagline, bigNews: b.bigNews, repoCount: b.repoCount, starTotal: b.starTotal, isFollowing: following.contains(b.author.login) || b.isFollowing && !following.contains('!${b.author.login}'))];
});
final messagesProvider = Provider<List<ActivityMessage>>((ref) {
  final read = ref.watch(appStateProvider.select((s) => s.readMessageIds));
  return [for (final m in seedMessages) ActivityMessage(id: m.id, kind: m.kind, title: m.title, body: m.body, time: m.time, unread: m.unread && !read.contains(m.id), repoFullName: m.repoFullName)];
});
final unreadMessageCountProvider = Provider<int>((ref) => ref.watch(messagesProvider).where((m) => m.unread).length);
final wishesProvider = Provider<List<WishItem>>((ref) => ref.watch(appStateProvider.select((s) => (s.wishesInitialized ? s.wishes : seedWishes))));
final teamUpsProvider = Provider<List<TeamUpPost>>((ref) => ref.watch(appStateProvider.select((s) => (s.teamUpsInitialized ? s.teamUps : seedTeamUps))));
final battlesProvider = Provider<List<ArenaBattle>>((ref) {
  final v = ref.watch(appStateProvider.select((s) => s.votedBattle));
  return [for (final b in seedBattles) ArenaBattle(id: b.id, title: b.title, subtitle: b.subtitle, left: b.left, right: b.right, leftVotes: b.leftVotes + (v[b.id] == 'left' ? 1 : 0), rightVotes: b.rightVotes + (v[b.id] == 'right' ? 1 : 0), dimensions: b.dimensions, leftScores: b.leftScores, rightScores: b.rightScores, tags: b.tags)];
});
final searchProvider = Provider.family<List<Repo>, String>((ref, q) => searchRepos(ref.watch(allReposProvider), q));
final alternativesProvider = Provider.family<List<Repo>, String>((ref, q) => alternativesFor(seedAlternatives, q));
List<Repo> _pick(Ref ref, Set<String> ids) => ref.watch(allReposProvider).where((r) => ids.contains(r.id)).toList();
final starredReposProvider = Provider<List<Repo>>((ref) => _pick(ref, ref.watch(appStateProvider.select((s) => s.starredIds))));
final savedReposProvider = Provider<List<Repo>>((ref) => _pick(ref, ref.watch(appStateProvider.select((s) => s.savedIds))));
final likedReposProvider = Provider<List<Repo>>((ref) => _pick(ref, ref.watch(appStateProvider.select((s) => s.likedIds))));
final healthReportProvider = Provider.family<HealthReport?, String>((ref, id) { final r = ref.watch(repoProvider(id)); return r == null ? null : healthReportFor(r); });
final collectionsProvider = Provider<List<AwesomeCollection>>((ref) => seedCollections);
final collectionProvider = Provider.family<AwesomeCollection?, String>((ref, id) => seedCollections.where((c) => c.id == id).firstOrNull);
final hardwareScenesProvider = Provider<List<HardwareScene>>((ref) => seedHardwareScenes);
final downloadsProvider = Provider.family<List<DownloadAsset>, String>((ref, repoId) => seedDownloads);
final codeFilesProvider = Provider.family<List<CodeFile>, String>((ref, repoId) => seedCodeFiles);
final visualizationsProvider = Provider<List<VisualizationShowcase>>((ref) => seedVisualizations);
final archetypeProvider = Provider<ArchetypeCard>((ref) => seedArchetype);
final deviceProfileProvider = Provider<DeviceProfile>((ref) => seedDevice);
/// 每日盲盒：按日期种子确定性选取（同一天同一结果）
final blindboxProvider = Provider<Repo>((ref) { final repos = ref.watch(allReposProvider); return repos[(17 + 12 * 31) % repos.length]; });
final alternativesCatalogProvider = Provider<List<AlternativeMapping>>((ref) => seedAlternatives);

// ---- 远端数据层（GitHub API 客户端 + BFF 适配 + 种子兜底；迁移路线见 docs/05-data-layer.md）----
/// Dio 实例：4s 短超时（测试 / 弱网下快速兜底种子，不挂起页面）；统一注入 Accept / User-Agent；`--dart-define=GITUNCLE_GITHUB_TOKEN=xxx` 可携带 Bearer Token。
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 4), receiveTimeout: const Duration(seconds: 4), headers: const {'Accept': 'application/vnd.github+json', 'User-Agent': 'gituncle'}));
  const token = String.fromEnvironment('GITUNCLE_GITHUB_TOKEN');
  if (token.isNotEmpty) dio.options.headers['Authorization'] = 'Bearer $token';
  dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) { o.headers['Accept'] = 'application/vnd.github+json'; o.headers['User-Agent'] = 'gituncle'; h.next(o); }));
  return dio;
});
final githubApiProvider = Provider<GithubApi>((ref) => GithubApi(ref.watch(dioProvider)));
/// 远端数据源：默认真实 GitHub 实现；测试可 override 为 [FakeRepoRemoteSource]。
final repoRemoteSourceProvider = Provider<RepoRemoteSource>((ref) => GithubRepoRemoteSource(ref.watch(githubApiProvider)));
/// 仓储：远端优先 + 种子兜底，永不抛异常。
final repoRepositoryProvider = Provider<RepoRepository>((ref) => RepoRepository(ref.watch(repoRemoteSourceProvider)));
/// 趋势信息流接入点：页面可选 watch。
final trendingFeedProvider = FutureProvider<RepoFeedResult>((ref) => ref.watch(repoRepositoryProvider).trending());
/// 热榜数据源：远端成功采用远端 repos；加载中 / 兜底 / 失败回退本地 allRepos（种子，行为与既有 hotProvider 一致）。
final hotReposProvider = Provider<List<Repo>>((ref) {
  final feed = ref.watch(trendingFeedProvider).value;
  if (feed != null && feed.isRemote) return feed.repos;
  return ref.watch(allReposProvider);
});

/// 详情页展示态：[repo] 为当前渲染仓库（种子先行，远端成功后升级）；[source]='remote'|'seed'；
/// [error] 记录兜底原因；[remoteLoading] 表示远端详情尚未返回。
class RepoDetailState {
  const RepoDetailState({required this.repo, required this.source, this.error, this.remoteLoading = false});
  final Repo? repo;
  final String source;
  final String? error;
  final bool remoteLoading;
  bool get isRemote => source == 'remote';
}

/// 详情远端通路：按 repoId 先在 allRepos 里定位种子 / 已发布仓库的 fullName，再 `fetch` 远端详情。
final repoDetailRemoteProvider = FutureProvider.family<RepoFeedResult, String>((ref, repoId) async {
  final seed = ref.watch(allReposProvider).where((r) => r.id == repoId).firstOrNull;
  final fullName = seed?.fullName ?? repoId;
  return ref.watch(repoRepositoryProvider).fetch(fullName);
});

/// 详情页聚合态：远端成功且非空 → 升级为远端仓库；远端未返回 / 失败 / 超时 / 未找到 → 保持本地种子。
final repoDetailProvider = Provider.family<RepoDetailState, String>((ref, repoId) {
  final seed = ref.watch(allReposProvider).where((r) => r.id == repoId).firstOrNull;
  final feed = ref.watch(repoDetailRemoteProvider(repoId)).value;
  if (feed != null && feed.isRemote && feed.repos.isNotEmpty) {
    return RepoDetailState(repo: feed.repos.first, source: 'remote');
  }
  return RepoDetailState(repo: seed, source: 'seed', error: feed?.error, remoteLoading: feed == null);
});

/// 搜索远端通路：空 query 直接返回本地结果且不发请求；远端成功升级，失败 / 空回退本地种子匹配。
final searchRemoteProvider = FutureProvider.family<RepoFeedResult, String>((ref, query) async {
  final keyword = query.trim();
  final local = searchRepos(ref.watch(allReposProvider), keyword);
  if (keyword.isEmpty) return RepoFeedResult.seed(local);
  return ref.watch(repoRepositoryProvider).search(keyword);
});
