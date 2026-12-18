// OpenAI 兼容 LLM 客户端：POST {baseUrl}/chat/completions，解析 choices[0].message.content。

import 'config.dart';
import 'http_client.dart';

/// 单条聊天消息。
class LlmChatMessage {
  const LlmChatMessage({required this.role, required this.content});

  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};
}

/// LLM 客户端：依赖注入的 [AiHttpClient]，默认 dio；测试可替换。
class LlmClient {
  LlmClient(this._http);

  final AiHttpClient _http;

  /// 调用 chat/completions；失败抛 [AiFailure]，不吞异常。
  Future<String> chat({
    required AiEndpointConfig config,
    required List<LlmChatMessage> messages,
    double temperature = 0.7,
  }) async {
    final body = <String, Object?>{
      'model': config.model.trim(),
      'messages': [for (final m in messages) m.toJson()],
      'temperature': temperature,
    };
    final json = await _http.postJson(
      baseUrl: config.baseUrl,
      path: '/chat/completions',
      body: body,
      apiKey: config.apiKey,
      timeout: const Duration(seconds: 30),
    );

    final choices = json['choices'];
    if (choices is! List || choices.isEmpty) {
      throw AiFailure(kind: AiFailureKind.parse, message: '响应缺少 choices');
    }
    final first = choices.first;
    if (first is! Map) {
      throw AiFailure(kind: AiFailureKind.parse, message: 'choices[0] 结构非法');
    }
    final message = first['message'];
    if (message is! Map) {
      throw AiFailure(kind: AiFailureKind.parse, message: 'choices[0].message 结构非法');
    }
    final content = message['content'];
    if (content is! String || content.trim().isEmpty) {
      throw AiFailure(kind: AiFailureKind.parse, message: 'choices[0].message.content 为空');
    }
    return content.trim();
  }
}
