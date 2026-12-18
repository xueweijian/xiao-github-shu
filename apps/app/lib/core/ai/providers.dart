// AI 端点 providers：可读写设置态 + 客户端 + provider + 服务层；测试可 override 任意一层。

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import 'config.dart';
import 'copy_service.dart';
import 'cover_provider.dart';
import 'cover_service.dart';
import 'http_client.dart';
import 'llm_client.dart';
import 'openai_image_provider.dart';
import 'pollinations_provider.dart';

const String _settingsStoreKey = 'ai_settings';

/// 设置态控制器：本地存储只存运行时覆盖；对外暴露已合并 dart-define 后的 [AiSettings]。
class AiSettingsController extends Notifier<AiSettings> {
  late final AiDartDefineDefaults _defaults;
  late final AiSettingsResolver _resolver;
  AiEndpointConfig _runtimeLlm = const AiEndpointConfig();
  AiEndpointConfig _runtimeImage = const AiEndpointConfig();
  ImageProviderKind _runtimeProvider = ImageProviderKind.pollinations;

  @override
  AiSettings build() {
    _defaults = AiDartDefineDefaults.fromEnvironment();
    _resolver = const AiSettingsResolver();
    final raw = LocalStore.readJson(_settingsStoreKey);
    if (raw is Map) {
      _runtimeLlm = AiEndpointConfig.fromJson(raw['llm']);
      _runtimeImage = AiEndpointConfig.fromJson(raw['image']);
      final provider = raw['imageProvider'];
      _runtimeProvider = provider == 'openAi' ? ImageProviderKind.openAi : ImageProviderKind.pollinations;
    }
    return _resolve();
  }

  AiSettings _resolve() => _resolver.resolve(
        runtimeLlm: _runtimeLlm,
        runtimeImage: _runtimeImage,
        runtimeProvider: _runtimeProvider,
        defaults: _defaults,
      );

  /// 当前端点来源：运行时 / dart-define / 未配置。
  AiConfigSource sourceOf(AiEndpointKind kind) => kind == AiEndpointKind.llm
      ? _resolver.sourceOf(_runtimeLlm, _defaults.llm)
      : _resolver.sourceOf(_runtimeImage, _defaults.image);

  void saveLlm(AiEndpointConfig config) {
    _runtimeLlm = config;
    _persist();
  }

  void saveImage(AiEndpointConfig config) {
    _runtimeImage = config;
    _persist();
  }

  void saveImageProvider(ImageProviderKind kind) {
    _runtimeProvider = kind;
    _persist();
  }

  void clearLlm() {
    _runtimeLlm = const AiEndpointConfig();
    _persist();
  }

  void clearImage() {
    _runtimeImage = const AiEndpointConfig();
    _persist();
  }

  void _persist() {
    LocalStore.writeJson(_settingsStoreKey, {
      'llm': _runtimeLlm.toJson(),
      'image': _runtimeImage.toJson(),
      'imageProvider': _runtimeProvider.name,
    });
    state = _resolve();
  }
}

/// 可读写的 AI 设置（已合并 dart-define 兜底）。
final aiSettingsProvider = NotifierProvider<AiSettingsController, AiSettings>(AiSettingsController.new);

Dio _defaultDio() => Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ));

/// HTTP 客户端：默认 dio；测试可 override 为 fake（不发真实网络请求）。
final llmHttpClientProvider = Provider<AiHttpClient>((ref) => DioAiHttpClient(_defaultDio()));
final imageHttpClientProvider = Provider<AiHttpClient>((ref) => DioAiHttpClient(_defaultDio()));

/// 封面 URL 探测：默认 dio；测试可 override 为 fake。
final imageHttpProbeProvider = Provider<HttpProbe>((ref) => DioHttpProbe(_defaultDio()));

/// LLM 客户端：默认 dio 实现；测试可 override。
final llmClientProvider = Provider<LlmClient>((ref) => LlmClient(ref.watch(llmHttpClientProvider)));

/// 封面生图 provider：选自备端点且已配置时用 OpenAi；否则回退 Pollinations（免 Key）。
final coverImageProviderProvider = Provider<CoverImageProvider>((ref) {
  final settings = ref.watch(aiSettingsProvider);
  if (settings.imageProvider == ImageProviderKind.openAi && settings.image.isConfigured) {
    return OpenAiImageProvider(settings.image, http: ref.watch(imageHttpClientProvider));
  }
  return PollinationsImageProvider(probe: ref.watch(imageHttpProbeProvider));
});

/// 文案服务：远端优先，失败返回 null，不抛异常。
final aiCopyServiceProvider = Provider<AiCopyService>((ref) => AiCopyService(
      settings: ref.watch(aiSettingsProvider),
      llm: ref.watch(llmClientProvider),
    ));

/// 封面服务：远端优先，失败回退渐变封面，不抛异常。
final coverImageServiceProvider = Provider<CoverImageService>((ref) => CoverImageService(
      provider: ref.watch(coverImageProviderProvider),
    ));
