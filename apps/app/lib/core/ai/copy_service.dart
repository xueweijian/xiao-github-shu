// 文案服务：远端 LLM 优先；未配置 / 失败返回 null，由调用方隐藏 AI 入口。
// 注意：本地模板（非 AI）不在本服务内拼装，不允许把本地文案伪装成 AI 结果。

import 'config.dart';
import 'http_client.dart';
import 'llm_client.dart';
import 'prompt.dart';
import 'result.dart';

/// 文案生成结果。
class AiCopyResult {
  const AiCopyResult({required this.text, required this.source});

  final String text;
  final AiResultSource source;

  bool get isRemote => source == AiResultSource.remote;
}

/// 种草文案服务。
class AiCopyService {
  AiCopyService({required this.settings, required this.llm});

  final AiSettings settings;
  final LlmClient llm;

  /// 当前是否可用：false 时调用方应隐藏 AI 文案 / AI 伴读入口，不发请求。
  bool get isAvailable => settings.llm.isConfigured;

  /// 生成文案；未配置或远端失败返回 null，不抛异常。
  Future<AiCopyResult?> generate({
    required String repoName,
    String description = '',
    String style = '小红书体',
  }) async {
    if (!isAvailable) return null;
    try {
      final text = await llm.chat(
        config: settings.llm,
        messages: buildCopyMessages(repoName: repoName, description: description, style: style),
      );
      if (text.trim().isEmpty) return null;
      return AiCopyResult(text: text, source: AiResultSource.remote);
    } on AiFailure {
      return null;
    } catch (_) {
      return null;
    }
  }
}
