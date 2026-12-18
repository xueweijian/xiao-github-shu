// Pollinations 生图 provider（默认，免 Key）：URL 直出，GET 探测可用性。
// 限制：免费档按 IP 限频（约 45 秒 1 张），超速返回 402/429；带小水印；
// 面积上限 768×768，超出自动等比缩小；单一模型 flux；结果公开缓存；尽力而为。

import 'cover_provider.dart';
import 'http_client.dart';
import 'result.dart';

/// 单边像素上限（面积上限 768×768）。
const int pollinationsMaxSide = 768;

/// 按面积上限等比缩放尺寸，保证宽高均不超过 [pollinationsMaxSide]。
(int, int) clampPollinationsSize(int width, int height) {
  const maxArea = pollinationsMaxSide * pollinationsMaxSide;
  var w = width <= 0 ? pollinationsMaxSide : width;
  var h = height <= 0 ? pollinationsMaxSide : height;
  final area = w * h;
  if (area > maxArea) {
    final scale = maxArea / area;
    w = (w * scale).round();
    h = (h * scale).round();
  }
  if (w > pollinationsMaxSide) w = pollinationsMaxSide;
  if (h > pollinationsMaxSide) h = pollinationsMaxSide;
  return (w, h);
}

/// 构造 Pollinations 直出 URL（prompt 做 URL 编码）。
String buildPollinationsUrl({required String prompt, required int width, required int height, int? seed}) {
  final size = clampPollinationsSize(width, height);
  final buf = StringBuffer(
    'https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}'
    '?width=${size.$1}&height=${size.$2}&model=flux',
  );
  if (seed != null) buf.write('&seed=$seed');
  return buf.toString();
}

/// Pollinations 生图 provider：免 Key、免费；失败返回类型化失败，由调用方回退渐变封面。
class PollinationsImageProvider implements CoverImageProvider {
  PollinationsImageProvider({HttpProbe? probe, this.seed}) : _probe = probe ?? DioHttpProbe();

  final HttpProbe _probe;

  /// 可复现随机种子；为空时由服务端随机。
  final int? seed;

  @override
  final String id = 'pollinations';

  @override
  bool get isAvailable => true;

  @override
  Future<CoverImageResult> generate({required String prompt, int width = 768, int height = 768}) async {
    final url = buildPollinationsUrl(prompt: prompt, width: width, height: height, seed: seed);
    await _probe.probe(url);
    return CoverImageResult(url: url, source: AiResultSource.remote);
  }
}
