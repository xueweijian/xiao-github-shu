import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/github.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';

/// AI 伴读源码：文件切换 + 逐段人话解释 + 坑点标注 + 提问入口。
class CodeReaderScreen extends ConsumerStatefulWidget {
  const CodeReaderScreen({super.key, required this.repoId});

  final String repoId;

  @override
  ConsumerState<CodeReaderScreen> createState() => _CodeReaderScreenState();
}

class _CodeReaderScreenState extends ConsumerState<CodeReaderScreen> {
  int _fileIndex = 0;
  int? _activeExplanation;
  String? _aiAnswer;
  late final TextEditingController _questionController;
  final Map<int, GlobalKey> _lineKeys = {};

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController();
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _jumpToLine(int line) {
    final ctx = _lineKeys[line]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 200), alignment: 0.25);
    }
  }

  void _askAi() {
    final q = _questionController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _aiAnswer = '演示回答：围绕「$q」，这段代码先把大任务拆成步骤，再逐段调用工具并汇总结果；'
          '接入真实 AI 后，这里会给出逐行解读和调用关系图。';
    });
    _questionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final files = ref.watch(codeFilesProvider(widget.repoId));
    if (files.isEmpty) {
      return Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                const AppTopBar(title: 'AI 伴读源码'),
                const Expanded(
                  child: EmptyState(emoji: '📄', title: '暂无代码文件', description: '这个仓库还没有可供伴读的源码示例。'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final file = files[(_fileIndex).clamp(0, files.length - 1)];
    final lines = file.code.split('\n');

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppTopBar(title: file.path),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  itemCount: files.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) => Pill(
                    label: files[i].path,
                    selected: i == _fileIndex,
                    onTap: () => setState(() {
                      _fileIndex = i;
                      _activeExplanation = null;
                    }),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            child: Text(file.summary, style: AppTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (var i = 0; i < lines.length; i++)
                            _CodeLine(
                              key: _lineKeys.putIfAbsent(i + 1, () => GlobalKey()),
                              lineNumber: i + 1,
                              code: lines[i],
                              language: file.language,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SectionHeader(title: '✨ 叔帮你看看这段代码', subtitle: '点卡片可定位到对应代码段'),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < file.explanations.length; i++)
                      _ExplanationCard(
                        explanation: file.explanations[i],
                        active: _activeExplanation == i,
                        onTap: () {
                          setState(() => _activeExplanation = i);
                          _jumpToLine(file.explanations[i].startLine);
                        },
                      ),
                    const SizedBox(height: AppSpacing.md),
                    if (_aiAnswer != null)
                      GlassCard(
                        color: AppColors.brandSoft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('🤖', style: AppTextStyles.h3),
                                const SizedBox(width: AppSpacing.xs),
                                Text('AI 回答', style: AppTextStyles.h3),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(_aiAnswer!, style: AppTextStyles.body),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _AiAskBar(controller: _questionController, onAsk: _askAi),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeLine extends StatelessWidget {
  const _CodeLine({super.key, required this.lineNumber, required this.code, required this.language});

  final int lineNumber;
  final String code;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              lineNumber.toString(),
              style: AppTextStyles.tiny.copyWith(color: AppColors.inkTertiary, fontFamily: 'monospace'),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: HighlightView(
              code.isEmpty ? ' ' : code,
              language: language,
              theme: githubTheme,
              textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.explanation, required this.active, required this.onTap});

  final CodeExplanation explanation;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        button: true,
        label: '代码解释：${explanation.plainText}',
        selected: active,
        child: GlassCard(
          onTap: onTap,
          color: active ? AppColors.brandSoft : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TagPill(label: 'L${explanation.startLine}–${explanation.endLine}', tone: TagTone.neutral),
                  const SizedBox(width: AppSpacing.sm),
                  if (explanation.isPitfall)
                    const TagPill(label: '⚠️ 坑点', tone: TagTone.brand)
                  else
                    const TagPill(label: '💡 人话解释', tone: TagTone.success),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(explanation.plainText, style: AppTextStyles.body),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiAskBar extends StatelessWidget {
  const _AiAskBar({required this.controller, required this.onAsk});

  final TextEditingController controller;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: '看不懂？问 AI',
                  filled: true,
                  fillColor: AppColors.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            PrimaryButton(
              label: '提问',
              icon: Icons.psychology_rounded,
              height: 44,
              expand: false,
              onTap: onAsk,
            ),
          ],
        ),
      ),
    );
  }
}
