import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

const _meta = <MessageKind, (String, String)>{
  MessageKind.star: ('⭐', '新星速递'), MessageKind.pr: ('🛠', 'PR 协助'), MessageKind.release: ('🚀', '发版'), MessageKind.follow: ('👤', '新粉丝'), MessageKind.system: ('📢', '系统'), };

const _tabs = <(String, MessageKind?)>[ ('全部', null), ('⭐新星', MessageKind.star), ('🛠PR', MessageKind.pr), ('🚀发版', MessageKind.release), ('👤关注', MessageKind.follow), ('📢系统', MessageKind.system), ];

/// 消息中心：分类过滤 + 未读统计卡 + 点击标记已读并跳项目详情。
class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key});
  @override ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  MessageKind? _filter;
  void _onTap(ActivityMessage m) {
    ref.read(appStateProvider.notifier).markMessageRead(m.id);
    final full = m.repoFullName;
    if (full == null) return;
    final repo = ref.read(allReposProvider).where((r) => r.fullName == full).toList();
    if (repo.isNotEmpty) context.push('/repo/${repo.first.id}');
  }
  int _unread(MessageKind k, List<ActivityMessage> ms) => ms.where((m) => m.unread && m.kind == k).length;

  @override Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider);
    final unread = ref.watch(unreadMessageCountProvider);
    final list = _filter == null ? messages : messages.where((m) => m.kind == _filter).toList();
    final others = messages.where((m) => m.unread && (m.kind == MessageKind.follow || m.kind == MessageKind.system)).length;
    return SubPage( title: '消息中心', scroll: true,
        padding: EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96),
        trailing: GestureDetector( behavior: HitTestBehavior.opaque,
        onTap: () { for (final m in messages) { if (m.unread) ref.read(appStateProvider.notifier).markMessageRead(m.id); } },
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm), child: Text('全部已读', style: AppTextStyles.label)), ), body: col([
        row([_stat('⭐', '新星', _unread(MessageKind.star, messages)), hgap(AppSpacing.sm), _stat('🛠', 'PR', _unread(MessageKind.pr, messages)), hgap(AppSpacing.sm), _stat('🚀', '发版', _unread(MessageKind.release, messages)), hgap(AppSpacing.sm), _stat('👤', '其他', others)]),
        vgap(AppSpacing.sm), ChipRow<(String, MessageKind?)>(values: _tabs, selected: _tabs.firstWhere((t) => t.$2 == _filter), label: (t) => t.$1, onChanged: (v) => setState(() => _filter = v.$2)),
        vgap(AppSpacing.sm), row([t('未读 $unread 条消息', AppTextStyles.small), const Spacer(), t(messages.isEmpty ? '暂无消息' : '共 ${messages.length} 条', AppTextStyles.tiny)]), vgap(AppSpacing.sm),
        if (list.isEmpty) const EmptyState(emoji: '📭', title: '收件箱是空的', description: 'Star、PR 互动和系统通知会出现在这里') else for (final m in list) _Card(message: m, onTap: () => _onTap(m)), ]), );
  }

  Widget _stat(String emoji, String label, int count) => Expanded( child: Container( key: ValueKey('stat-$label'), padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: col([emojiTile(emoji, size: 30), vgap(4), t(label, AppTextStyles.tiny), t('$count', AppTextStyles.label)], align: CrossAxisAlignment.center), ), );
}

class _Card extends StatelessWidget {
  const _Card({required this.message, required this.onTap});
  final ActivityMessage message;
  final VoidCallback onTap;
  @override Widget build(BuildContext context) {
    final meta = _meta[message.kind] ?? ('📢', '系统');
    return GlassCard( onTap: onTap, margin: const EdgeInsets.only(bottom: AppSpacing.sm), child: row([
        Container(width: 44, height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.lg)), child: Text(meta.$1, style: const TextStyle(fontSize: 20))),
        hgap(AppSpacing.md), fill(col([
          row([fill(t(message.title, AppTextStyles.bodyStrong)), if (message.unread) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle))]),
          vgap(2), t(message.body, AppTextStyles.small, max: 2), vgap(4), row([t(meta.$2, AppTextStyles.micro), hgap(AppSpacing.sm), t(message.time, AppTextStyles.tiny)]), ])), ]), );
  }
}
