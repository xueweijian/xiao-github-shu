import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';

const Map<MessageKind, (String, String)> _kindMeta = {
  MessageKind.star: ('⭐', '新星速递'),
  MessageKind.pr: ('🛠', 'PR 协助'),
  MessageKind.release: ('🚀', '发版'),
  MessageKind.follow: ('👤', '新粉丝'),
  MessageKind.system: ('📢', '系统'),
};

/// 消息中心：分类图标 + 未读圆点 + 点击跳项目详情。
class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(messagesProvider);
    final unread = ref.watch(unreadMessageCountProvider);
    final repos = ref.watch(allReposProvider);

    void onTap(ActivityMessage message) {
      ref.read(appStateProvider.notifier).markMessageRead(message.id);
      final fullName = message.repoFullName;
      if (fullName == null) return;
      final repo = repos.where((r) => r.fullName == fullName).toList();
      if (repo.isNotEmpty) context.push('/repo/${repo.first.id}');
    }

    void markAllRead() {
      for (final m in messages) {
        if (m.unread) ref.read(appStateProvider.notifier).markMessageRead(m.id);
      }
    }

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppTopBar(
                title: '消息中心',
                trailing: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: markAllRead,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text('全部已读', style: AppTextStyles.label),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: Row(
                  children: [
                    Text('未读 $unread 条消息', style: AppTextStyles.small),
                    const Spacer(),
                    Text(messages.isEmpty ? '暂无消息' : '共 ${messages.length} 条', style: AppTextStyles.tiny),
                  ],
                ),
              ),
              Expanded(
                child: messages.isEmpty
                    ? const EmptyState(emoji: '📭', title: '收件箱是空的', description: 'Star、PR 互动和系统通知会出现在这里')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final meta = _kindMeta[message.kind] ?? ('📢', '系统');
                          return GlassCard(
                            onTap: () => onTap(message),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(AppRadius.lg),
                                  ),
                                  child: Text(meta.$1, style: const TextStyle(fontSize: 20)),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              message.title,
                                              style: AppTextStyles.bodyStrong,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (message.unread)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppColors.brand,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(message.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(meta.$2, style: AppTextStyles.micro),
                                          const SizedBox(width: AppSpacing.sm),
                                          Text(message.time, style: AppTextStyles.tiny),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
