// AI 端点配置模型：两级来源（运行时设置页 > dart-define 编译期 > 未配置）。
// 配置只存本机（shared_preferences），密钥仅在请求头使用，toString / 日志 / 错误信息一律掩码。

/// 端点配置来源。
enum AiConfigSource { runtime, dartDefine, unconfigured }

/// 端点类型。
enum AiEndpointKind { llm, image }

/// 生图来源：Pollinations（默认，免 Key）/ 自备 OpenAI 兼容端点。
enum ImageProviderKind { pollinations, openAi }

/// 单个端点配置（OpenAI 兼容：Base URL / API Key / Model）。
class AiEndpointConfig {
  const AiEndpointConfig({this.baseUrl = '', this.apiKey = '', this.model = ''});

  final String baseUrl;
  final String apiKey;
  final String model;

  /// 已配置判定：Base URL 与 Model 非空；API Key 可为空（本地无鉴权端点）。
  bool get isConfigured => baseUrl.trim().isNotEmpty && model.trim().isNotEmpty;

  bool get hasAnyField =>
      baseUrl.trim().isNotEmpty || apiKey.trim().isNotEmpty || model.trim().isNotEmpty;

  /// 掩码后的密钥：只保留前 4 位，永不输出完整值。
  String get maskedApiKey {
    final k = apiKey.trim();
    if (k.isEmpty) return '';
    final head = k.length > 4 ? k.substring(0, 4) : k;
    return '$head***';
  }

  factory AiEndpointConfig.fromJson(Object? json) {
    if (json is! Map) return const AiEndpointConfig();
    return AiEndpointConfig(
      baseUrl: '${json['baseUrl'] ?? ''}',
      apiKey: '${json['apiKey'] ?? ''}',
      model: '${json['model'] ?? ''}',
    );
  }

  Map<String, String> toJson() => {'baseUrl': baseUrl, 'apiKey': apiKey, 'model': model};

  AiEndpointConfig copyWith({String? baseUrl, String? apiKey, String? model}) =>
      AiEndpointConfig(
        baseUrl: baseUrl ?? this.baseUrl,
        apiKey: apiKey ?? this.apiKey,
        model: model ?? this.model,
      );

  @override
  String toString() => 'AiEndpointConfig(baseUrl: $baseUrl, apiKey: $maskedApiKey, model: $model)';
}

/// 全量 AI 设置：LLM 文案端点 + 生图封面端点（含生图来源选择）。
class AiSettings {
  const AiSettings({
    this.llm = const AiEndpointConfig(),
    this.image = const AiEndpointConfig(),
    this.imageProvider = ImageProviderKind.pollinations,
  });

  final AiEndpointConfig llm;
  final AiEndpointConfig image;
  final ImageProviderKind imageProvider;

  factory AiSettings.fromJson(Object? json) {
    if (json is! Map) return const AiSettings();
    final provider = json['imageProvider'];
    return AiSettings(
      llm: AiEndpointConfig.fromJson(json['llm']),
      image: AiEndpointConfig.fromJson(json['image']),
      imageProvider: provider == 'openAi' ? ImageProviderKind.openAi : ImageProviderKind.pollinations,
    );
  }

  Map<String, Object?> toJson() => {
        'llm': llm.toJson(),
        'image': image.toJson(),
        'imageProvider': imageProvider.name,
      };

  AiSettings copyWith({
    AiEndpointConfig? llm,
    AiEndpointConfig? image,
    ImageProviderKind? imageProvider,
  }) =>
      AiSettings(
        llm: llm ?? this.llm,
        image: image ?? this.image,
        imageProvider: imageProvider ?? this.imageProvider,
      );
}

/// dart-define 编译期默认值；可在测试中显式传入，不依赖编译期常量。
class AiDartDefineDefaults {
  const AiDartDefineDefaults({
    this.llm = const AiEndpointConfig(),
    this.image = const AiEndpointConfig(),
  });

  final AiEndpointConfig llm;
  final AiEndpointConfig image;

  /// 读取 `--dart-define` 注入的编译期配置。
  factory AiDartDefineDefaults.fromEnvironment() => const AiDartDefineDefaults(
        llm: AiEndpointConfig(
          baseUrl: String.fromEnvironment('AI_LLM_BASE_URL'),
          apiKey: String.fromEnvironment('AI_LLM_API_KEY'),
          model: String.fromEnvironment('AI_LLM_MODEL'),
        ),
        image: AiEndpointConfig(
          baseUrl: String.fromEnvironment('AI_IMAGE_BASE_URL'),
          apiKey: String.fromEnvironment('AI_IMAGE_API_KEY'),
          model: String.fromEnvironment('AI_IMAGE_MODEL'),
        ),
      );
}

/// 配置合并与来源判定：运行时 > dart-define > 未配置。
class AiSettingsResolver {
  const AiSettingsResolver();

  AiSettings resolve({
    required AiEndpointConfig runtimeLlm,
    required AiEndpointConfig runtimeImage,
    required ImageProviderKind runtimeProvider,
    required AiDartDefineDefaults defaults,
  }) =>
      AiSettings(
        llm: _merge(runtimeLlm, defaults.llm),
        image: _merge(runtimeImage, defaults.image),
        imageProvider: runtimeProvider,
      );

  AiEndpointConfig _merge(AiEndpointConfig runtime, AiEndpointConfig dart) => AiEndpointConfig(
        baseUrl: runtime.baseUrl.trim().isNotEmpty ? runtime.baseUrl.trim() : dart.baseUrl,
        apiKey: runtime.apiKey.trim().isNotEmpty ? runtime.apiKey : dart.apiKey,
        model: runtime.model.trim().isNotEmpty ? runtime.model.trim() : dart.model,
      );

  /// 单端点来源：运行时存过任意字段 → runtime；否则 dart-define 凑齐 baseUrl+model → dartDefine；否则未配置。
  AiConfigSource sourceOf(AiEndpointConfig runtime, AiEndpointConfig dart) {
    if (runtime.hasAnyField) return AiConfigSource.runtime;
    if (dart.baseUrl.trim().isNotEmpty && dart.model.trim().isNotEmpty) {
      return AiConfigSource.dartDefine;
    }
    return AiConfigSource.unconfigured;
  }
}
