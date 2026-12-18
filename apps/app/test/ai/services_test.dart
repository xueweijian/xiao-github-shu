import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/cover_service.dart';
import 'package:gituncle/core/ai/copy_service.dart';
import 'package:gituncle/core/ai/http_client.dart';
import 'package:gituncle/core/ai/llm_client.dart';
import 'package:gituncle/core/ai/openai_image_provider.dart';
import 'package:gituncle/core/ai/pollinations_provider.dart';

import 'fake_http_client.dart';
import 'fake_probe.dart';

void main() {
  group('AiCopyService', () {
    test('未配置 → isAvailable=false，generate 返回 null，不发请求', () async {
      final fake = FakeAiHttpClient();
      final service = AiCopyService(
        settings: const AiSettings(),
        llm: LlmClient(fake),
      );

      expect(service.isAvailable, isFalse);
      final result = await service.generate(repoName: 'MyRepo');

      expect(result, isNull);
      expect(fake.callCount, 0);
    });

    test('远端成功 → source=remote，文案来自 LLM', () async {
      final fake = FakeAiHttpClient(
        response: {
          'choices': [
            {'message': {'content': '远端生成的种草文案'}},
          ],
        },
      );
      final service = AiCopyService(
        settings: AiSettings(llm: AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm')),
        llm: LlmClient(fake),
      );

      final result = await service.generate(repoName: 'MyRepo');

      expect(result?.isRemote, isTrue);
      expect(result?.text, '远端生成的种草文案');
    });

    test('远端 401 → 返回 null，不抛异常，文案不含密钥', () async {
      final fake = FakeAiHttpClient(
        failure: AiFailure(kind: AiFailureKind.auth, message: '鉴权失败（HTTP 401），请检查 API Key'),
      );
      final service = AiCopyService(
        settings: AiSettings(
          llm: AiEndpointConfig(baseUrl: 'https://x/v1', apiKey: 'sk-secret-777', model: 'm'),
        ),
        llm: LlmClient(fake),
      );

      final result = await service.generate(repoName: 'MyRepo');

      expect(result, isNull);
    });

    test('远端超时 → 返回 null，不抛异常', () async {
      final fake = FakeAiHttpClient(
        failure: AiFailure(kind: AiFailureKind.timeout, message: '请求超时（30s 内未响应）'),
      );
      final service = AiCopyService(
        settings: AiSettings(llm: AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm')),
        llm: LlmClient(fake),
      );

      final result = await service.generate(repoName: 'MyRepo');

      expect(result, isNull);
    });

    test('远端返回空文案 → 返回 null', () async {
      final fake = FakeAiHttpClient(
        response: {
          'choices': [
            {'message': {'content': '   '}},
          ],
        },
      );
      final service = AiCopyService(
        settings: AiSettings(llm: AiEndpointConfig(baseUrl: 'https://x/v1', model: 'm')),
        llm: LlmClient(fake),
      );

      final result = await service.generate(repoName: 'MyRepo');

      expect(result, isNull);
    });
  });

  group('CoverImageService · Pollinations 默认 provider', () {
    test('探测 200 → source=remote，返回直出 URL', () async {
      final probe = FakeProbe(status: 200);
      final service = CoverImageService(provider: PollinationsImageProvider(probe: probe));

      expect(service.isAvailable, isTrue);
      final result = await service.generate('封面提示词');

      expect(result.isRemote, isTrue);
      expect(result.url, isNotNull);
    });

    test('402 限频 → url=null, fallback，不抛异常', () async {
      final probe = FakeProbe(status: 402, retryAfter: '45');
      final service = CoverImageService(provider: PollinationsImageProvider(probe: probe));

      final result = await service.generate('封面提示词');

      expect(result.url, null);
      expect(result.isRemote, isFalse);
    });

    test('500 → url=null, fallback', () async {
      final probe = FakeProbe(status: 500);
      final service = CoverImageService(provider: PollinationsImageProvider(probe: probe));

      final result = await service.generate('封面提示词');

      expect(result.url, null);
      expect(result.isRemote, isFalse);
    });
  });

  group('CoverImageService · 自备 OpenAI 端点', () {
    test('未配置端点 → provider 不可用，url=null, fallback，不发请求', () async {
      final fake = FakeAiHttpClient();
      final service = CoverImageService(
        provider: OpenAiImageProvider(const AiEndpointConfig(), http: fake),
      );

      expect(service.isAvailable, isFalse);
      final result = await service.generate('封面提示词');

      expect(result.url, null);
      expect(result.isRemote, isFalse);
      expect(fake.callCount, 0);
    });

    test('远端返回 url → source=remote', () async {
      final fake = FakeAiHttpClient(
        response: {
          'data': [
            {'url': 'https://cdn.example.com/cover.png'},
          ],
        },
      );
      final service = CoverImageService(
        provider: OpenAiImageProvider(
          AiEndpointConfig(baseUrl: 'https://x/v1', model: 'sd-x'),
          http: fake,
        ),
      );

      final result = await service.generate('封面提示词');

      expect(result.url, 'https://cdn.example.com/cover.png');
      expect(result.isRemote, isTrue);
    });

    test('仅 b64_json → url=null, fallback', () async {
      final fake = FakeAiHttpClient(
        response: {
          'data': [
            {'b64_json': 'base64payload'},
          ],
        },
      );
      final service = CoverImageService(
        provider: OpenAiImageProvider(
          AiEndpointConfig(baseUrl: 'https://x/v1', model: 'sd-x'),
          http: fake,
        ),
      );

      final result = await service.generate('封面提示词');

      expect(result.url, null);
      expect(result.isRemote, isFalse);
    });

    test('远端 401 → url=null, fallback，不抛异常', () async {
      final fake = FakeAiHttpClient(
        failure: AiFailure(kind: AiFailureKind.auth, message: '鉴权失败（HTTP 401）'),
      );
      final service = CoverImageService(
        provider: OpenAiImageProvider(
          AiEndpointConfig(baseUrl: 'https://x/v1', apiKey: 'sk-img-7', model: 'sd-x'),
          http: fake,
        ),
      );

      final result = await service.generate('封面提示词');

      expect(result.url, null);
      expect(result.isRemote, isFalse);
    });

    test('远端超时 → url=null, fallback', () async {
      final fake = FakeAiHttpClient(
        failure: AiFailure(kind: AiFailureKind.timeout, message: '请求超时（30s 内未响应）'),
      );
      final service = CoverImageService(
        provider: OpenAiImageProvider(
          AiEndpointConfig(baseUrl: 'https://x/v1', model: 'sd-x'),
          http: fake,
        ),
      );

      final result = await service.generate('封面提示词');

      expect(result.url, null);
      expect(result.isRemote, isFalse);
    });
  });
}
