import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';

/// 私密笔记列表：只有你能看见，按置顶优先展示。
class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    final sorted = [...notes]..sort((a, b) => (b.isPinned ? 1 : 0) - (a.isPinned ? 1 : 0));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(
                title: '私密笔记',
                showBack: true,
                trailing: RoundIconButton(
                  icon: Icons.add_rounded,
                  label: '新建灵感',
                  onTap: () => context.push('/notes/editor'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: Text('只有你能看见', style: AppTextStyles.small),
              ),
              Expanded(
                child: sorted.isEmpty
                    ? EmptyState(
                        emoji: '🗒️',
                        title: '还没有私密笔记',
                        description: '把灵感、踩坑记录、代码片段记在这里',
                        action: PrimaryButton(
                          label: '＋ 新建灵感',
                          expand: false,
                          onTap: () => context.push('/notes/editor'),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                        itemCount: sorted.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) => _NoteCard(note: sorted[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final PrivateNote note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoProvider(note.repoId));
    final controller = ref.read(appStateProvider.notifier);

    return GlassCard(
      onTap: () => context.push('/notes/editor?id=${note.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title,
                  style: AppTextStyles.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (note.isPinned) const TagPill(label: '置顶', tone: TagTone.brand, fontSize: 10),
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                button: true,
                label: note.isPinned ? '取消置顶' : '置顶',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.togglePinNote(note.id),
                  child: Icon(
                    note.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                    size: 18,
                    color: note.isPinned ? AppColors.brand : AppColors.inkTertiary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                button: true,
                label: '删除笔记',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    controller.deleteNote(note.id);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已删除笔记')));
                  },
                  child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(note.content, style: AppTextStyles.body, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (repo != null) ...[
                TagPill(label: repo.fullName, tone: TagTone.neutral, fontSize: 10),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  formatRelativeTime(note.updatedAt),
                  style: AppTextStyles.tiny,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (note.tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [for (final tag in note.tags) TagPill(label: '#$tag', fontSize: 10)],
            ),
          ],
        ],
      ),
    );
  }
}
