// 仓库仓储：远端优先，失败 / 超时 / 空结果 / 未找到 → 本地种子兜底；永不向调用方抛异常。
// 能力：TTL 缓存 + SWR（陈旧先返回、后台刷新）、同 key 并发去重、指数退避重试、限流快照跟踪。
// 失败原因枚举化为 [RepoFeedError]，对外只给短中文文案，原始异常不上屏。
import 'dart:async';

import 'package:dio/dio.dart';

import '../data/seed_data.dart';
import '../models/models.dart';
import '../utils/ranking.dart';
import 'bff_mapper.dart';
import 'errors.dart';
import 'fake_remote.dart';
import 'github_api.dart';
import 'remote_cache.dart';
import 'retry.dart';

/// 远端限流快照（解析自响应头 `x-ratelimit-remaining` / `x-ratelimit-reset`）。
class RateLimitInfo {
  const RateLimitInfo({this.remaining, this.resetAt});

  /// 剩余可用请求数；null 表示未读到该头。
  final int? remaining;

  /// 限流窗口复位时间（UTC，epoch 秒换算）；null 表示未读到该头。
  final DateTime? resetAt;

  bool get exhausted => remaining == 0;

  RateLimitInfo copyWith({int? remaining, DateTime? resetAt}) => RateLimitInfo(
        remaining: remaining ?? this.remaining,
        resetAt: resetAt ?? this.resetAt,
      );
}

/// 限流快照持有器：Repository 写入；catalog 侧 Notifier 读取并对外暴露。
class RateLimitTracker {
  RateLimitInfo _info = const RateLimitInfo();

  RateLimitInfo get info => _info;

  void update(RateLimitInfo info) => _info = info;

  void clear() => _info = const RateLimitInfo();
}

/// 远端结果包装：source 为 'remote'（GitHub API）或 'seed'（本地种子兜底），error 记录兜底原因。
class RepoFeedResult {
  const RepoFeedResult({
    required this.repos,
    required this.source,
    this.error,
    this.errorKind,
    this.fromCache = false,
    this.isStale = false,
  });

  final List<Repo> repos;
  final String source;

  /// 短中文兜底原因（不含原始异常 / 堆栈 / 主机名）。
  final String? error;

  /// 结构化失败类别；远端成功 / 空列表 / 未找到等非异常兜底为 null。
  final RepoFeedError? errorKind;

  /// 命中 TTL 内缓存（未发远端请求）。
  final bool fromCache;

  /// 命中陈旧缓存，已在后台静默刷新（SWR）。
  final bool isStale;

  bool get isRemote => source == 'remote';

  factory RepoFeedResult.remote(List<Repo> repos, {bool fromCache = false, bool isStale = false}) =>
      RepoFeedResult(repos: repos, source: 'remote', fromCache: fromCache, isStale: isStale);

  /// 种子兜底：[errorKind] 为远端异常分类；[reason] 为空列表 / 未找到等业务性原因。
  factory RepoFeedResult.seed(List<Repo> fallback, {RepoFeedError? errorKind, String? reason}) => RepoFeedResult(
        repos: fallback,
        source: 'seed',
        errorKind: errorKind,
        error: errorKind?.label ?? reason,
      );

  RepoFeedResult copyWith({bool? fromCache, bool? isStale}) => RepoFeedResult(
        repos: repos,
        source: source,
        error: error,
        errorKind: errorKind,
        fromCache: fromCache ?? this.fromCache,
        isStale: isStale ?? this.isStale,
      );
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
///
/// 新参数一律可选、默认值保持既有行为兼容；既有 `RepoRepository(remote, fallback: ...)` 构造方式不变。
class RepoRepository {
  // 私有字段需保留命名参数对外兼容（既有调用方按位置 / 旧命名参数构造），故不使用初始化形参。
  // ignore: prefer_initializing_formals
  RepoRepository(
    this._remote, {
    List<Repo>? fallback,
    RemoteCache? cache,
    DateTime Function()? clock,
    RetrySleep? sleep,
    this.maxAttempts = 3,
    this.backoffBase = const Duration(milliseconds: 200),
    bool Function(Object error)? retryIf,
    RateLimitTracker? rateLimitTracker,
    void Function(RateLimitInfo info)? onRateLimitUpdate,
    this.feedTtl = const Duration(minutes: 5),
    this.detailTtl = const Duration(minutes: 10),
    this.searchTtl = const Duration(minutes: 2),
  })  : _fallback = fallback ?? seedRepos,
        _cache = cache ?? RemoteCache(now: clock),
        // ignore: prefer_initializing_formals
        _sleep = sleep,
        // ignore: prefer_initializing_formals
        _retryIf = retryIf,
        _tracker = rateLimitTracker,
        // ignore: prefer_initializing_formals
        _onRateLimitUpdate = onRateLimitUpdate;

  final RepoRemoteSource _remote;
  final List<Repo> _fallback;
  final RemoteCache _cache;
  final RetrySleep? _sleep;
  final int maxAttempts;
  final Duration backoffBase;
  final bool Function(Object error)? _retryIf;
  final RateLimitTracker? _tracker;
  final void Function(RateLimitInfo info)? _onRateLimitUpdate;
  final Duration feedTtl;
  final Duration detailTtl;
  final Duration searchTtl;

  /// 进行中请求去重：同 key 并发只发 1 次远端请求，共享同一个 Future。
  final Map<String, Future<RepoFeedResult>> _inflight = {};

  Future<RepoFeedResult> trending() =>
      _feed('trending', feedTtl, () => _remote.trending(), () => _fallback, useCache: true);

  // 详情 / 搜索是按次查询：provider invalidate（手动重试 / 刷新）必须重新走远端，
  // 不做新鲜缓存命中；TTL 常量保留以备后续接入。仍享受并发去重与退避重试。
  Future<RepoFeedResult> fetch(String fullName) => _feed(
        'detail:$fullName',
        detailTtl,
        () => _remote.repoByFullName(fullName).then((r) => r == null ? <Repo>[] : [r]),
        () => _seedMatch(fullName),
        useCache: false,
      );

  Future<RepoFeedResult> search(String query) => _feed(
        'search:$query',
        searchTtl,
        () => _remote.searchRepos(query),
        () => _localSearch(query),
        useCache: false,
      );

  /// 缓存优先（仅信息流）：新鲜命中直接返回；陈旧先返回并后台刷新；无缓存才走网络。
  Future<RepoFeedResult> _feed(
    String key,
    Duration ttl,
    Future<List<Repo>> Function() load,
    List<Repo> Function() fallback, {
    required bool useCache,
  }) async {
    if (useCache) {
      final fresh = _cache.read(key);
      if (fresh != null) return fresh.copyWith(fromCache: true);

      final stale = _cache.stale(key);
      if (stale != null) {
        // SWR：先返回陈旧值，后台静默刷新并写回缓存；失败保留陈旧值不覆盖。
        unawaited(_loadRemote(key, ttl, load, fallback, useCache: true));
        return stale.copyWith(isStale: true);
      }
    }

    return _loadRemote(key, ttl, load, fallback, useCache: useCache);
  }

  /// 去重 + 重试 + 兜底；成功且非空写回缓存。同 key 并发共享同一个 completer 结果。
  Future<RepoFeedResult> _loadRemote(
    String key,
    Duration ttl,
    Future<List<Repo>> Function() load,
    List<Repo> Function() fallback, {
    required bool useCache,
  }) {
    final existing = _inflight[key];
    if (existing != null) return existing;

    final completer = Completer<RepoFeedResult>();
    _inflight[key] = completer.future;
    unawaited(() async {
      try {
        final result = await _invoke(load, fallback);
        if (useCache && result.isRemote && result.repos.isNotEmpty) {
          _cache.write(key, result, ttl: ttl);
        }
        completer.complete(result);
      } finally {
        _inflight.remove(key);
      }
    }());
    return completer.future;
  }

  Future<RepoFeedResult> _invoke(
    Future<List<Repo>> Function() load,
    List<Repo> Function() fallback,
  ) async {
    try {
      final repos = await withBackoff(
        (_) => load(),
        maxAttempts: maxAttempts,
        base: backoffBase,
        sleep: _sleep,
        retryIf: _retryIf ?? _defaultRetryable,
      );
      if (repos.isEmpty) {
        return RepoFeedResult.seed(fallback(), reason: '远端返回空列表，已使用本地种子兜底');
      }
      return RepoFeedResult.remote(repos);
    } catch (e) {
      _observeRateLimit(e);
      final kind = classifyRepoError(e);
      return RepoFeedResult.seed(fallback(), errorKind: kind, reason: kind.label);
    }
  }

  /// 仅离线 / 超时 / 5xx 可重试；限流与未知错误不重试。
  bool _defaultRetryable(Object e) {
    final kind = classifyRepoError(e);
    return kind == RepoFeedError.offline || kind == RepoFeedError.timeout || kind == RepoFeedError.server;
  }

  /// 从失败响应头读取限流快照，写入 tracker 并触发回调。
  void _observeRateLimit(Object e) {
    if (e is! DioException) return;
    final headers = e.response?.headers;
    if (headers == null) return;
    final info = RateLimitInfo(
      remaining: _parseInt(headers.value('x-ratelimit-remaining')),
      resetAt: _parseResetAt(headers.value('x-ratelimit-reset')),
    );
    _tracker?.update(info);
    _onRateLimitUpdate?.call(info);
  }

  int? _parseInt(String? raw) => raw == null || raw.isEmpty ? null : int.tryParse(raw);

  DateTime? _parseResetAt(String? raw) {
    final seconds = _parseInt(raw);
    if (seconds == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }

  List<Repo> _seedMatch(String fullName) {
    final m = _fallback.where((r) => r.fullName == fullName).toList();
    return m.isEmpty ? _fallback : m;
  }

  List<Repo> _localSearch(String query) => searchRepos(_fallback, query);
}
