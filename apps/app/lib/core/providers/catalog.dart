// 派生数据 providers：页面只读这里，不直接读 seed_data。尾部是远端数据层（dio + retrofit，种子兜底）。
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/fake_remote.dart';
import '../api/github_api.dart';
import '../api/github_network_config.dart';
import '../api/repo_repository.dart';
import '../data/local_store.dart';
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
const String _networkStoreKey = 'github_network';

/// GitHub 网络配置控制器：运行时设置（LocalStore）> dart-define > 官方默认。
class GithubNetworkConfigController extends Notifier<GithubNetworkConfig> {
  @override
  GithubNetworkConfig build() {
    final raw = LocalStore.readJson(_networkStoreKey);
    var runtimeBase = '';
    var runtimeProxy = '';
    if (raw is Map) {
      runtimeBase = '${raw['baseUrl'] ?? ''}';
      runtimeProxy = '${raw['proxy'] ?? ''}';
    }
    return GithubNetworkConfig.resolve(
      runtimeBaseUrl: runtimeBase,
      runtimeProxy: runtimeProxy,
      dartDefineBaseUrl: const String.fromEnvironment('GITHUB_API_BASE_URL'),
    );
  }

  void save({required String baseUrl, required String proxy}) {
    LocalStore.writeJson(_networkStoreKey, {'baseUrl': baseUrl.trim(), 'proxy': proxy.trim()});
    state = GithubNetworkConfig.resolve(
      runtimeBaseUrl: baseUrl,
      runtimeProxy: proxy,
      dartDefineBaseUrl: const String.fromEnvironment('GITHUB_API_BASE_URL'),
    );
  }

  void clear() {
    LocalStore.writeJson(_networkStoreKey, {'baseUrl': '', 'proxy': ''});
    state = GithubNetworkConfig.resolve(
      dartDefineBaseUrl: const String.fromEnvironment('GITHUB_API_BASE_URL'),
    );
  }
}

final githubNetworkConfigProvider =
    NotifierProvider<GithubNetworkConfigController, GithubNetworkConfig>(GithubNetworkConfigController.new);

/// Dio 实例：4s 短超时（测试 / 弱网下快速兜底种子，不挂起页面）；统一注入 Accept / User-Agent；
/// `--dart-define=GITUNCLE_GITHUB_TOKEN=xxx` 可携带 Bearer Token。
///
/// 代理说明：
/// - 适配器走 `HttpClient.findProxyFromEnvironment`，读取 `http_proxy` / `https_proxy` / `no_proxy`
///   环境变量；设置页手填的 `host:port` 优先于环境变量。
/// - **Android 限制**：Android 系统 WiFi 代理（Settings → Proxy）不会写入 Dart 进程的环境变量，
///   `Platform.environment` 拿不到；需要经 Platform Channel 读 `Settings.Global.HTTP_PROXY` 后注入，
///   本版本暂未接入平台通道，Android 上请使用手填代理或环境变量。iOS / 桌面环境变量代理可直接生效。
final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(githubNetworkConfigProvider);
  final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 4), receiveTimeout: const Duration(seconds: 4), headers: const {'Accept': 'application/vnd.github+json', 'User-Agent': 'gituncle'}));
  dio.httpClientAdapter = IOHttpClientAdapter(createHttpClient: () {
    final client = HttpClient();
    client.findProxy = (uri) {
      final manual = config.proxy;
      if (manual != null && manual.isNotEmpty) return 'PROXY $manual';
      return HttpClient.findProxyFromEnvironment(uri, environment: Platform.environment);
    };
    return client;
  });
  const token = String.fromEnvironment('GITUNCLE_GITHUB_TOKEN');
  if (token.isNotEmpty) dio.options.headers['Authorization'] = 'Bearer $token';
  dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) { o.headers['Accept'] = 'application/vnd.github+json'; o.headers['User-Agent'] = 'gituncle'; h.next(o); }));
  return dio;
});
final githubApiProvider = Provider<GithubApi>((ref) {
  final baseUrl = ref.watch(githubNetworkConfigProvider).apiBaseUrl;
  return GithubApi(ref.watch(dioProvider), baseUrl: baseUrl);
});
/// 远端数据源：默认真实 GitHub 实现；测试可 override 为 [FakeRepoRemoteSource]。
final repoRemoteSourceProvider = Provider<RepoRemoteSource>((ref) => GithubRepoRemoteSource(ref.watch(githubApiProvider)));

/// 限流快照持有器：仓储层解析响应头写入，[rateLimitProvider] 对外暴露。
final rateLimitTrackerProvider = Provider<RateLimitTracker>((ref) => RateLimitTracker());

/// 限流快照控制器：state 为 null 表示尚未读到限流头；仓储回调写入。
class RateLimitController extends Notifier<RateLimitInfo?> {
  @override
  RateLimitInfo? build() => null;

  void update(RateLimitInfo info) => state = info;

  void clear() => state = null;
}

/// 限流快照对外暴露（剩余请求数 + 窗口复位时间）。
final rateLimitProvider = NotifierProvider<RateLimitController, RateLimitInfo?>(RateLimitController.new);

/// 仓储：远端优先 + 种子兜底，永不抛异常；接入限流 tracker 与缓存 / 退避 / 去重。
final repoRepositoryProvider = Provider<RepoRepository>((ref) {
  final tracker = ref.watch(rateLimitTrackerProvider);
  return RepoRepository(
    ref.watch(repoRemoteSourceProvider),
    rateLimitTracker: tracker,
    onRateLimitUpdate: (info) => ref.read(rateLimitProvider.notifier).update(info),
  );
});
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

/// 归一化 fullName：小写 + 去空白，用于远端 / 本地同名仓库比对。
String _normalizeFullName(String s) => s.trim().toLowerCase();

/// 从远端仓库 id（`gh:owner/name`）解析 fullName；解析失败返回 null。
String? _fullNameFromRepoId(String id) {
  var candidate = id.startsWith('gh:') ? id.substring(3) : id;
  final p = candidate.split('/');
  return p.length == 2 && p[0].isNotEmpty && p[1].isNotEmpty ? candidate : null;
}

/// 详情远端通路：按 repoId 先在 allRepos 里定位种子 / 已发布仓库的 fullName，再 `fetch` 远端详情。
/// 远端仓库必须与本地条目归一化 fullName 一致才允许升级，避免同名异仓导致 Star / 简介串台。
final repoDetailRemoteProvider = FutureProvider.family<RepoFeedResult, String>((ref, repoId) async {
  final seed = ref.watch(allReposProvider).where((r) => r.id == repoId).firstOrNull;
  final fullName = seed?.fullName ?? _fullNameFromRepoId(repoId) ?? repoId;
  final feed = await ref.watch(repoRepositoryProvider).fetch(fullName);
  if (feed.isRemote && seed != null) {
    final matchesSeed = feed.repos.any((r) => _normalizeFullName(r.fullName) == _normalizeFullName(seed.fullName));
    if (!matchesSeed) {
      return RepoFeedResult.seed([seed], reason: '远端仓库与本地条目不一致，保持本地数据');
    }
  }
  return feed;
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
