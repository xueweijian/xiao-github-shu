import '../models/models.dart';

/// 热榜计算：GitHub 没有官方 Trending API，榜单只能来自自建的每日 Star 快照。
/// 纯函数，不碰网络，方便单测。

/// 取距今天数最近的快照（找不到就取最接近的一条）
StarSnapshot? snapshotAt(List<StarSnapshot> snapshots, int daysAgo, DateTime today) {
  if (snapshots.isEmpty) return null;
  final target = DateTime(today.year, today.month, today.day).subtract(Duration(days: daysAgo));
  StarSnapshot? best;
  var bestDiff = double.infinity;
  for (final snap in snapshots) {
    final d = DateTime.tryParse(snap.date);
    if (d == null) continue;
    final diff = d.difference(target).inHours.abs().toDouble();
    if (diff < bestDiff) {
      best = snap;
      bestDiff = diff;
    }
  }
  return best;
}

StarSnapshot? latestSnapshot(List<StarSnapshot> snapshots) {
  if (snapshots.isEmpty) return null;
  return snapshots.reduce((a, b) => a.date.compareTo(b.date) >= 0 ? a : b);
}

/// 区间涨星 = 当前 Star − N 天前快照 Star；缺快照返回 0，不猜数
int starDelta(List<StarSnapshot> snapshots, int days, {DateTime? today}) {
  if (snapshots.isEmpty || days <= 0) return 0;
  final latest = latestSnapshot(snapshots);
  final past = snapshotAt(snapshots, days, today ?? DateTime.utc(2026, 12, 17));
  if (latest == null || past == null) return 0;
  final delta = latest.stars - past.stars;
  return delta < 0 ? 0 : delta;
}

double starVelocity(List<StarSnapshot> snapshots, int days, {DateTime? today}) {
  if (days <= 0) return 0;
  return starDelta(snapshots, days, today: today) / days;
}

/// 热榜排序：
/// - total：按总 Star 降序
/// - 1/3/7 天：按区间涨星降序（相同按总 Star）
/// - darkHorse：Star < 5 万且 7 天涨星速度最高
/// - latest：最近更新优先
/// - arena：按 7 天涨星（斗兽场页单独渲染）
List<RankedRepo> buildRanking(
  List<Repo> repos,
  HotRange range, {
  DateTime? today,
  int limit = 30,
}) {
  final now = today ?? DateTime.utc(2026, 12, 17);
  final entries = repos.map((repo) {
    final int delta;
    switch (range) {
      case HotRange.total:
        delta = latestSnapshot(repo.snapshots)?.stars ?? repo.stats.stars;
      case HotRange.day1:
        delta = starDelta(repo.snapshots, 1, today: now);
      case HotRange.day3:
        delta = starDelta(repo.snapshots, 3, today: now);
      case HotRange.day7:
      case HotRange.darkHorse:
      case HotRange.arena:
        delta = starDelta(repo.snapshots, 7, today: now);
    }
    return (repo: repo, delta: delta);
  }).toList();

  var filtered = entries;
  switch (range) {
    case HotRange.darkHorse:
      filtered = entries.where((e) => e.repo.stats.stars < 50000).toList();
    default:
      break;
  }

  filtered.sort((a, b) {
    if (range == HotRange.darkHorse) {
      final va = a.delta / (a.repo.stats.stars < 1 ? 1 : a.repo.stats.stars);
      final vb = b.delta / (b.repo.stats.stars < 1 ? 1 : b.repo.stats.stars);
      return vb.compareTo(va);
    }
    final cmp = b.delta.compareTo(a.delta);
    if (cmp != 0) return cmp;
    return b.repo.stats.stars.compareTo(a.repo.stats.stars);
  });

  final ranked = <RankedRepo>[];
  for (var i = 0; i < filtered.length && i < limit; i++) {
    ranked.add(RankedRepo(repo: filtered[i].repo, rank: i + 1, delta: filtered[i].delta));
  }
  return ranked;
}

/// 发现流：按 tab / 分类过滤与排序
List<Repo> filterFeed(
  List<Repo> repos, {
  required FeedTab tab,
  required RepoCategory? category,
  Set<String> following = const {},
}) {
  var list = repos.where((r) => true).toList();
  if (tab == FeedTab.follow) {
    list = list.where((r) => following.contains(r.owner)).toList();
  }
  if (category != null && category != RepoCategory.recommend) {
    list = list.where((r) => r.category == category).toList();
  }
  if (tab == FeedTab.latest) {
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }
  return list;
}

/// 搜索：匹配仓库名 / 中文标题 / 简介 / 标签 / 语言
List<Repo> searchRepos(List<Repo> repos, String query) {
  final keyword = query.trim().toLowerCase();
  if (keyword.isEmpty) return [];
  return repos.where((r) {
    final haystack = [
      r.fullName,
      r.titleZh,
      r.summaryZh,
      r.descriptionEn,
      r.language ?? '',
      ...r.tags,
      r.category.label,
    ].join(' ').toLowerCase();
    return haystack.contains(keyword);
  }).toList();
}

/// 开源平替：输入收费软件名或关键词
List<Repo> alternativesFor(List<AlternativeMapping> mappings, String query) {
  final keyword = query.trim().toLowerCase();
  if (keyword.isEmpty) return [];
  final matched = mappings.where((m) => m.paidName.toLowerCase().contains(keyword) || keyword.contains(m.paidName.toLowerCase()));
  final repos = <String, Repo>{};
  for (final m in matched) {
    for (final r in m.repos) {
      repos[r.id] = r;
    }
  }
  return repos.values.toList();
}
