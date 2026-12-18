import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/http_client.dart';
import 'package:gituncle/core/ai/pollinations_provider.dart';

import 'fake_probe.dart';

void main() {
  group('buildPollinationsUrl 构造规范', () {
    test('prompt 做 URL 编码（空格 / & 被转义）', () {
      const prompt = 'A 猫 & 狗';
      final url = buildPollinationsUrl(prompt: prompt, width: 768, height: 768);
      final uri = Uri.parse(url);
      expect(uri.host, 'image.pollinations.ai');
      expect(url, contains(Uri.encodeComponent(prompt)));
      expect(uri.queryParameters['model'], 'flux');
    });

    test('尺寸超过 768×768 面积上限时等比缩到上限内', () {
      final url = buildPollinationsUrl(prompt: 'cover', width: 1024, height: 1024);
      final params = Uri.parse(url).queryParameters;
      final w = int.parse(params['width']!);
      final h = int.parse(params['height']!);
      expect(w, lessThanOrEqualTo(768));
      expect(h, lessThanOrEqualTo(768));
      expect(w * h, lessThanOrEqualTo(768 * 768));
    });

    test('未超上限时保留原始尺寸', () {
      final url = buildPollinationsUrl(prompt: 'cover', width: 640, height: 480);
      final params = Uri.parse(url).queryParameters;
      expect(params['width'], '640');
      expect(params['height'], '480');
    });

    test('传入 seed 时写入 URL', () {
      final url = buildPollinationsUrl(prompt: 'cover', width: 768, height: 768, seed: 42);
      expect(Uri.parse(url).queryParameters['seed'], '42');
    });

    test('不传 seed 时 URL 不含 seed 参数', () {
      final url = buildPollinationsUrl(prompt: 'cover', width: 768, height: 768);
      expect(Uri.parse(url).queryParameters.containsKey('seed'), isFalse);
    });
  });

  group('PollinationsImageProvider', () {
    test('探测 200 → 返回直出 URL，source=remote', () async {
      final probe = FakeProbe(status: 200);
      final provider = PollinationsImageProvider(probe: probe, seed: 7);

      final res = await provider.generate(prompt: '开源项目封面', width: 768, height: 768);

      expect(res.isRemote, isTrue);
      expect(res.url, isNotNull);
      expect(res.url, probe.lastUrl);
      expect(probe.lastUrl, contains('model=flux'));
    });

    test('402 限频 → rateLimit 失败，提示下次可用时间，不含密钥', () async {
      final probe = FakeProbe(status: 402, retryAfter: '45');
      final provider = PollinationsImageProvider(probe: probe);

      AiFailure? failure;
      try {
        await provider.generate(prompt: '封面', width: 768, height: 768);
      } on AiFailure catch (e) {
        failure = e;
      }

      expect(failure?.kind, AiFailureKind.rateLimit);
      expect(failure?.message, contains('后再试'));
      expect(failure?.message, contains('45'));
    });

    test('429 携带 Retry-After → 失败信息包含等待秒数', () async {
      final probe = FakeProbe(status: 429, retryAfter: '12');
      final provider = PollinationsImageProvider(probe: probe);

      AiFailure? failure;
      try {
        await provider.generate(prompt: '封面', width: 768, height: 768);
      } on AiFailure catch (e) {
        failure = e;
      }

      expect(failure?.kind, AiFailureKind.rateLimit);
      expect(failure?.message, contains('12'));
    });

    test('500 → server 失败', () async {
      final probe = FakeProbe(status: 503);
      final provider = PollinationsImageProvider(probe: probe);

      AiFailure? failure;
      try {
        await provider.generate(prompt: '封面', width: 768, height: 768);
      } on AiFailure catch (e) {
        failure = e;
      }

      expect(failure?.kind, AiFailureKind.server);
    });

    test('探测超时 → timeout 失败', () async {
      final probe = FakeProbe(failure: AiFailure(kind: AiFailureKind.timeout, message: '请求超时（30s 内未响应）'));
      final provider = PollinationsImageProvider(probe: probe);

      AiFailure? failure;
      try {
        await provider.generate(prompt: '封面', width: 768, height: 768);
      } on AiFailure catch (e) {
        failure = e;
      }

      expect(failure?.kind, AiFailureKind.timeout);
    });

    test('isAvailable 恒为 true（免 Key）', () {
      expect(PollinationsImageProvider().isAvailable, isTrue);
      expect(PollinationsImageProvider().id, 'pollinations');
    });
  });
}
