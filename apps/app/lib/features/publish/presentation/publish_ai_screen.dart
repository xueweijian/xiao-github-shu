import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/ai/providers.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

class _Candidate {
  const _Candidate({required this.title, required this.plain, required this.tags});
  final String title;
  final String plain;
  final List<String> tags;
  String get copyText => '$title\n$plain\n${tags.join(' ')}';
}

const _styles = ['小红书体', '极客硬核', '沙雕整活', '部署型'];

/// AI 种草工坊：调用用户自备 LLM 端点生成；未配置端点时整页空态并引导去设置。
///
/// 不允许本地模板伪装成 AI 结果：`generate` 返回 null（未配置 / 失败 / 空文案）时
/// 只弹失败 toast，不出任何假文案。
class PublishAiScreen extends ConsumerStatefulWidget {
  const PublishAiScreen({super.key});
  @override ConsumerState<PublishAiScreen> createState() => _PublishAiScreenState();
}

class _PublishAiScreenState extends ConsumerState<PublishAiScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();
  String _style = _styles.first;
  bool _loading = false;
  _Candidate? _candidate;

  @override void dispose() { _name.dispose(); _desc.dispose(); _tags.dispose(); super.dispose(); }

  List<String> _parseTags() => _tags.text.split(RegExp('[,，#]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<void> _generate() async {
    if (_loading) return;
    setState(() { _loading = true; _candidate = null; });
    final name = _name.text.trim();
    final res = await ref.read(aiCopyServiceProvider).generate(
          repoName: name.isEmpty ? 'MyRepo' : name,
          description: _desc.text.trim(),
          style: _style,
        );
    if (!mounted) return;
    if (res == null) {
      setState(() => _loading = false);
      // 未配置 / 远端失败 / 空文案：不出任何假文案，仅提示。
      toast(context, 'AI 生成失败，请检查端点设置或稍后重试');
      return;
    }
    // 返回文本按行拆：首行作标题，其余作正文。
    final lines = res.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final title = lines.isEmpty ? 'AI 生成文案' : lines.first;
    final plain = lines.length > 1 ? lines.skip(1).join('\n') : '';
    setState(() { _candidate = _Candidate(title: title, plain: plain, tags: _parseTags()); _loading = false; });
  }

  void _useAsPublish(_Candidate c) {
    final state = ref.read(appStateProvider);
    final repo = ref.read(appStateProvider.notifier).publishRepo(
          owner: state.userLogin, name: _name.text.trim().isEmpty ? 'my-awesome-repo' : _name.text.trim(), titleZh: c.title, summaryZh: c.plain, tags: c.tags, );
    if (!mounted) return;
    toast(context, '文案已用作发布');
    context.push('/repo/${repo.id}');
  }

  @override Widget build(BuildContext context) {
    String? repo;
    try { repo = GoRouterState.of(context).uri.queryParameters['repo']; } catch (_) { repo = null; }
    final aiAvailable = ref.watch(aiCopyServiceProvider).isAvailable;

    // 未配置 LLM：整页空态，不渲染输入框 / 生成按钮 / 任何本地模板结果。
    if (!aiAvailable) {
      return SubPage( title: 'AI 种草工坊', scroll: true,
        padding: EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), body: EmptyState(
        emoji: '🤖', title: 'AI 种草工坊未启用',
        description: '在设置里填入你自己的 OpenAI 兼容端点（Base URL / API Key / Model）后，这里才会出现 AI 文案生成',
        action: PrimaryButton(label: '去配置 AI 端点', onTap: () => context.push('/settings')),
      ), );
    }

    return SubPage( title: 'AI 种草工坊', scroll: true,
      padding: EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), body: col([
      if (repo != null && repo.isNotEmpty) TagPill(label: '🔗 $repo', fontSize: 10), card([
        _field(_name, '项目名，如 my-awesome-cli'), vgap(AppSpacing.sm), _field(_desc, '一句话英文 / 中文描述：解决了什么痛点', maxLines: 2), vgap(AppSpacing.sm), _field(_tags, '标签，逗号分隔'), vgap(AppSpacing.md),
        ChipRow<String>(values: _styles, selected: _style, label: (s) => s, onChanged: (v) => setState(() => _style = v)), vgap(AppSpacing.md),
        PrimaryButton(label: '一键生成种草文案', emoji: '✨', loading: _loading, onTap: _generate), ]),
      if (_candidate != null) ...[ vgap(AppSpacing.sm),
        _CandidateCard(candidate: _candidate!, onCopy: () async { await Clipboard.setData(ClipboardData(text: _candidate!.copyText)); if (!context.mounted) return; toast(context, '已复制到剪贴板'); }, onUse: () => _useAsPublish(_candidate!)),
      ],
    ]), );
  }

  Widget _field(TextEditingController c, String hint, {int maxLines = 1}) => TextField( controller: c, maxLines: maxLines,
        decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)), filled: true, fillColor: AppColors.surface, hintStyle: const TextStyle(color: AppColors.inkTertiary)),
      );
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.candidate, required this.onCopy, required this.onUse});
  final _Candidate candidate;
  final VoidCallback onCopy;
  final VoidCallback onUse;
  @override Widget build(BuildContext context) => card([ t(candidate.title, AppTextStyles.title, max: 2), if (candidate.plain.isNotEmpty) ...[vgap(AppSpacing.sm), t(candidate.plain, AppTextStyles.small, max: 6)],
        if (candidate.tags.isNotEmpty) ...[vgap(AppSpacing.sm), Wrap(spacing: 4, runSpacing: 4, children: [for (final tag in candidate.tags) TagPill(label: tag, fontSize: 10)])], vgap(AppSpacing.md),
        row([Pill(label: '复制', icon: Icons.copy_rounded, onTap: onCopy), const Spacer(), PrimaryButton(label: '用作发布', expand: false, height: 42, onTap: onUse)]), ]);
}
