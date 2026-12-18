// Prompt 构造：把仓库信息组装成 LLM 聊天消息 / 生图提示词。

import 'llm_client.dart';

/// 可选文案语气（与 AI 种草工坊既有风格对齐）。
const List<String> kAiCopyStyles = ['小红书体', '极客硬核', '沙雕整活', '部署型'];

String _safeName(String repoName) => repoName.trim().isEmpty ? 'MyRepo' : repoName.trim();

String _safePain(String description) =>
    description.trim().isEmpty ? '上手门槛低，小白两步就能跑' : description.trim();

/// 系统提示词：限定输出风格，避免空话。
String buildSystemPrompt() =>
    '你是一个开源项目种草文案写手，输出小红书风格的中文短文案，语气自然，标题抓人，正文克制，不要堆砌套话。';

/// 构造种草文案聊天消息：system + user。
List<LlmChatMessage> buildCopyMessages({
  required String repoName,
  String description = '',
  String style = '小红书体',
}) {
  final name = _safeName(repoName);
  final pain = _safePain(description);
  final user = '请为开源项目「$name」写一段种草文案。\n'
      '项目痛点 / 简介：$pain\n'
      '语气风格：$style\n'
      '输出：一句抓人标题 + 两段正文（每段不超过 60 字）+ 三条卖点。';
  return [
    LlmChatMessage(role: 'system', content: buildSystemPrompt()),
    LlmChatMessage(role: 'user', content: user),
  ];
}

/// 构造封面生图提示词：扁平插画、干净背景、画面内无文字。
String buildCoverPrompt({required String repoName, String description = ''}) {
  final name = _safeName(repoName);
  final topic = description.trim().isEmpty ? '开发者工具' : description.trim();
  return '开源项目封面插画，主题「$name」，$topic，现代扁平插画，干净纯色背景，画面内无文字，社交媒体封面比例';
}
