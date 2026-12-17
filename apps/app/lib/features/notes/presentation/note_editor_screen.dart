import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';

/// 极客灵感编辑器：标题 / 标签 / Markdown 正文，支持预览。
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId, this.repoId});

  final String? noteId;
  final String? repoId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _tags;
  late final TextEditingController _content;
  bool _preview = false;

  @override
  void initState() {
    super.initState();
    PrivateNote? initial;
    for (final n in ref.read(notesProvider)) {
      if (n.id == widget.noteId) {
        initial = n;
        break;
      }
    }
    _title = TextEditingController(text: initial?.title ?? '');
    _tags = TextEditingController(text: initial?.tags.join(', '));
    _content = TextEditingController(text: initial?.content ?? '');
    _content.addListener(_onContentChanged);
  }

  void _onContentChanged() => setState(() {});

  @override
  void dispose() {
    _content.removeListener(_onContentChanged);
    _title.dispose();
    _tags.dispose();
    _content.dispose();
    super.dispose();
  }

  List<String> _parseTags() => _tags.text
      .split(RegExp('[,，]'))
      .map((e) => e.trim().replaceAll('#', ''))
      .where((e) => e.isNotEmpty)
      .toList();

  void _save() {
    ref.read(appStateProvider.notifier).saveNote(
          id: widget.noteId,
          repoId: widget.repoId ?? '',
          title: _title.text.trim(),
          content: _content.text,
          tags: _parseTags(),
        );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已保存')));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/notes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repoId == null ? null : ref.watch(repoProvider(widget.repoId!));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(
                title: '极客灵感',
                showBack: true,
                trailing: Semantics(
                  button: true,
                  label: '保存',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _save,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      child: Text('保存', style: AppTextStyles.bodyStrong.copyWith(color: AppColors.brand)),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                  children: [
                    TextField(
                      controller: _title,
                      style: AppTextStyles.h2,
                      decoration: const InputDecoration(
                        hintText: '灵感标题',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: AppColors.inkTertiary),
                      ),
                    ),
                    if (repo != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: TagPill(label: '🔗 ${repo.fullName}', fontSize: 10),
                      ),
                    TextField(
                      controller: _tags,
                      style: AppTextStyles.small,
                      decoration: const InputDecoration(
                        hintText: '标签，逗号分隔，如：AI, 待试',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: AppColors.inkTertiary),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Pill(
                          label: '预览',
                          emoji: '👁️',
                          selected: _preview,
                          onTap: () => setState(() => _preview = !_preview),
                        ),
                        const Spacer(),
                        Text('${_content.text.characters.length} 字', style: AppTextStyles.tiny),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_preview)
                      GlassCard(
                        child: MarkdownBody(
                          data: _content.text.isEmpty ? '暂无内容' : _content.text,
                          softLineBreak: true,
                        ),
                      )
                    else
                      TextField(
                        controller: _content,
                        maxLines: null,
                        minLines: 12,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'monospace',
                          fontFamilyFallback: kFontFallback,
                        ),
                        decoration: const InputDecoration(
                          hintText: '写下你的灵感、踩坑记录、代码片段…\n支持 Markdown 语法',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.input,
                            borderSide: BorderSide(color: AppColors.line),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          hintStyle: TextStyle(color: AppColors.inkTertiary),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(label: '保存', icon: Icons.check_rounded, onTap: _save),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
