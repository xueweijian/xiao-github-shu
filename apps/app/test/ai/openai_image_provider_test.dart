import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/http_client.dart';
import 'package:gituncle/core/ai/openai_image_provider.dart';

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
  group('OpenAiImageProvider 成功解析', () {
    test('data[0].url → remote 结果，请求体携带 model/prompt/size', () async {
      final fake = FakeAiHttpClient(
        response: {
          'data': [
            {'url': 'https://cdn.example.com/cover.png'},
          ],
        },
      );
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', apiKey: 'sk-img-1', model: 'dall-e-3'),
        http: fake,
      );

      final res = await provider.generate(prompt: '开源项目封面', width: 768, height: 768);

      expect(res.url, 'https://cdn.example.com/cover.png');
      expect(fake.lastPath, '/images/generations');
      expect(fake.lastBody!['model'], 'dall-e-3');
      expect(fake.lastBody!['size'], '768x768');
      expect(fake.lastApiKey, 'sk-img-1');
    });

    test('data[0].b64_json → url=null（本轮不落盘）', () async {
      final fake = FakeAiHttpClient(
        response: {
          'data': [
            {'b64_json': 'base64payload'},
          ],
        },
      );
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'sd-x'),
        http: fake,
      );

      final res = await provider.generate(prompt: '封面', width: 768, height: 768);

      expect(res.url, null);
    });

    test('data 为空 → parse 失败', () async {
      final fake = FakeAiHttpClient(response: <String, Object?>{});
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
        http: fake,
      );

      final failure = await _captureFailure(() => provider.generate(prompt: '封面', width: 768, height: 768));

      expect(failure.kind, AiFailureKind.parse);
    });

    test('data[0] 既无 url 也无 b64_json → parse 失败', () async {
      final fake = FakeAiHttpClient(
        response: {
          'data': [
            <String, Object?>{},
          ],
        },
      );
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
        http: fake,
      );

      final failure = await _captureFailure(() => provider.generate(prompt: '封面', width: 768, height: 768));

      expect(failure.kind, AiFailureKind.parse);
    });
  });

  group('失败映射（stub 适配器，无真实网络）', () {
    test('401 → auth 失败，错误信息不含密钥原文', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubAdapter((opts) => throw DioException(
              requestOptions: opts,
              response: Response(requestOptions: opts, statusCode: 401),
              type: DioExceptionType.badResponse,
            ));
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', apiKey: 'sk-img-secret-777', model: 'm'),
        http: DioAiHttpClient(dio),
      );

      final failure = await _captureFailure(() => provider.generate(prompt: '封面', width: 768, height: 768));

      expect(failure.kind, AiFailureKind.auth);
      expect(failure.message, isNot(contains('sk-img-secret-777')));
    });

    test('500 → server 失败', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubAdapter((opts) => throw DioException(
              requestOptions: opts,
              response: Response(requestOptions: opts, statusCode: 503),
              type: DioExceptionType.badResponse,
            ));
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
        http: DioAiHttpClient(dio),
      );

      final failure = await _captureFailure(() => provider.generate(prompt: '封面', width: 768, height: 768));

      expect(failure.kind, AiFailureKind.server);
    });

    test('连接超时 → timeout 失败', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubAdapter((opts) => throw DioException(
              requestOptions: opts,
              type: DioExceptionType.connectionTimeout,
            ));
      final provider = OpenAiImageProvider(
        const AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm'),
        http: DioAiHttpClient(dio),
      );

      final failure = await _captureFailure(() => provider.generate(prompt: '封面', width: 768, height: 768));

      expect(failure.kind, AiFailureKind.timeout);
    });
  });

  test('未配置端点 → isAvailable=false，不发请求', () {
    final provider = OpenAiImageProvider(const AiEndpointConfig());
    expect(provider.isAvailable, isFalse);
    expect(provider.id, 'openai');
  });
}
