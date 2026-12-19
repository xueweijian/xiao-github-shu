// AI 端点设置页：LLM 文案端点（Base URL / API Key / Model）+ 生图来源切换
// （Pollinations 默认免 Key / 自备 OpenAI 兼容端点）。支持测试连接、保存、清除；密钥仅存本机。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/ai/config.dart';
import '../../../core/ai/cover_provider.dart';
import '../../../core/ai/http_client.dart';
import '../../../core/ai/llm_client.dart';
import '../../../core/ai/providers.dart';
import '../../../core/api/github_network_config.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

String _sourceLabel(AiConfigSource source) => switch (source) {
      AiConfigSource.runtime => '运行时设置',
      AiConfigSource.dartDefine => 'dart-define 编译期',
      AiConfigSource.unconfigured => '未配置',
    };

TagTone _sourceTone(AiConfigSource source) => switch (source) {
      AiConfigSource.runtime => TagTone.brand,
      AiConfigSource.dartDefine => TagTone.info,
      AiConfigSource.unconfigured => TagTone.neutral,
    };

/// AI 端点设置页（路由 `/settings`）。
class AiEndpointsSettingsScreen extends ConsumerStatefulWidget {
  const AiEndpointsSettingsScreen({super.key});

  @override
  ConsumerState<AiEndpointsSettingsScreen> createState() => _AiEndpointsSettingsScreenState();
}

class _AiEndpointsSettingsScreenState extends ConsumerState<AiEndpointsSettingsScreen> {
  late final TextEditingController _llmUrl;
  late final TextEditingController _llmKey;
  late final TextEditingController _llmModel;
  late final TextEditingController _imageUrl;
  late final TextEditingController _imageKey;
  late final TextEditingController _imageModel;
  late final TextEditingController _githubUrl;
  late final TextEditingController _githubProxy;
  late final TextEditingController _accountLogin;
  late final TextEditingController _accountPat;

  ImageProviderKind _imageProvider = ImageProviderKind.pollinations;
  bool _obscureLlmKey = true;
  bool _obscureImageKey = true;
  bool _obscurePat = true;
  bool _testingLlm = false;
  bool _testingImage = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(aiSettingsProvider);
    _llmUrl = TextEditingController(text: settings.llm.baseUrl);
    _llmKey = TextEditingController(text: settings.llm.apiKey);
    _llmModel = TextEditingController(text: settings.llm.model);
    _imageUrl = TextEditingController(text: settings.image.baseUrl);
    _imageKey = TextEditingController(text: settings.image.apiKey);
    _imageModel = TextEditingController(text: settings.image.model);
    _imageProvider = settings.imageProvider;
    final github = ref.read(githubNetworkConfigProvider);
    _githubUrl = TextEditingController(text: github.apiBaseUrl == kDefaultGithubApiBaseUrl ? '' : github.apiBaseUrl);
    _githubProxy = TextEditingController(text: github.proxy ?? '');
    final account = ref.read(appStateProvider);
    _accountLogin = TextEditingController(text: account.userLogin);
    _accountPat = TextEditingController(text: account.githubPat);
  }

  @override
  void dispose() {
    _llmUrl.dispose();
    _llmKey.dispose();
    _llmModel.dispose();
    _imageUrl.dispose();
    _imageKey.dispose();
    _imageModel.dispose();
    _githubUrl.dispose();
    _githubProxy.dispose();
    _accountLogin.dispose();
    _accountPat.dispose();
    super.dispose();
  }

  AiEndpointConfig _llmConfig() => AiEndpointConfig(
        baseUrl: _llmUrl.text.trim(),
        apiKey: _llmKey.text.trim(),
        model: _llmModel.text.trim(),
      );

  AiEndpointConfig _imageConfig() => AiEndpointConfig(
        baseUrl: _imageUrl.text.trim(),
        apiKey: _imageKey.text.trim(),
        model: _imageModel.text.trim(),
      );

  void _saveLlm() {
    ref.read(aiSettingsProvider.notifier).saveLlm(_llmConfig());
    if (!mounted) return;
    toast(context, 'LLM 端点已保存到本机');
  }

  void _saveImage() {
    ref.read(aiSettingsProvider.notifier).saveImage(_imageConfig());
    if (!mounted) return;
    toast(context, '自备生图端点已保存到本机');
  }

  void _selectProvider(ImageProviderKind kind) {
    ref.read(aiSettingsProvider.notifier).saveImageProvider(kind);
    setState(() => _imageProvider = kind);
  }

  void _clearLlm() {
    ref.read(aiSettingsProvider.notifier).clearLlm();
    final settings = ref.read(aiSettingsProvider);
    _llmUrl.text = settings.llm.baseUrl;
    _llmKey.text = settings.llm.apiKey;
    _llmModel.text = settings.llm.model;
    if (!mounted) return;
    toast(context, '已清除 LLM 运行时配置');
  }

  void _clearImage() {
    ref.read(aiSettingsProvider.notifier).clearImage();
    final settings = ref.read(aiSettingsProvider);
    _imageUrl.text = settings.image.baseUrl;
    _imageKey.text = settings.image.apiKey;
    _imageModel.text = settings.image.model;
    if (!mounted) return;
    toast(context, '已清除自备生图端点配置');
  }

  void _saveGithub() {
    ref.read(githubNetworkConfigProvider.notifier).save(
          baseUrl: _githubUrl.text,
          proxy: _githubProxy.text,
        );
    if (!mounted) return;
    toast(context, 'GitHub 数据源配置已保存到本机');
  }

  void _clearGithub() {
    ref.read(githubNetworkConfigProvider.notifier).clear();
    final github = ref.read(githubNetworkConfigProvider);
    _githubUrl.text = github.apiBaseUrl == kDefaultGithubApiBaseUrl ? '' : github.apiBaseUrl;
    _githubProxy.text = github.proxy ?? '';
    if (!mounted) return;
    toast(context, '已清除 GitHub 运行时配置');
  }

  bool _isValidPat(String pat) => pat.startsWith('ghp_') || pat.startsWith('github_pat_');

  void _saveAccount() {
    final pat = _accountPat.text.trim();
    final login = _accountLogin.text.trim();
    if (pat.isEmpty || !_isValidPat(pat)) {
      toast(context, '无效的 Personal Access Token（需 ghp_ / github_pat_ 前缀）');
      return;
    }
    ref.read(appStateProvider.notifier).loginWithPat(login: login.isEmpty ? 'github-user' : login, pat: pat);
    if (!mounted) return;
    toast(context, '已绑定 GitHub（密钥仅存本机）');
  }

  void _logoutAccount() {
    ref.read(appStateProvider.notifier).logoutGithub();
    _accountLogin.clear();
    _accountPat.clear();
    if (!mounted) return;
    toast(context, '已退出登录');
  }

  Future<void> _testLlm() async {
    if (_testingLlm) return;
    final settings = ref.read(aiSettingsProvider);
    if (!settings.llm.isConfigured) {
      toast(context, '未配置 LLM 端点，AI 文案与 AI 伴读入口会隐藏');
      return;
    }
    setState(() => _testingLlm = true);
    try {
      await ref.read(llmClientProvider).chat(
            config: settings.llm,
            messages: [const LlmChatMessage(role: 'user', content: 'ping')],
          );
      if (!mounted) return;
      toast(context, 'LLM 连接成功');
    } on AiFailure catch (e) {
      if (!mounted) return;
      toast(context, '连接失败：${e.message}');
    } catch (_) {
      if (!mounted) return;
      toast(context, '连接失败：未知错误');
    } finally {
      if (mounted) setState(() => _testingLlm = false);
    }
  }

  Future<void> _testImage() async {
    if (_testingImage) return;
    final CoverImageProvider provider = ref.read(coverImageProviderProvider);
    if (!provider.isAvailable) {
      toast(context, '未配置自备端点，将回退 Pollinations');
      return;
    }
    setState(() => _testingImage = true);
    try {
      final res = await provider.generate(prompt: '测试封面', width: 768, height: 768);
      if (!mounted) return;
      toast(context, res.isRemote ? '生图连接成功' : '未生成图片，已回退渐变封面');
    } on AiFailure catch (e) {
      if (!mounted) return;
      toast(context, '连接失败：${e.message}');
    } catch (_) {
      if (!mounted) return;
      toast(context, '连接失败：未知错误');
    } finally {
      if (mounted) setState(() => _testingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(aiSettingsProvider.notifier);
    final useOpenAi = _imageProvider == ImageProviderKind.openAi;
    final account = ref.watch(appStateProvider);
    return SubPage(
      title: 'AI 端点设置',
      scroll: true,
      body: col([
        _accountCard(account),
        vgap(AppSpacing.md),
        card([
          row([
            const Text('🔒', style: TextStyle(fontSize: 16)),
            hgap(6),
            et('密钥仅保存在本机，不会上传服务器，也不会写入日志；清除后即失效。', AppTextStyles.small),
          ]),
        ]),
        vgap(AppSpacing.md),
        _llmCard(notifier),
        vgap(AppSpacing.md),
        _imageCard(notifier, useOpenAi: useOpenAi),
        vgap(AppSpacing.md),
        _githubCard(),
      ]),
    );
  }

  Widget _accountCard(AppState account) {
    final logged = account.isLoggedIn;
    return card([
      row([
        et('GitHub 账号', AppTextStyles.h3),
        TagPill(label: logged ? '@${account.userLogin}' : '未登录', tone: logged ? TagTone.success : TagTone.neutral, fontSize: 10),
      ]),
      vgap(AppSpacing.sm),
      hint('密钥仅保存在本机，不上传服务器，也不会写入日志；退出登录后即从本机清除。'),
      vgap(AppSpacing.sm),
      _field(_accountLogin, 'GitHub 用户名，如 octocat'),
      vgap(AppSpacing.sm),
      TextField(
        controller: _accountPat,
        obscureText: _obscurePat,
        decoration: InputDecoration(
          hintText: 'github_pat_xxx 或 ghp_xxx',
          border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)),
          filled: true,
          fillColor: AppColors.surface,
          hintStyle: const TextStyle(color: AppColors.inkTertiary),
          suffixIcon: IconButton(
            icon: Icon(_obscurePat ? Icons.visibility_rounded : Icons.visibility_off_rounded, size: 20),
            onPressed: () => setState(() => _obscurePat = !_obscurePat),
          ),
        ),
      ),
      vgap(AppSpacing.md),
      row([
        Expanded(child: PrimaryButton(label: '保存并绑定', icon: Icons.link_rounded, onTap: _saveAccount, height: 42, expand: false)),
        if (logged) ...[
          hgap(AppSpacing.sm),
          Pill(label: '退出登录', icon: Icons.logout_rounded, onTap: _logoutAccount),
        ],
      ]),
    ]);
  }

  Widget _githubCard() {
    return card([
      row([
        et('GitHub 数据源', AppTextStyles.h3),
        const TagPill(label: '镜像 / 代理', tone: TagTone.info, fontSize: 10),
      ]),
      vgap(AppSpacing.sm),
      hint('地址留空走官方默认；代理 host:port，留空读环境变量（Android 系统代理本版本不自动读取）。'),
      vgap(AppSpacing.sm),
      Row(children: [
        Expanded(flex: 3, child: _field(_githubUrl, 'API 地址，如 https://api.github.com')),
        hgap(AppSpacing.sm),
        Expanded(flex: 2, child: _field(_githubProxy, '代理 host:port（可选）')),
      ]),
      vgap(AppSpacing.sm),
      row([
        const Spacer(),
        Pill(label: '保存 GitHub', icon: Icons.save_rounded, onTap: _saveGithub),
        hgap(AppSpacing.sm),
        Pill(label: '清除 GitHub', icon: Icons.delete_outline_rounded, onTap: _clearGithub),
      ]),
    ]);
  }

  Widget _llmCard(AiSettingsController notifier) {
    return card([
      row([
        et('LLM 文案端点', AppTextStyles.h3),
        TagPill(label: _sourceLabel(notifier.sourceOf(AiEndpointKind.llm)),
            tone: _sourceTone(notifier.sourceOf(AiEndpointKind.llm)), fontSize: 10),
      ]),
      vgap(AppSpacing.sm),
      hint('未配置时，AI 文案与 AI 伴读入口会隐藏。'),
      vgap(AppSpacing.sm),
      _field(_llmUrl, 'Base URL，如 https://api.example.com/v1'),
      vgap(AppSpacing.sm),
      _keyField(_llmKey, obscure: _obscureLlmKey, onToggle: () => setState(() => _obscureLlmKey = !_obscureLlmKey)),
      vgap(AppSpacing.sm),
      _field(_llmModel, 'Model，如 gpt-4o-mini'),
      vgap(AppSpacing.md),
      row([
        Expanded(
          child: PrimaryButton(label: '测试连接', emoji: '🔌', loading: _testingLlm, onTap: _testLlm, height: 42, expand: false),
        ),
        hgap(AppSpacing.sm),
        Pill(label: '保存', icon: Icons.save_rounded, onTap: _saveLlm),
        hgap(AppSpacing.sm),
        Pill(label: '清除', icon: Icons.delete_outline_rounded, onTap: _clearLlm),
      ]),
    ]);
  }

  Widget _imageCard(AiSettingsController notifier, {required bool useOpenAi}) {
    final imageSource = notifier.sourceOf(AiEndpointKind.image);
    return card([
      row([
        et('生图封面端点', AppTextStyles.h3),
        TagPill(
          label: useOpenAi ? '自备端点' : 'Pollinations 免 Key',
          tone: useOpenAi ? _sourceTone(imageSource) : TagTone.success,
          fontSize: 10,
        ),
      ]),
      vgap(AppSpacing.sm),
      ChipRow<String>(
        values: const ['pollinations', 'openAi'],
        selected: useOpenAi ? 'openAi' : 'pollinations',
        label: (v) => v == 'openAi' ? '自备端点（OpenAI 兼容）' : 'Pollinations（免 Key）',
        onChanged: (v) => _selectProvider(v == 'openAi' ? ImageProviderKind.openAi : ImageProviderKind.pollinations),
      ),
      vgap(AppSpacing.sm),
      if (useOpenAi) ...[
        hint('未配置自备端点时将回退 Pollinations。'),
        vgap(AppSpacing.sm),
        _field(_imageUrl, 'Base URL，如 https://api.example.com/v1'),
        vgap(AppSpacing.sm),
        _keyField(_imageKey, obscure: _obscureImageKey, onToggle: () => setState(() => _obscureImageKey = !_obscureImageKey)),
        vgap(AppSpacing.sm),
        _field(_imageModel, 'Model，如 dall-e-3 / sd-x'),
        vgap(AppSpacing.md),
        row([
          Expanded(
            child: PrimaryButton(label: '测试连接', emoji: '🔌', loading: _testingImage, onTap: _testImage, height: 42, expand: false),
          ),
          hgap(AppSpacing.sm),
          Pill(label: '保存', icon: Icons.save_rounded, onTap: _saveImage),
          hgap(AppSpacing.sm),
          Pill(label: '清除', icon: Icons.delete_outline_rounded, onTap: _clearImage),
        ]),
      ] else ...[
        hint('使用 Pollinations 免费档：免 Key、按 IP 限频（约 45 秒 1 张），带小水印，面积上限 768×768。'),
        vgap(AppSpacing.md),
        row([
          Expanded(
            child: PrimaryButton(label: '测试连接', emoji: '🔌', loading: _testingImage, onTap: _testImage, height: 42, expand: false),
          ),
        ]),
      ],
    ]);
  }

  Widget _field(TextEditingController c, String hint) => TextField(
        controller: c,
        decoration: InputDecoration(
          hintText: hint,
          border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)),
          filled: true,
          fillColor: AppColors.surface,
          hintStyle: const TextStyle(color: AppColors.inkTertiary),
        ),
      );

  Widget _keyField(TextEditingController c, {required bool obscure, required VoidCallback onToggle}) => TextField(
        controller: c,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: 'API Key（可留空，本地无鉴权端点）',
          border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)),
          filled: true,
          fillColor: AppColors.surface,
          hintStyle: const TextStyle(color: AppColors.inkTertiary),
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded, size: 20),
            onPressed: onToggle,
          ),
        ),
      );
}
