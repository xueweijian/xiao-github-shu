// 自备端点生图 provider（OpenAI 兼容）：POST {baseUrl}/images/generations，
// 解析 data[0].url 或 data[0].b64_json；未配置时 isAvailable=false，不发请求。

import 'config.dart';
import 'cover_provider.dart';
import 'http_client.dart';
import 'result.dart';

/// 自备 OpenAI 兼容端点生图 provider。
class OpenAiImageProvider implements CoverImageProvider {
  OpenAiImageProvider(this._config, {AiHttpClient? http}) : _http = http ?? DioAiHttpClient();

  final AiEndpointConfig _config;
  final AiHttpClient _http;

  @override
  String get id => 'openai';

  @override
  bool get isAvailable => _config.isConfigured;

  @override
  Future<CoverImageResult> generate({required String prompt, int width = 768, int height = 768}) async {
    final body = <String, Object?>{
      'model': _config.model.trim(),
      'prompt': prompt,
      'size': '${width}x$height',
    };
    final json = await _http.postJson(
      baseUrl: _config.baseUrl,
      path: '/images/generations',
      body: body,
      apiKey: _config.apiKey,
      timeout: const Duration(seconds: 30),
    );

    final data = json['data'];
    if (data is! List || data.isEmpty) {
      throw AiFailure(kind: AiFailureKind.parse, message: '响应缺少 data');
    }
    final first = data.first;
    if (first is! Map) {
      throw AiFailure(kind: AiFailureKind.parse, message: 'data[0] 结构非法');
    }
    final url = first['url'];
    final b64 = first['b64_json'];
    final urlStr = url is String && url.trim().isNotEmpty ? url.trim() : null;
    final b64Str = b64 is String && b64.trim().isNotEmpty ? b64.trim() : null;
    if (urlStr == null && b64Str == null) {
      throw AiFailure(kind: AiFailureKind.parse, message: 'data[0] 既无 url 也无 b64_json');
    }
    // 仅 b64_json：本轮不做本地落盘，调用方继续走渐变封面（见 docs/11-ai-endpoints.md）。
    return CoverImageResult(url: urlStr, source: urlStr == null ? AiResultSource.fallback : AiResultSource.remote);
  }
}
