import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/github.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/ai/providers.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';
// AI 伴读源码：文件切换 + 一句话总结 + 逐段人话解释 + 坑点 + 提问入口。
// 「AI 一句话总结」「叔帮你看看这段代码」是本地静态解释（非模型生成）；
// 底部 AI 提问栏仅在配置了 LLM 端点时渲染，未配置时该入口整体不存在。
class CodeReaderScreen extends ConsumerStatefulWidget {
  const CodeReaderScreen({super.key, required this.repoId});
  final String repoId;
  @override ConsumerState<CodeReaderScreen> createState() => _CodeReaderScreenState();
}

class _CodeReaderScreenState extends ConsumerState<CodeReaderScreen> {
  int _fileIndex = 0;
  int? _activeExplanation;
  String? _aiAnswer;
  bool _asking = false;
  late final TextEditingController _questionController;
  final Map<int, GlobalKey> _lineKeys = {};

  @override void initState() { super.initState(); _questionController = TextEditingController(); }
  @override void dispose() { _questionController.dispose(); super.dispose(); }

  void _jumpToLine(int line) {
    final ctx = _lineKeys[line]?.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 200), alignment: 0.25);
  }

  /// 调用户自备 LLM 端点伴读代码；未配置 / 失败返回 null → toast，不出假回答。
  Future<void> _askAi() async {
    final q = _questionController.text.trim();
    if (q.isEmpty || _asking) return;
    final files = ref.read(codeFilesProvider(widget.repoId));
    final file = files[_fileIndex.clamp(0, files.length - 1)];
    final snippet = file.code.split('\n').take(20).join('\n');
    final repo = ref.read(repoProvider(widget.repoId));
    final repoTitle = repo?.titleZh ?? file.path;
    setState(() { _asking = true; _aiAnswer = null; });
    final res = await ref.read(aiCopyServiceProvider).generate(
          repoName: repoTitle,
          description: '$q\n$snippet',
          style: '代码伴读',
        );
    if (!mounted) return;
    if (res == null) {
      toast(context, 'AI 回答失败，请检查端点设置');
    } else {
      _aiAnswer = res.text;
      _questionController.clear();
    }
    setState(() => _asking = false);
  }

  @override Widget build(BuildContext context) {
    final files = ref.watch(codeFilesProvider(widget.repoId));
    if (files.isEmpty) {
      return Scaffold(body: GradientBackground(child: SafeArea(child: Column(children: [ const AppTopBar(title: 'AI 伴读源码'),
        const Expanded(child: EmptyState(emoji: '📄', title: '暂无代码文件', description: '这个仓库还没有可供伴读的源码示例。')), ]))));
    }
    final repo = ref.watch(repoProvider(widget.repoId));
    // 未配置 LLM：底部「AI 伴读」提问栏整体不渲染（入口不存在）。
    final aiAvailable = ref.watch(aiCopyServiceProvider).isAvailable;
    final file = files[_fileIndex.clamp(0, files.length - 1)];
    final lines = file.code.split('\n');
    final firstPlain = file.explanations.isEmpty ? null : file.explanations.first.plainText;
    final oneLiner = repo == null ? (firstPlain ?? file.summary) : '「${repo.titleZh}」${firstPlain ?? repo.summaryZh}';

    return Scaffold(body: GradientBackground(child: SafeArea(child: Column(children: [ AppTopBar(title: file.path), SizedBox(height: 48, child: ListView.separated( scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page), itemCount: files.length, separatorBuilder: (_, _) => hgap(),
        itemBuilder: (context, i) => Pill(label: files[i].path, selected: i == _fileIndex, onTap: () => setState(() {
          _fileIndex = i; _activeExplanation = null;
        })), )), Expanded(child: ListView( padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), children: [
          card([row([Text('🤖', style: AppTextStyles.h3), hgap(AppSpacing.xs), et('AI 一句话总结', AppTextStyles.h3)]), vgap(), t(oneLiner, AppTextStyles.body, max: 3)]), vgap(AppSpacing.md),
          GlassCard(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm), child: col([
            Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: t(file.summary, AppTextStyles.small, max: 2)), vgap(), for (var i = 0; i < lines.length; i++)
              _CodeLine(key: _lineKeys.putIfAbsent(i + 1, () => GlobalKey()), lineNumber: i + 1, code: lines[i], language: file.language), ])), vgap(AppSpacing.md),
          SectionHeader(title: '✨ 叔帮你看看这段代码', subtitle: '点卡片可定位到对应代码段'), vgap(), for (var i = 0; i < file.explanations.length; i++)
            _ExplanationCard(explanation: file.explanations[i], active: _activeExplanation == i, onTap: () {
              setState(() => _activeExplanation = i);
              _jumpToLine(file.explanations[i].startLine);
            }), if (_aiAnswer != null)
            card([row([Text('🤖', style: AppTextStyles.h3), hgap(AppSpacing.xs), t('AI 回答', AppTextStyles.h3)]), vgap(), t(_aiAnswer!, AppTextStyles.body)], color: AppColors.brandSoft), ], )),
      if (aiAvailable) _AiAskBar(key: const ValueKey('ai-ask-bar'), controller: _questionController, onAsk: _askAi, asking: _asking), ]))));
  }
}

class _CodeLine extends StatelessWidget {
  const _CodeLine({super.key, required this.lineNumber, required this.code, required this.language});
  final int lineNumber;
  final String code;
  final String language;

  @override Widget build(BuildContext context) {
    return Padding( padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 1), child: row([
        SizedBox(width: 30, child: Text(lineNumber.toString(), style: monoText(size: 11, color: AppColors.inkTertiary), textAlign: TextAlign.right)), hgap(),
        Expanded(child: HighlightView(code.isEmpty ? ' ' : code, language: language, theme: githubTheme, textStyle: monoText(size: 12, height: 1.5))), ]), );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.explanation, required this.active, required this.onTap});
  final CodeExplanation explanation;
  final bool active;
  final VoidCallback onTap;

  @override Widget build(BuildContext context) {
    return Padding( padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: Semantics(button: true, label: '代码解释：${explanation.plainText}', selected: active,
        child: GlassCard(onTap: onTap, color: active ? AppColors.brandSoft : null, child: col([ Wrap(spacing: 6, runSpacing: 6, children: [ TagPill(label: 'L${explanation.startLine}–${explanation.endLine}', tone: TagTone.neutral), hgap(),
            if (explanation.isPitfall) const TagPill(label: '⚠️ 坑点', tone: TagTone.brand) else const TagPill(label: '💡 人话解释', tone: TagTone.success), ]), vgap(),
          t(explanation.plainText, AppTextStyles.body, max: 2), ]))), );
  }
}

class _AiAskBar extends StatelessWidget {
  const _AiAskBar({super.key, required this.controller, required this.onAsk, this.asking = false});
  final TextEditingController controller;
  final VoidCallback onAsk;
  final bool asking;

  @override Widget build(BuildContext context) {
    return SafeArea(top: false, child: Container( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
      decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.95), border: Border(top: BorderSide(color: AppColors.line))), child: row([
        Expanded(child: TextField(controller: controller, minLines: 1, maxLines: 3, decoration: const InputDecoration( hintText: '看不懂？问 AI', filled: true, fillColor: AppColors.surfaceMuted,
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)), borderSide: BorderSide.none)))), hgap(),
        PrimaryButton(label: '提问', icon: Icons.psychology_rounded, height: 44, expand: false, loading: asking, onTap: onAsk), ]), ));
  }
}
