import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/http_client.dart';

void main() {
  group('AiEndpointConfig 序列化与掩码', () {
    test('fromJson / toJson 往返一致', () {
      const cfg = AiEndpointConfig(baseUrl: 'https://api.example.com/v1', apiKey: 'sk-secret-123', model: 'gpt-x');
      final restored = AiEndpointConfig.fromJson(cfg.toJson());
      expect(restored.baseUrl, cfg.baseUrl);
      expect(restored.apiKey, cfg.apiKey);
      expect(restored.model, cfg.model);
    });

    test('fromJson 对非法输入返回空配置，不抛异常', () {
      expect(AiEndpointConfig.fromJson(null).baseUrl, '');
      expect(AiEndpointConfig.fromJson('oops').model, '');
    });

    test('isConfigured：baseUrl 与 model 非空即可，apiKey 可留空', () {
      expect(const AiEndpointConfig(baseUrl: 'https://x', model: 'm').isConfigured, isTrue);
      expect(const AiEndpointConfig(baseUrl: 'https://x').isConfigured, isFalse);
      expect(const AiEndpointConfig(model: 'm').isConfigured, isFalse);
    });

    test('toString 掩码 API Key，不泄露原文', () {
      const cfg = AiEndpointConfig(baseUrl: 'https://x/v1', apiKey: 'sk-secret-123456', model: 'gpt-x');
      expect(cfg.toString(), contains('sk-s***'));
      expect(cfg.toString(), isNot(contains('secret-123456')));
      expect(cfg.maskedApiKey, 'sk-s***');
    });

    test('空 API Key 掩码为空串', () {
      expect(const AiEndpointConfig().maskedApiKey, '');
    });
  });

  group('AiSettingsResolver 优先级与来源', () {
    const resolver = AiSettingsResolver();
    const dart = AiDartDefineDefaults(
      llm: AiEndpointConfig(baseUrl: 'https://dart', apiKey: 'dart-key', model: 'dart-model'),
      image: AiEndpointConfig(baseUrl: 'https://dart-img', apiKey: 'dart-img-key', model: 'dart-img-model'),
    );

    AiSettings resolve(AiEndpointConfig llm, AiEndpointConfig image) => resolver.resolve(
          runtimeLlm: llm,
          runtimeImage: image,
          runtimeProvider: ImageProviderKind.pollinations,
          defaults: dart,
        );

    test('运行时为空 → 逐字段回退 dart-define，来源 dartDefine', () {
      final settings = resolve(const AiEndpointConfig(), const AiEndpointConfig());
      expect(settings.llm.baseUrl, 'https://dart');
      expect(settings.llm.apiKey, 'dart-key');
      expect(settings.llm.model, 'dart-model');
      expect(resolver.sourceOf(const AiEndpointConfig(), dart.llm), AiConfigSource.dartDefine);
    });

    test('运行时非空 → 覆盖 dart-define，来源 runtime', () {
      const rt = AiEndpointConfig(baseUrl: 'https://rt', apiKey: 'rt-key', model: 'rt-model');
      final settings = resolve(rt, rt);
      expect(settings.llm.baseUrl, 'https://rt');
      expect(settings.llm.apiKey, 'rt-key');
      expect(settings.llm.model, 'rt-model');
      expect(resolver.sourceOf(rt, dart.llm), AiConfigSource.runtime);
    });

    test('运行时仅填 Model，其余字段回退 dart-define，来源 runtime', () {
      const rt = AiEndpointConfig(model: 'rt-model');
      final settings = resolve(rt, rt);
      expect(settings.llm.baseUrl, 'https://dart');
      expect(settings.llm.apiKey, 'dart-key');
      expect(settings.llm.model, 'rt-model');
      expect(resolver.sourceOf(rt, dart.llm), AiConfigSource.runtime);
    });

    test('两者都空 → 未配置', () {
      expect(resolver.sourceOf(const AiEndpointConfig(), const AiEndpointConfig()), AiConfigSource.unconfigured);
    });

    test('默认生图来源为 Pollinations', () {
      expect(const AiSettings().imageProvider, ImageProviderKind.pollinations);
    });
  });

  group('normalizeBaseUrl 尾斜杠规范化', () {
    test('去掉单个末尾斜杠', () {
      expect(normalizeBaseUrl('https://x/v1/'), 'https://x/v1');
    });
    test('去掉多个末尾斜杠', () {
      expect(normalizeBaseUrl('https://x/v1///'), 'https://x/v1');
    });
    test('裁剪首尾空白', () {
      expect(normalizeBaseUrl('  https://x/v1  '), 'https://x/v1');
    });
    test('本身无斜杠保持不变', () {
      expect(normalizeBaseUrl('https://x/v1'), 'https://x/v1');
    });
  });
}
