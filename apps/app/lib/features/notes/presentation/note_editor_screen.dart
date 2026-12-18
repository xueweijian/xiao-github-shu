import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 极客灵感编辑器：标题 / 标签 / Markdown 正文，支持预览与快捷排版。
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId, this.repoId});
  final String? noteId;
  final String? repoId;
  @override ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late final _title = TextEditingController(text: _initial?.title ?? '');
  late final _tags = TextEditingController(text: _initial?.tags.join(', '));
  late final _content = TextEditingController(text: _initial?.content ?? '');
  bool _preview = false;

  PrivateNote? get _initial {
    for (final n in ref.read(notesProvider)) {
      if (n.id == widget.noteId) return n;
    }
    return null;
  }

  @override void dispose() { _title.dispose(); _tags.dispose(); _content.dispose(); super.dispose(); }

  List<String> _parseTags() => _tags.text.split(RegExp('[,，]')) .map((e) => e.trim().replaceAll('#', '')).where((e) => e.isNotEmpty).toList();

  void _wrap(String before, String after, String placeholder) {
    final text = _content.text, sel = _content.selection;
    final s = sel.start.clamp(0, text.length), e = sel.end.clamp(0, text.length);
    final picked = text.substring(s, e);
    final insert = '$before${picked.isEmpty ? placeholder : picked}$after';
    _content.value = TextEditingValue(text: text.replaceRange(s, e, insert), selection: TextSelection.collapsed(offset: s + insert.length));
    setState(() {});
  }

  void _save() {
    ref.read(appStateProvider.notifier).saveNote(id: widget.noteId, repoId: widget.repoId ?? '', title: _title.text.trim(), content: _content.text, tags: _parseTags());
    toast(context, '已保存');
    if (context.canPop()) { context.pop(); } else { context.go('/notes'); }
  }

  @override Widget build(BuildContext context) {
    final repo = widget.repoId == null ? null : ref.watch(repoProvider(widget.repoId!));
    return Scaffold(body: GradientBackground(child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTopBar(title: '极客灵感', showBack: true, trailing: Semantics(button: true, label: '保存', child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _save,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm), child: Text('保存', style: AppTextStyles.bodyStrong.copyWith(color: AppColors.brand)))))),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl), children: [ TextField(controller: _title, style: AppTextStyles.h2,
            decoration: const InputDecoration(hintText: '灵感标题', border: InputBorder.none, hintStyle: TextStyle(color: AppColors.inkTertiary))),
          if (repo != null) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: TagPill(label: '🔗 ${repo.fullName}', fontSize: 10)),
          TextField(controller: _tags, style: AppTextStyles.small, decoration: const InputDecoration(hintText: '标签，逗号分隔，如：AI, 待试', border: InputBorder.none,
              hintStyle: TextStyle(color: AppColors.inkTertiary))), vgap(AppSpacing.sm), row([Pill(label: '预览', emoji: '👁️', selected: _preview, onTap: () => setState(() => _preview = !_preview)),
            const Spacer(), t('${_content.text.characters.length} 字', AppTextStyles.tiny)]), vgap(AppSpacing.sm), _Toolbar(onBold: () => _wrap('**', '**', '粗体'), onItalic: () => _wrap('*', '*', '斜体'),
            onLink: () => _wrap('[', '](url)', '链接'), onImage: () => _wrap('![', '](url)', '图片'), onCode: () => _wrap('```\n', '\n```', 'code')), vgap(AppSpacing.md), if (_preview)
            GlassCard(child: MarkdownBody(data: _content.text.isEmpty ? '暂无内容' : _content.text, softLineBreak: true)) else TextField(controller: _content, maxLines: null, minLines: 12,
              style: TextStyle(fontSize: 14, fontFamily: 'monospace', fontFamilyFallback: kFontFallback), decoration: const InputDecoration(hintText: '写下你的灵感、踩坑记录、代码片段…\n支持 Markdown 语法',
                border: OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)),
                filled: true, fillColor: AppColors.surface, hintStyle: TextStyle(color: AppColors.inkTertiary))), vgap(AppSpacing.xl),
          PrimaryButton(label: '保存', icon: Icons.check_rounded, onTap: _save), ])), ]))));
  }
}

/// Markdown 快捷工具条：粗体 / 斜体 / 链接 / 图片 / 代码。
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.onBold, required this.onItalic, required this.onLink, required this.onImage, required this.onCode});
  final VoidCallback onBold, onItalic, onLink, onImage, onCode;

  @override Widget build(BuildContext context) {
    final tools = [(Icons.format_bold_rounded, '粗体', onBold), (Icons.format_italic_rounded, '斜体', onItalic),
      (Icons.link_rounded, '链接', onLink), (Icons.image_rounded, '图片', onImage), (Icons.code_rounded, '代码', onCode)];
    return Wrap(spacing: AppSpacing.sm, children: [ for (final (icon, label, tap) in tools) Semantics(button: true, label: label, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap,
          child: Container(width: 40, height: 36, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Icon(icon, size: 18, color: AppColors.inkSecondary)))), ]);
  }
}
