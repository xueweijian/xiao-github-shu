// 远端结果的内存 TTL 缓存：新鲜命中直接返回；过期条目保留为陈旧值供 SWR 兜底。
// 纯内存、无副作用；clock 可注入便于测试 TTL 边界。
import 'repo_repository.dart';

class RemoteCache {
  RemoteCache({DateTime Function()? now, this.defaultTtl = const Duration(minutes: 5)})
      : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Duration defaultTtl;
  final Map<String, _Entry> _entries = {};

  bool _isFresh(_Entry e) => !_now().isAfter(e.expiresAt);

  /// 取新鲜结果；过期 / 缺失返回 null（条目仍保留，可用 [stale] 读到陈旧值）。
  RepoFeedResult? read(String key) {
    final e = _entries[key];
    if (e == null || !_isFresh(e)) return null;
    return e.result;
  }

  /// 忽略 TTL：取最后一次写入的结果（SWR 先返回陈旧值场景）。
  RepoFeedResult? stale(String key) => _entries[key]?.result;

  /// 条目存在且仍在 TTL 内。
  bool isFresh(String key) {
    final e = _entries[key];
    return e != null && _isFresh(e);
  }

  /// 写入缓存；[ttl] 缺省用 [defaultTtl]（feed 5min / detail 10min / search 2min）。
  void write(String key, RepoFeedResult result, {Duration? ttl}) {
    _entries[key] = _Entry(result, _now().add(ttl ?? defaultTtl));
  }

  void invalidate(String key) => _entries.remove(key);

  void clear() => _entries.clear();
}

class _Entry {
  _Entry(this.result, this.expiresAt);
  final RepoFeedResult result;
  final DateTime expiresAt;
}
