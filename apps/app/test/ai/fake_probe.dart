// 测试用 fake URL 探测：记录 URL，按预设状态码 / 失败抛出类型化失败；不发真实网络请求。

import 'package:gituncle/core/ai/http_client.dart';

class FakeProbe implements HttpProbe {
  FakeProbe({this.status = 200, this.retryAfter, this.failure});

  int status;
  String? retryAfter;
  Object? failure;
  String? lastUrl;

  @override
  Future<void> probe(String url, {Duration timeout = const Duration(seconds: 30)}) async {
    lastUrl = url;
    if (failure != null) throw failure!;
    if (status == 402 || status == 429) {
      throw AiFailure(
        kind: AiFailureKind.rateLimit,
        message: '触发免费档限频（约 45 秒 1 张），请 ${retryAfter ?? '约 45 秒'} 后再试',
      );
    }
    if (status == 401 || status == 403) {
      throw AiFailure(kind: AiFailureKind.auth, message: '鉴权失败（HTTP $status），请检查 API Key');
    }
    if (status >= 500) {
      throw AiFailure(kind: AiFailureKind.server, message: '服务端错误（HTTP $status）');
    }
  }
}
