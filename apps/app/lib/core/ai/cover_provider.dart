// 封面生图 provider 抽象：默认 Pollinations（免 Key），可切换自备 OpenAI 兼容端点。

import 'result.dart';

/// 封面图结果：[url] 为远端图片地址；null 表示调用方沿用本地渐变封面。
class CoverImageResult {
  const CoverImageResult({this.url, required this.source});

  final String? url;
  final AiResultSource source;

  bool get isRemote => source == AiResultSource.remote;
}

/// 封面生图 provider 契约。
abstract class CoverImageProvider {
  /// 提供方标识（如 `pollinations` / `openai`）。
  String get id;

  /// 当前是否可用：自备端点未配置时为 false；Pollinations 免 Key 恒为可用。
  bool get isAvailable;

  /// 生成封面；失败抛 AiFailure。成功返回可直接展示的图片 URL。
  Future<CoverImageResult> generate({required String prompt, int width, int height});
}
