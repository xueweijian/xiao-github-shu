import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/http_client.dart';
import 'package:gituncle/core/ai/llm_client.dart';

import 'fake_http_client.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      Future.value(handler(options));

  @override
  void close({bool force = false}) {}
}

Future<AiFailure> _captureFailure(Future<void> Function() fn) async {
  try {
    await fn();
  } on AiFailure catch (e) {
    return e;
  }
  throw StateError('未抛出 AiFailure');
}

void main() {
  group('LlmClient.chat（fake 注入）', () {
    test('成功响应解析 choices[0].message.content，请求体携带 model / messages', () async {
      final fake = FakeAiHttpClient(
        response: {
          'choices': [
            {'message': {'role': 'assistant', 'content': '你好，这是种草文案'}},
          ],
        },
      );
      final client = LlmClient(fake);

      final out = await client.chat(
        config: const AiEndpointConfig(baseUrl: 'https://api/v1', apiKey: 'sk-abc123', model: 'gpt-x'),
        messages: [const LlmChatMessage(role: 'user', content: 'ping')],
      );

      expect(out, '你好，这是种草文案');
      expect(fake.lastPath, '/chat/completions');
      expect(fake.lastBody!['model'], 'gpt-x');
      expect(fake.lastApiKey, 'sk-abc123');
      final messages = fake.lastBody!['messages'] as List;
      expect(messages.first['role'], 'user');
    });

    test('apiKey 为空时不记录密钥（本地无鉴权端点）', () async {
      final fake = FakeAiHttpClient(
        response: {
          'choices': [
            {'message': {'content': '本地端点文案'}},
          ],
        },
      );
      final client = LlmClient(fake);

      await client.chat(
        config: const AiEndpointConfig(baseUrl: 'https://local/v1', model: 'local-model'),
        messages: [const LlmChatMessage(role: 'user', content: 'ping')],
      );

      expect(fake.lastApiKey, '');
      expect(fake.lastApiKey, isEmpty);
    });

    test('响应缺少 choices → AiFailure.parse', () async {
      final fake = FakeAiHttpClient(response: <String, Object?>{});
      final client = LlmClient(fake);

      final failure = await _captureFailure(() => client.chat(
            config: const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
            messages: const [],
          ));

      expect(failure.kind, AiFailureKind.parse);
    });

    test('content 为空 → AiFailure.parse', () async {
      final fake = FakeAiHttpClient(
        response: {
          'choices': [
            {'message': {'content': '   '}},
          ],
        },
      );
      final client = LlmClient(fake);

      final failure = await _captureFailure(() => client.chat(
            config: const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
            messages: const [],
          ));

      expect(failure.kind, AiFailureKind.parse);
    });
  });

  group('DioAiHttpClient 失败映射（stub 适配器，无真实网络）', () {
    Dio dioWith(ResponseBody Function(RequestOptions) handler) =>
        Dio()..httpClientAdapter = _StubAdapter(handler);

    test('401/403 → auth 失败，错误信息不含密钥原文', () async {
      final dio = dioWith((opts) => throw DioException(
            requestOptions: opts,
            response: Response(requestOptions: opts, statusCode: 401),
            type: DioExceptionType.badResponse,
          ));
      final client = LlmClient(DioAiHttpClient(dio));

      final failure = await _captureFailure(() => client.chat(
            config: const AiEndpointConfig(baseUrl: 'https://x/v1', apiKey: 'sk-secret-key-999', model: 'm'),
            messages: const [],
          ));

      expect(failure.kind, AiFailureKind.auth);
      expect(failure.message, isNot(contains('sk-secret-key-999')));
    });

    test('500 → server 失败', () async {
      final dio = dioWith((opts) => throw DioException(
            requestOptions: opts,
            response: Response(requestOptions: opts, statusCode: 500),
            type: DioExceptionType.badResponse,
          ));
      final client = LlmClient(DioAiHttpClient(dio));

      final failure = await _captureFailure(() => client.chat(
            config: const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
            messages: const [],
          ));

      expect(failure.kind, AiFailureKind.server);
    });

    test('连接超时 → timeout 失败', () async {
      final dio = dioWith((opts) => throw DioException(
            requestOptions: opts,
            type: DioExceptionType.connectionTimeout,
          ));
      final client = LlmClient(DioAiHttpClient(dio));

      final failure = await _captureFailure(() => client.chat(
            config: const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
            messages: const [],
          ));

      expect(failure.kind, AiFailureKind.timeout);
    });

    test('baseUrl 末尾斜杠被规范化后拼接 path', () async {
      RequestOptions? captured;
      final dio = dioWith((opts) {
        captured = opts;
        return ResponseBody.fromString(
          '{"choices":[{"message":{"content":"ok"}}]}',
          200,
          headers: {'content-type': ['application/json']},
        );
      });
      final client = LlmClient(DioAiHttpClient(dio));

      await client.chat(
        config: const AiEndpointConfig(baseUrl: 'https://x/v1///', model: 'm'),
        messages: const [],
      );

      expect(captured!.uri.toString(), 'https://x/v1/chat/completions');
    });
  });
}
