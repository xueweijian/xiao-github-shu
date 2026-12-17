import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/seed_data.dart';
import '../models/models.dart';
import '../utils/ranking.dart';
import 'app_state.dart';

/// 派生数据 providers：页面只读这里，不直接 import seed_data。

final allReposProvider = Provider<List<Repo>>((ref) {
  final published = ref.watch(appStateProvider.select((s) => s.published));
  return [...published, ...seedRepos];
});

final feedProvider = Provider.family<List<Repo>, ({FeedTab tab, RepoCategory? category})>((ref, args) {
  final repos = ref.watch(allReposProvider);
  final following = ref.watch(appStateProvider.select((s) => s.followedAuthors));
  return filterFeed(repos, tab: args.tab, category: args.category, following: following);
});

final hotProvider = Provider.family<List<RankedRepo>, HotRange>((ref, range) {
  return buildRanking(ref.watch(allReposProvider), range);
});

final repoProvider = Provider.family<Repo?, String>((ref, id) {
  final repos = ref.watch(allReposProvider);
  for (final r in repos) {
    if (r.id == id) return r;
  }
  return null;
});

final repoCommentsProvider = Provider.family<List<Comment>, String>((ref, repoId) {
  final state = ref.watch(appStateProvider);
  if (state.commentsInitialized && state.comments.containsKey(repoId)) {
    return state.comments[repoId]!;
  }
  return seedComments[repoId] ?? const [];
});

final notesProvider = Provider<List<PrivateNote>>((ref) {
  final state = ref.watch(appStateProvider);
  return state.notesInitialized ? state.notes : seedNotes;
});

final noteForRepoProvider = Provider.family<PrivateNote?, String>((ref, repoId) {
  final notes = ref.watch(notesProvider);
  for (final n in notes) {
    if (n.repoId == repoId) return n;
  }
  return null;
});

final bloggersProvider = Provider<List<FollowedBlogger>>((ref) {
  final following = ref.watch(appStateProvider.select((s) => s.followedAuthors));
  return [
    for (final b in seedBloggers)
      FollowedBlogger(
        author: b.author,
        tagline: b.tagline,
        bigNews: b.bigNews,
        repoCount: b.repoCount,
        starTotal: b.starTotal,
        isFollowing: following.contains(b.author.login) || b.isFollowing && !following.contains('!${b.author.login}'),
      ),
  ];
});

final messagesProvider = Provider<List<ActivityMessage>>((ref) {
  final read = ref.watch(appStateProvider.select((s) => s.readMessageIds));
  return [
    for (final m in seedMessages)
      ActivityMessage(
        id: m.id,
        kind: m.kind,
        title: m.title,
        body: m.body,
        time: m.time,
        unread: m.unread && !read.contains(m.id),
        repoFullName: m.repoFullName,
      ),
  ];
});

final unreadMessageCountProvider = Provider<int>((ref) {
  return ref.watch(messagesProvider).where((m) => m.unread).length;
});

final wishesProvider = Provider<List<WishItem>>((ref) {
  final state = ref.watch(appStateProvider);
  return state.wishesInitialized ? state.wishes : seedWishes;
});

final teamUpsProvider = Provider<List<TeamUpPost>>((ref) {
  final state = ref.watch(appStateProvider);
  return state.teamUpsInitialized ? state.teamUps : seedTeamUps;
});

final battlesProvider = Provider<List<ArenaBattle>>((ref) {
  final votes = ref.watch(appStateProvider.select((s) => s.votedBattle));
  return [
    for (final b in seedBattles)
      ArenaBattle(
        id: b.id,
        title: b.title,
        subtitle: b.subtitle,
        left: b.left,
        right: b.right,
        leftVotes: b.leftVotes + (votes[b.id] == 'left' ? 1 : 0),
        rightVotes: b.rightVotes + (votes[b.id] == 'right' ? 1 : 0),
        dimensions: b.dimensions,
        leftScores: b.leftScores,
        rightScores: b.rightScores,
        tags: b.tags,
      ),
  ];
});

final searchProvider = Provider.family<List<Repo>, String>((ref, query) {
  return searchRepos(ref.watch(allReposProvider), query);
});

final alternativesProvider = Provider.family<List<Repo>, String>((ref, query) {
  return alternativesFor(seedAlternatives, query);
});

final starredReposProvider = Provider<List<Repo>>((ref) {
  final ids = ref.watch(appStateProvider.select((s) => s.starredIds));
  return ref.watch(allReposProvider).where((r) => ids.contains(r.id)).toList();
});

final savedReposProvider = Provider<List<Repo>>((ref) {
  final ids = ref.watch(appStateProvider.select((s) => s.savedIds));
  return ref.watch(allReposProvider).where((r) => ids.contains(r.id)).toList();
});

final likedReposProvider = Provider<List<Repo>>((ref) {
  final ids = ref.watch(appStateProvider.select((s) => s.likedIds));
  return ref.watch(allReposProvider).where((r) => ids.contains(r.id)).toList();
});

final healthReportProvider = Provider.family<HealthReport?, String>((ref, repoId) {
  final repo = ref.watch(repoProvider(repoId));
  if (repo == null) return null;
  return healthReportFor(repo);
});

final collectionsProvider = Provider<List<AwesomeCollection>>((ref) => seedCollections);

final collectionProvider = Provider.family<AwesomeCollection?, String>((ref, id) {
  for (final c in seedCollections) {
    if (c.id == id) return c;
  }
  return null;
});

final hardwareScenesProvider = Provider<List<HardwareScene>>((ref) => seedHardwareScenes);

final downloadsProvider = Provider.family<List<DownloadAsset>, String>((ref, repoId) => seedDownloads);

final codeFilesProvider = Provider.family<List<CodeFile>, String>((ref, repoId) => seedCodeFiles);

final visualizationsProvider = Provider<List<VisualizationShowcase>>((ref) => seedVisualizations);

final archetypeProvider = Provider<ArchetypeCard>((ref) => seedArchetype);

final deviceProfileProvider = Provider<DeviceProfile>((ref) => seedDevice);

/// 每日盲盒：按日期种子的确定性伪随机（同一天同一结果，可复现）
final blindboxProvider = Provider<Repo>((ref) {
  final repos = ref.watch(allReposProvider);
  final day = DateTime.utc(2026, 12, 17).day + DateTime.utc(2026, 12, 17).month * 31;
  return repos[day % repos.length];
});

final alternativesCatalogProvider = Provider<List<AlternativeMapping>>((ref) => seedAlternatives);
