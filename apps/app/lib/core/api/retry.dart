// 指数退避重试：仅对 [retryIf] 判定为可重试的错误（离线 / 超时 / 5xx）重试，
// 退避间隔按 base 翻倍：200 / 400 / 800ms。测试可注入 [sleep] 避免真等定时器。
import 'dart:async';

/// 退避睡眠函数：生产用 `Future.delayed`，测试可注入空操作或假定时器。
typedef RetrySleep = Future<void> Function(Duration delay);

/// 以指数退避执行 [fn]，最多 [maxAttempts] 次；不可重试或用尽次数后原样抛出最后一个错误。
///
/// [fn] 收到当前尝试序号（从 1 开始）。第 n 次失败后的等待为 `base * 2^(n-1)`。
Future<T> withBackoff<T>(
  Future<T> Function(int attempt) fn, {
  int maxAttempts = 3,
  Duration base = const Duration(milliseconds: 200),
  bool Function(Object error)? retryIf,
  RetrySleep? sleep,
}) async {
  final sleeper = sleep ?? Future.delayed;
  var attempt = 1;
  Object? lastError;
  while (attempt <= maxAttempts) {
    try {
      return await fn(attempt);
    } catch (e) {
      lastError = e;
      final retriable = retryIf?.call(e) ?? false;
      if (!retriable || attempt == maxAttempts) rethrow;
      await sleeper(base * (1 << (attempt - 1)));
      attempt++;
    }
  }
  // 理论上不可达；兜底抛出最后错误以满足返回类型。
  throw lastError!;
}
