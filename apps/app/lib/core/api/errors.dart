// 远端失败分类：枚举化，只对外暴露短中文文案；DioException 原文 / 堆栈 / 主机名
// 一律不上屏，避免把 "Failed host lookup" / SocketException 等技术细节展示给用户。
import 'package:dio/dio.dart';

/// 远端数据源失败类别。
enum RepoFeedError {
  /// 网络不可达 / DNS 解析失败 / 连接被拒绝。
  offline,

  /// 连接 / 发送 / 接收超时。
  timeout,

  /// 限流（429 / 403）。
  rateLimited,

  /// 服务端错误（5xx）。
  server,

  /// 其余未知错误。
  unknown,
}

extension RepoFeedErrorX on RepoFeedError {
  /// 上屏短文案：弱提示，不占首屏。
  String get label => switch (this) {
        RepoFeedError.offline => '离线·本地数据',
        RepoFeedError.timeout => '网络较慢·本地数据',
        RepoFeedError.rateLimited => '请求限流·本地数据',
        RepoFeedError.server => '服务暂不可用·本地数据',
        RepoFeedError.unknown => '本地数据',
      };

  /// 内部短原因（用于日志 / 兜底 chip 副标题），不含原始异常信息。
  String get reason => switch (this) {
        RepoFeedError.offline => '网络不可达',
        RepoFeedError.timeout => '请求超时',
        RepoFeedError.rateLimited => '请求过于频繁',
        RepoFeedError.server => '服务端错误',
        RepoFeedError.unknown => '未知错误',
      };
}

/// 把任意远端异常归类为 [RepoFeedError]；无法识别的归为 [RepoFeedError.unknown]。
/// 注意：本函数只做分类，不保留 / 不回传原始异常对象。
RepoFeedError classifyRepoError(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        // 连接类失败按超时归并；DNS / 拒绝连接归离线。
        return error.type == DioExceptionType.connectionError ? RepoFeedError.offline : RepoFeedError.timeout;
      case DioExceptionType.cancel:
        return RepoFeedError.offline;
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        if (status == 429 || status == 403) return RepoFeedError.rateLimited;
        if (status != null && status >= 500) return RepoFeedError.server;
        return RepoFeedError.unknown;
      case DioExceptionType.badCertificate:
        return RepoFeedError.offline;
      case DioExceptionType.unknown:
        return RepoFeedError.unknown;
    }
  }
  return RepoFeedError.unknown;
}
