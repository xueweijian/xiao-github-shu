// 可注入的假远端数据源（测试 / 离线演示）；通过 repoRemoteSourceProvider.overrideWithValue(fake) 替换真实实现。
import '../models/models.dart';

/// 远端数据源契约（真实实现 GithubRepoRemoteSource 见 repo_repository.dart）。
abstract class RepoRemoteSource {
  Future<List<Repo>> trending({int days = 7, int limit = 20});
  Future<Repo?> repoByFullName(String fullName);
  Future<List<Repo>> searchRepos(String query, {int perPage = 20});
}

/// 可配固定列表 / 延迟 / 异常 / byFullName / bySearch 覆盖的假远端。
class FakeRepoRemoteSource implements RepoRemoteSource {
  FakeRepoRemoteSource({this.repos = const [], this.error, this.delay = Duration.zero, this.byFullName, this.bySearch});
  final List<Repo> repos;
  final Object? error;
  final Duration delay;
  final Repo? Function(String fullName)? byFullName;
  final List<Repo> Function(String query)? bySearch;

  /// 调用计数：供测试断言「重试后再次请求」「空 query 不发请求」等行为。
  int trendingCalls = 0;
  int repoCalls = 0;
  int searchCalls = 0;

  Future<T> _run<T>(T Function() body) async {
    // 零延迟走微任务，不在 widget 测试里留下待触发的假定时器。
    if (delay == Duration.zero) {
      await Future.microtask(() {});
    } else {
      await Future.delayed(delay);
    }
    if (error != null) throw error!;
    return body();
  }

  @override Future<List<Repo>> trending({int days = 7, int limit = 20}) {
    trendingCalls++;
    return _run(() => repos);
  }
  @override Future<Repo?> repoByFullName(String fullName) {
    repoCalls++;
    return _run(() => byFullName != null ? byFullName!(fullName) : repos.where((r) => r.fullName == fullName).firstOrNull);
  }
  @override Future<List<Repo>> searchRepos(String query, {int perPage = 20}) {
    searchCalls++;
    return _run(() {
      if (bySearch != null) return bySearch!(query);
      final keyword = query.trim().toLowerCase();
      final matched = repos.where((r) {
        final haystack = [r.fullName, r.titleZh, r.summaryZh, r.descriptionEn, r.language ?? '', ...r.tags].join(' ').toLowerCase();
        return keyword.isEmpty || haystack.contains(keyword);
      }).toList(growable: false);
      return matched.isEmpty ? repos : matched;
    });
  }
}
