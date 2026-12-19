import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';
import '../markdown_strip.dart';

enum _NoteCategory { all, analysis, deploy, idea, snippet }

const _categoryLabels = {
  _NoteCategory.all: '全部笔记',
  _NoteCategory.analysis: '源码解析',
  _NoteCategory.deploy: '部署日记',
  _NoteCategory.idea: '灵感碎片',
  _NoteCategory.snippet: '代码片段',
};

_NoteCategory _categoryOf(PrivateNote n) {
  final text = '${n.title} ${n.content} ${n.tags.join(' ')}';
  if (RegExp(r'NAS|Docker|部署|备份|硬盘|镜像|环境|compose', caseSensitive: false).hasMatch(text)) return _NoteCategory.deploy;
  if (RegExp(r'架构|模型|分析|源码|函数|参数|提示词', caseSensitive: false).hasMatch(text)) return _NoteCategory.analysis;
  if (RegExp(r'模板|片段|命令|md5|数据线|DCIM|步骤', caseSensitive: false).hasMatch(text)) return _NoteCategory.snippet;
  return _NoteCategory.idea;
}

/// 私密笔记列表：只有你能看见，按置顶优先展示，支持搜索与分类过滤。
class NotesListScreen extends ConsumerStatefulWidget {
  const NotesListScreen({super.key});
  @override ConsumerState<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends ConsumerState<NotesListScreen> {
  final _search = TextEditingController();
  _NoteCategory _category = _NoteCategory.all;

  @override void dispose() { _search.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final q = _search.text.trim().toLowerCase();
    final sorted = [...notes]..sort((a, b) => (b.isPinned ? 1 : 0) - (a.isPinned ? 1 : 0));
    List<PrivateNote> list = sorted;
    if (_category != _NoteCategory.all) list = list.where((n) => _categoryOf(n) == _category).toList();
    if (q.isNotEmpty) list = list.where((n) => [n.title, n.content, ...n.tags].join(' ').toLowerCase().contains(q)).toList();

    return Scaffold(body: GradientBackground(child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTopBar(title: '私密笔记', showBack: true, trailing: RoundIconButton( icon: Icons.add_rounded, label: '新建灵感', onTap: () => context.push('/notes/editor'))),
      Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm), child: t('只有你能看见', AppTextStyles.small)),
      Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm), child: Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppColors.line)),
          child: row([const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm), Expanded(child: TextField(controller: _search, onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(border: InputBorder.none, hintText: '搜索我的私密笔记、代码片段…', hintStyle: TextStyle(color: AppColors.inkTertiary))))]))),
      ChipRow<_NoteCategory>(values: _NoteCategory.values, selected: _category, label: (c) => _categoryLabels[c]!, onChanged: (c) => setState(() => _category = c)),
      Expanded(child: list.isEmpty
        ? EmptyState(emoji: '🗒️', title: q.isEmpty ? '还没有私密笔记' : '没找到匹配的笔记', description: q.isEmpty ? '把灵感、踩坑记录、代码片段记在这里' : '换个关键词试试',
            action: PrimaryButton(label: '＋ 新建灵感', expand: false, onTap: () => context.push('/notes/editor')))
        : ListView.separated(padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, MediaQuery.paddingOf(context).bottom + 96),
            itemCount: list.length, separatorBuilder: (_, _) => vgap(AppSpacing.md), itemBuilder: (_, i) => _NoteCard(note: list[i]))), ]))));
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});
  final PrivateNote note;

  @override Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoProvider(note.repoId));
    final controller = ref.read(appStateProvider.notifier);
    return GlassCard(onTap: () => context.push('/notes/editor?id=${note.id}'), child: col([ row([ et(note.title, AppTextStyles.title),
        if (note.isPinned) const TagPill(label: '置顶', tone: TagTone.brand, fontSize: 10), hgap(AppSpacing.sm), Semantics(button: true, label: note.isPinned ? '取消置顶' : '置顶', child: GestureDetector(
          behavior: HitTestBehavior.opaque, onTap: () => controller.togglePinNote(note.id), child: Icon(note.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined, size: 18,
            color: note.isPinned ? AppColors.brand : AppColors.inkTertiary))), hgap(AppSpacing.sm), Semantics(button: true, label: '删除笔记', child: GestureDetector(behavior: HitTestBehavior.opaque,
          onTap: () { controller.deleteNote(note.id); toast(context, '已删除笔记'); }, child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger))), ]), vgap(AppSpacing.sm),
      t(stripMarkdown(note.content), AppTextStyles.body, max: 2), vgap(AppSpacing.sm), row([ if (repo != null) ...[TagPill(label: repo.fullName, tone: TagTone.neutral, fontSize: 10), hgap(AppSpacing.sm)],
        Expanded(child: t('私密 · ${formatRelativeTime(note.updatedAt)} · ${note.content.characters.length} 字', AppTextStyles.tiny, max: 2)), ]), if (note.tags.isNotEmpty) ...[vgap(AppSpacing.sm),
        Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [for (final tag in note.tags) TagPill(label: '#$tag', fontSize: 10)])], ]));
  }
}
