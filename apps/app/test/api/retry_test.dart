// withBackoff 指数退避：可重试错误按 200/400ms 间隔重试至上限；不可重试立即抛出；用尽后抛出最后错误。
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/api/retry.dart';

DioException _offline() => DioException(
      requestOptions: RequestOptions(path: '/search/repositories'),
      type: DioExceptionType.connectionError,
      error: 'Failed host lookup: api.github.com',
    );

void main() {
  test('前两次离线失败、第三次成功 → 返回成功值，共调用 3 次，退避 200/400ms', () async {
    var calls = 0;
    final sleeps = <Duration>[];

    final result = await withBackoff<int>(
      (_) async {
        calls++;
        if (calls < 3) throw _offline();
        return 42;
      },
      maxAttempts: 3,
      base: const Duration(milliseconds: 200),
      retryIf: (e) => e is DioException,
      sleep: (d) async => sleeps.add(d),
    );

    expect(result, 42);
    expect(calls, 3);
    expect(sleeps, [const Duration(milliseconds: 200), const Duration(milliseconds: 400)]);
  });

  test('三次全部失败 → 抛出最后错误，共调用 3 次、睡眠 2 次', () async {
    var calls = 0;
    final sleeps = <Duration>[];

    await expectLater(
      withBackoff<int>(
        (_) async {
          calls++;
          throw _offline();
        },
        maxAttempts: 3,
        retryIf: (e) => e is DioException,
        sleep: (d) async => sleeps.add(d),
      ),
      throwsA(isA<DioException>()),
    );

    expect(calls, 3);
    expect(sleeps.length, 2);
  });

  test('retryIf 判定不可重试 → 立即抛出，不重试、不睡眠', () async {
    var calls = 0;
    final sleeps = <Duration>[];

    await expectLater(
      withBackoff<int>(
        (_) async {
          calls++;
          throw StateError('boom');
        },
        maxAttempts: 3,
        retryIf: (_) => false,
        sleep: (d) async => sleeps.add(d),
      ),
      throwsA(isA<StateError>()),
    );

    expect(calls, 1);
    expect(sleeps, isEmpty);
  });
}
