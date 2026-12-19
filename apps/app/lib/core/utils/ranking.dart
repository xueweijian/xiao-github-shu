import '../models/models.dart';

/// 热榜计算：纯函数，不碰网络，方便单测。榜单来自自建的每日 Star 快照。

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

List<RankedRepo> buildRanking(List<Repo> repos, HotRange range, {DateTime? today, int limit = 30}) {
  final now = today ?? DateTime.utc(2026, 12, 17);
  final entries = repos.map((repo) {
    // 区间涨星 delta 一律取快照真实差分；总榜的总星在 Star 字段单独展示，不再把总星当成涨星。
    final int delta;
    switch (range) {
      case HotRange.total: delta = starDelta(repo.snapshots, 1, today: now);
      case HotRange.day1: delta = starDelta(repo.snapshots, 1, today: now);
      case HotRange.day3: delta = starDelta(repo.snapshots, 3, today: now);
      case HotRange.day7: case HotRange.darkHorse: case HotRange.arena: delta = starDelta(repo.snapshots, 7, today: now);
    }
    return (repo: repo, delta: delta);
  }).toList();
  var filtered = entries;
  if (range == HotRange.darkHorse) filtered = entries.where((e) => e.repo.stats.stars < 50000).toList();
  filtered.sort((a, b) {
    if (range == HotRange.darkHorse) {
      final va = a.delta / (a.repo.stats.stars < 1 ? 1 : a.repo.stats.stars);
      final vb = b.delta / (b.repo.stats.stars < 1 ? 1 : b.repo.stats.stars);
      return vb.compareTo(va);
    }
    // 总榜按总星降序；其余区间按 delta 降序，同 delta 再按总星降序。
    if (range == HotRange.total) {
      final cmp = b.repo.stats.stars.compareTo(a.repo.stats.stars);
      return cmp != 0 ? cmp : b.delta.compareTo(a.delta);
    }
    final cmp = b.delta.compareTo(a.delta);
    return cmp != 0 ? cmp : b.repo.stats.stars.compareTo(a.repo.stats.stars);
  });
  final ranked = <RankedRepo>[];
  for (var i = 0; i < filtered.length && i < limit; i++) {
    ranked.add(RankedRepo(repo: filtered[i].repo, rank: i + 1, delta: filtered[i].delta));
  }
  return ranked;
}

/// 发现流：按 tab / 分类过滤与排序
List<Repo> filterFeed(List<Repo> repos, {required FeedTab tab, required RepoCategory? category, Set<String> following = const {}}) {
  var list = repos.where((r) => true).toList();
  if (tab == FeedTab.follow) list = list.where((r) => following.contains(r.owner)).toList();
  if (category != null && category != RepoCategory.recommend) list = list.where((r) => r.category == category).toList();
  if (tab == FeedTab.latest) list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return list;
}

/// 搜索：匹配仓库名 / 中文标题 / 简介 / 标签 / 语言
List<Repo> searchRepos(List<Repo> repos, String query) {
  final keyword = query.trim().toLowerCase();
  if (keyword.isEmpty) return [];
  return repos.where((r) {
    final haystack = [r.fullName, r.titleZh, r.summaryZh, r.descriptionEn, r.language ?? '', ...r.tags, r.category.label].join(' ').toLowerCase();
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
