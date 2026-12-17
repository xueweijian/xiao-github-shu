import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';

/// 源码 · 私密笔记 · 社区讨论：三块并列。
class RepoSourceScreen extends ConsumerStatefulWidget {
  const RepoSourceScreen({super.key, required this.repoId});

  final String repoId;

  @override
  ConsumerState<RepoSourceScreen> createState() => _RepoSourceScreenState();
}

class _RepoSourceScreenState extends ConsumerState<RepoSourceScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _commentController;
  bool _noteSaved = false;

  @override
  void initState() {
    super.initState();
    final note = ref.read(noteForRepoProvider(widget.repoId));
    _titleController = TextEditingController(text: note?.title ?? '');
    _contentController = TextEditingController(text: note?.content ?? '');
    _commentController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _openRepo(Repo repo) async {
    final uri = Uri.parse('https://github.com/${repo.fullName}');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('暂时无法打开 GitHub 仓库')));
      }
    }
  }

  void _saveNote(Repo repo) {
    final note = ref.read(noteForRepoProvider(widget.repoId));
    ref.read(appStateProvider.notifier).saveNote(
          id: note?.id,
          repoId: widget.repoId,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          tags: repo.tags,
        );
    setState(() => _noteSaved = true);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已保存到私密笔记')));
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    ref.read(appStateProvider.notifier).addComment(widget.repoId, text);
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repoProvider(widget.repoId));
    final comments = ref.watch(repoCommentsProvider(widget.repoId));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: '源码与动态'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
                  children: [
                    if (repo != null) ...[
                      SectionHeader(
                        title: '📁 源码速览与动态',
                        trailing: TextButton(
                          onPressed: () => context.push('/notes/editor?repo=${widget.repoId}'),
                          child: Text('打开笔记编辑器', style: AppTextStyles.small.copyWith(color: AppColors.brandDeep)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      GlassCard(
                        onTap: () => _openRepo(repo),
                        child: Row(
                          children: [
                            const Icon(Icons.folder_rounded, size: 22, color: AppColors.brandDeep),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('查看 GitHub 仓库', style: AppTextStyles.bodyStrong),
                                  const SizedBox(height: 2),
                                  Text(repo.fullName, style: AppTextStyles.tiny),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('最新提交 · ${formatRelativeTime(repo.updatedAt)}',
                                style: AppTextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: AppSpacing.sm),
                            Text(repo.summaryZh, style: AppTextStyles.tiny, maxLines: 3, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: '🔒 私密笔记', subtitle: '只有你自己能看到，自动跟随本仓库'),
                      const SizedBox(height: AppSpacing.sm),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                hintText: '笔记标题',
                                border: InputBorder.none,
                              ),
                              style: AppTextStyles.bodyStrong,
                            ),
                            const Divider(color: AppColors.line),
                            TextField(
                              controller: _contentController,
                              minLines: 3,
                              maxLines: 8,
                              decoration: const InputDecoration(
                                hintText: '记下你的踩坑、灵感、待办…',
                                border: InputBorder.none,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: PrimaryButton(
                                    label: _noteSaved ? '已保存 · 再点可更新' : '保存私密笔记',
                                    icon: Icons.bookmark_rounded,
                                    height: 44,
                                    onTap: () => _saveNote(repo),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    SectionHeader(
                      title: '💬 社区讨论',
                      subtitle: '大家交作业、晒魔改、提问题',
                      trailing: TagPill(label: '${comments.length} 条', tone: TagTone.info),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (comments.isEmpty)
                      const GlassCard(
                        child: EmptyState(
                          emoji: '🪑',
                          title: '还没有人说话',
                          description: '来抢沙发，第一条评论属于你。',
                        ),
                      )
                    else
                      ...comments.map((c) => _CommentItem(comment: c, repoId: widget.repoId)),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
              _CommentComposer(
                controller: _commentController,
                onSend: _sendComment,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentItem extends ConsumerWidget {
  const _CommentItem({required this.comment, required this.repoId, this.depth = 0});

  final Comment comment;
  final String repoId;
  final int depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(left: depth == 0 ? 0 : AppSpacing.xl, bottom: AppSpacing.sm),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppAvatar(text: comment.author.avatarText, colorIndex: comment.author.colorIndex, size: 32),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(comment.author.name, style: AppTextStyles.label),
                          if (comment.isAuthor) ...[
                            const SizedBox(width: AppSpacing.xs),
                            const TagPill(label: '作者', tone: TagTone.brand),
                          ],
                        ],
                      ),
                      Text(formatRelativeTime(comment.createdAt), style: AppTextStyles.tiny),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(comment.content, style: AppTextStyles.body, maxLines: 6, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Semantics(
                  button: true,
                  label: '点赞评论',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ref.read(appStateProvider.notifier).toggleCommentLike(repoId, comment.id),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_rounded, size: 15, color: AppColors.brand),
                        const SizedBox(width: AppSpacing.xs),
                        Text(formatCount(comment.likes), style: AppTextStyles.tiny),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            for (final reply in comment.replies) ...[
              const SizedBox(height: AppSpacing.sm),
              _CommentItem(comment: reply, repoId: repoId, depth: depth + 1),
            ],
          ],
        ),
      ),
    );
  }
}

class _CommentComposer extends StatelessWidget {
  const _CommentComposer({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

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
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: '说点什么吧…',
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
            Semantics(
              button: true,
              label: '发送评论',
              child: RoundIconButton(
                icon: Icons.send_rounded,
                label: '发送',
                background: AppColors.ink,
                color: Colors.white,
                onTap: onSend,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
