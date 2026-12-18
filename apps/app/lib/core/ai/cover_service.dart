// 封面服务：按所选 provider 生图；未可用 / 失败一律回退渐变封面（唯一允许的兜底）。

import 'cover_provider.dart';
import 'http_client.dart';
import 'result.dart';

/// 封面生图服务。
class CoverImageService {
  CoverImageService({required this.provider});

  final CoverImageProvider provider;

  /// 当前是否可用：false 时调用方应隐藏 AI 封面入口。
  bool get isAvailable => provider.isAvailable;

  /// 生成封面；任何异常都被兜住，返回 `url=null, source=fallback`。
  Future<CoverImageResult> generate(String prompt) async {
    if (!provider.isAvailable) {
      return const CoverImageResult(url: null, source: AiResultSource.fallback);
    }
    try {
      return await provider.generate(prompt: prompt);
    } on AiFailure {
      return const CoverImageResult(url: null, source: AiResultSource.fallback);
    } catch (_) {
      return const CoverImageResult(url: null, source: AiResultSource.fallback);
    }
  }
}
