// GitHub 网络配置：API 镜像源 + 代理。两级来源：运行时设置（LocalStore）>
// `--dart-define=GITHUB_API_BASE_URL` > 官方默认。纯模型 + 纯函数解析，不碰 Provider。
import 'dart:io';

const String kDefaultGithubApiBaseUrl = 'https://api.github.com';

/// GitHub 网络配置（已解析 / 归一化后）。
class GithubNetworkConfig {
  const GithubNetworkConfig({required this.apiBaseUrl, this.proxy});

  /// 归一化后的 API 根地址（无尾部斜杠，scheme 为 http/https）。
  final String apiBaseUrl;

  /// 手动代理 `host:port`；为 null 时走环境变量代理。
  final String? proxy;

  factory GithubNetworkConfig.resolve({
    String? runtimeBaseUrl,
    String? runtimeProxy,
    String? dartDefineBaseUrl,
  }) {
    var base = (runtimeBaseUrl ?? '').trim();
    if (base.isEmpty) base = (dartDefineBaseUrl ?? '').trim();
    if (base.isEmpty) base = kDefaultGithubApiBaseUrl;
    base = _normalizeBaseUrl(base);

    final manualProxy = (runtimeProxy ?? '').trim();
    final proxy = manualProxy.isNotEmpty ? manualProxy : _envProxy();
    return GithubNetworkConfig(apiBaseUrl: base, proxy: proxy);
  }

  /// 去尾部斜杠；非法 scheme / 空值回退默认。
  static String _normalizeBaseUrl(String raw) {
    var base = raw.trim();
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    if (!base.startsWith('http://') && !base.startsWith('https://')) {
      return kDefaultGithubApiBaseUrl;
    }
    return base;
  }

  /// 读取 `https_proxy` / `http_proxy` 环境变量；空则返回 null。
  static String? _envProxy() {
    final env = Platform.environment;
    final proxy = env['https_proxy'] ?? env['HTTPS_PROXY'] ?? env['http_proxy'] ?? env['HTTP_PROXY'];
    if (proxy == null || proxy.isEmpty) return null;
    return proxy;
  }
}
