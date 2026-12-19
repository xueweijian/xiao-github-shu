// RemoteCache TTL 行为：新鲜命中可读；过期后 read 返回 null 但 stale 保留；可按 key 配 TTL。
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/remote_cache.dart';
import 'package:gituncle/core/api/repo_repository.dart';
import 'package:gituncle/core/data/seed_data.dart';

RepoFeedResult _feed() => RepoFeedResult.remote([seedRepos.first]);

void main() {
  test('TTL 内 read 命中且 isFresh=true；stale 同样可取', () {
    var now = DateTime(2026, 12, 17, 12);
    final cache = RemoteCache(now: () => now, defaultTtl: const Duration(minutes: 5));
    final result = _feed();

    cache.write('trending', result);

    expect(cache.read('trending'), same(result));
    expect(cache.isFresh('trending'), isTrue);
    expect(cache.stale('trending'), same(result));
  });

  test('超过 TTL 后 read 返回 null，但陈旧条目仍可经 stale 读取', () {
    var now = DateTime(2026, 12, 17, 12);
    final cache = RemoteCache(now: () => now, defaultTtl: const Duration(minutes: 5));
    cache.write('trending', _feed());

    now = now.add(const Duration(minutes: 6));

    expect(cache.read('trending'), isNull);
    expect(cache.isFresh('trending'), isFalse);
    expect(cache.stale('trending'), isNotNull);
  });

  test('write 可覆盖单 key TTL；短 TTL 先过期、长 TTL 仍新鲜', () {
    var now = DateTime(2026, 12, 17, 12);
    final cache = RemoteCache(now: () => now);
    cache.write('search:k', _feed(), ttl: const Duration(minutes: 2));
    cache.write('detail:o/r', _feed(), ttl: const Duration(minutes: 10));

    now = now.add(const Duration(minutes: 5));

    expect(cache.read('search:k'), isNull);
    expect(cache.read('detail:o/r'), isNotNull);
  });

  test('invalidate / clear 移除条目', () {
    final cache = RemoteCache();
    cache.write('a', _feed());
    cache.write('b', _feed());

    cache.invalidate('a');
    expect(cache.read('a'), isNull);
    expect(cache.read('b'), isNotNull);

    cache.clear();
    expect(cache.read('b'), isNull);
  });
}
