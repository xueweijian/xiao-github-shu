// 仓库仓储：远端优先，失败 / 超时 / 空结果 / 未找到 → 本地种子兜底；永不向调用方抛异常。
import '../data/seed_data.dart';
import '../models/models.dart';
import '../utils/ranking.dart';
import 'bff_mapper.dart';
import 'fake_remote.dart';
import 'github_api.dart';

/// 远端结果包装：source 为 'remote'（GitHub API）或 'seed'（本地种子兜底），error 记录兜底原因。
class RepoFeedResult {
  const RepoFeedResult({required this.repos, required this.source, this.error});
  final List<Repo> repos;
  final String source;
  final String? error;
  bool get isRemote => source == 'remote';
  factory RepoFeedResult.remote(List<Repo> repos) => RepoFeedResult(repos: repos, source: 'remote');
  factory RepoFeedResult.seed(List<Repo> fallback, [String? error]) => RepoFeedResult(repos: fallback, source: 'seed', error: error);
}

/// GitHub API 实现的远端数据源。
class GithubRepoRemoteSource implements RepoRemoteSource {
  GithubRepoRemoteSource(this._api);
  final GithubApi _api;

  String _dateWindow(int days) {
    final s = DateTime.now().subtract(Duration(days: days));
    return '${s.year.toString().padLeft(4, '0')}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}';
  }

  @override Future<List<Repo>> trending({int days = 7, int limit = 20}) async {
    final res = await _api.searchRepos(q: 'created:>${_dateWindow(days)} stars:>50', sort: 'stars', order: 'desc', perPage: limit, page: 1);
    return res.items.map(repoFromDto).toList(growable: false);
  }

  @override Future<Repo?> repoByFullName(String fullName) async {
    final p = fullName.split('/');
    if (p.length != 2 || p[0].isEmpty || p[1].isEmpty) return null;
    return repoFromDto(await _api.getRepo(p[0], p[1]));
  }

  @override Future<List<Repo>> searchRepos(String query, {int perPage = 20}) async {
    final res = await _api.searchRepos(q: query, sort: 'stars', order: 'desc', perPage: perPage, page: 1);
    return res.items.map(repoFromDto).toList(growable: false);
  }
}

/// 组合远端数据源与本地种子兜底，对页面暴露稳定的 [RepoFeedResult]。
class RepoRepository {
  RepoRepository(this._remote, {List<Repo>? fallback}) : _fallback = fallback ?? seedRepos;
  final RepoRemoteSource _remote;
  final List<Repo> _fallback;

  Future<RepoFeedResult> trending() async {
    try {
      final repos = await _remote.trending();
      return repos.isEmpty ? RepoFeedResult.seed(_fallback, '远端返回空列表，已使用本地种子兜底') : RepoFeedResult.remote(repos);
    } catch (e) {
      return RepoFeedResult.seed(_fallback, '远端不可用：$e，已使用本地种子兜底');
    }
  }

  Future<RepoFeedResult> fetch(String fullName) async {
    try {
      final repo = await _remote.repoByFullName(fullName);
      return repo != null ? RepoFeedResult.remote([repo]) : RepoFeedResult.seed(_seedMatch(fullName), '远端未找到 $fullName，已使用本地种子兜底');
    } catch (e) {
      return RepoFeedResult.seed(_seedMatch(fullName), '远端不可用：$e，已使用本地种子兜底');
    }
  }

  Future<RepoFeedResult> search(String query) async {
    try {
      final repos = await _remote.searchRepos(query);
      return repos.isEmpty ? RepoFeedResult.seed(_localSearch(query), '远端返回空列表，已使用本地种子兜底') : RepoFeedResult.remote(repos);
    } catch (e) {
      return RepoFeedResult.seed(_localSearch(query), '远端不可用：$e，已使用本地种子兜底');
    }
  }

  List<Repo> _seedMatch(String fullName) {
    final m = _fallback.where((r) => r.fullName == fullName).toList();
    return m.isEmpty ? _fallback : m;
  }

  List<Repo> _localSearch(String query) => searchRepos(_fallback, query);
}
