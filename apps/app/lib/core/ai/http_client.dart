// 注入式 HTTP 抽象：默认 dio 实现；测试可替换为 fake，不发真实网络请求。
// 所有非 2xx / 超时 / 解析失败统一转成类型化 [AiFailure]，错误信息不含密钥原文。

import 'dart:convert';

import 'package:dio/dio.dart';

/// 类型化失败类别。
enum AiFailureKind { auth, client, server, timeout, network, rateLimit, parse, unknown }

/// 类型化失败；[message] 经过脱敏，绝不包含密钥原文。
class AiFailure implements Exception {
  AiFailure({required this.kind, required this.message});

  final AiFailureKind kind;
  final String message;

  @override
  String toString() => 'AiFailure(kind: $kind, message: $message)';
}

/// 把错误信息里可能夹带的 `Bearer xxx` 抹掉。
String _scrub(String raw) => raw.replaceAll(RegExp(r'Bearer\s+\S+'), 'Bearer ***');

/// 规范化 Base URL：去掉末尾所有 `/`，path 以 `/` 开头拼接。
String normalizeBaseUrl(String url) {
  var u = url.trim();
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}

AiFailure mapDioFailure(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return AiFailure(kind: AiFailureKind.timeout, message: '请求超时（30s 内未响应）');
    case DioExceptionType.badResponse:
      final status = e.response?.statusCode ?? 0;
      if (status == 401 || status == 403) {
        return AiFailure(kind: AiFailureKind.auth, message: '鉴权失败（HTTP $status），请检查 API Key');
      }
      if (status == 402 || status == 429) {
        final retryAfter = e.response?.headers.value('retry-after');
        return AiFailure(
          kind: AiFailureKind.rateLimit,
          message: '触发免费档限频（约 45 秒 1 张），请 ${retryAfter ?? '约 45 秒'} 后再试',
        );
      }
      if (status >= 500) {
        return AiFailure(kind: AiFailureKind.server, message: '服务端错误（HTTP $status）');
      }
      return AiFailure(kind: AiFailureKind.client, message: '请求被拒绝（HTTP $status）');
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return AiFailure(kind: AiFailureKind.network, message: '网络连接失败');
    case DioExceptionType.cancel:
      return AiFailure(kind: AiFailureKind.network, message: '请求已取消');
    case DioExceptionType.unknown:
      return AiFailure(kind: AiFailureKind.network, message: '网络未知错误');
  }
}

/// HTTP 客户端契约：POST JSON，返回解码后的对象 Map。
abstract class AiHttpClient {
  Future<Map<String, Object?>> postJson({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    String? apiKey,
    required Duration timeout,
  });
}

class DioAiHttpClient implements AiHttpClient {
  DioAiHttpClient([Dio? dio]) : _dio = dio ?? Dio();

  final Dio _dio;

  @override
  Future<Map<String, Object?>> postJson({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    String? apiKey,
    required Duration timeout,
  }) async {
    final url = '${normalizeBaseUrl(baseUrl)}$path';
    final headers = <String, String>{'Content-Type': 'application/json'};
    final key = (apiKey ?? '').trim();
    // API Key 仅在非空时携带；本地无鉴权端点可留空。
    if (key.isNotEmpty) headers['Authorization'] = 'Bearer $key';

    try {
      final res = await _dio.post(
        url,
        data: jsonEncode(body),
        options: Options(
          headers: headers,
          sendTimeout: timeout,
          receiveTimeout: timeout,
          responseType: ResponseType.json,
        ),
      );
      return _decode(res.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } on AiFailure {
      rethrow;
    } catch (e) {
      throw AiFailure(kind: AiFailureKind.unknown, message: '请求失败：${_scrub(e.toString())}');
    }
  }

  Map<String, Object?> _decode(Object? data) {
    Object? decoded = data;
    if (data is String) {
      try {
        decoded = jsonDecode(data);
      } on FormatException {
        throw AiFailure(kind: AiFailureKind.parse, message: '响应不是合法 JSON');
      }
    }
    if (decoded is! Map<String, Object?>) {
      throw AiFailure(kind: AiFailureKind.parse, message: '响应结构不是对象');
    }
    return decoded;
  }
}

/// URL 可达性探测契约：不下载图片字节，只判断端点是否可用。
abstract class HttpProbe {
  Future<void> probe(String url, {Duration timeout});
}

class DioHttpProbe implements HttpProbe {
  DioHttpProbe([Dio? dio]) : _dio = dio ?? Dio();

  final Dio _dio;

  @override
  Future<void> probe(String url, {Duration timeout = const Duration(seconds: 30)}) async {
    try {
      final res = await _dio.head(
        url,
        options: Options(sendTimeout: timeout, receiveTimeout: timeout, responseType: ResponseType.plain),
      );
      final status = res.statusCode ?? 200;
      if (status == 402 || status == 429) {
        final retryAfter = res.headers.value('retry-after');
        throw AiFailure(
          kind: AiFailureKind.rateLimit,
          message: '触发免费档限频（约 45 秒 1 张），请 ${retryAfter ?? '约 45 秒'} 后再试',
        );
      }
      if (status >= 500) {
        throw AiFailure(kind: AiFailureKind.server, message: '服务端错误（HTTP $status）');
      }
      if (status >= 400) {
        throw AiFailure(kind: AiFailureKind.client, message: '请求被拒绝（HTTP $status）');
      }
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } on AiFailure {
      rethrow;
    } catch (e) {
      throw AiFailure(kind: AiFailureKind.unknown, message: '探测失败：${_scrub(e.toString())}');
    }
  }
}
