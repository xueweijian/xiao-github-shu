// 测试用 fake HTTP 客户端：记录请求参数，按预设返回响应或抛出失败；不发真实网络请求。

import 'package:gituncle/core/ai/http_client.dart';

class FakeAiHttpClient implements AiHttpClient {
  FakeAiHttpClient({this.response, this.failure});

  Map<String, Object?>? response;
  Object? failure;

  int callCount = 0;
  String? lastPath;
  Map<String, Object?>? lastBody;
  String? lastApiKey;
  String? lastBaseUrl;

  @override
  Future<Map<String, Object?>> postJson({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    String? apiKey,
    required Duration timeout,
  }) async {
    callCount++;
    lastBaseUrl = baseUrl;
    lastPath = path;
    lastBody = body;
    lastApiKey = apiKey;
    if (failure != null) throw failure!;
    return response!;
  }
}
