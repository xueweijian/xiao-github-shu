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

/// 许愿池（Tab 页）：愿望输入 + 大家的愿望助力列表。
class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});
  @override ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  final _wish = TextEditingController();
  @override void dispose() { _wish.dispose(); super.dispose(); }

  void _submitWish() {
    final text = _wish.text.trim();
    if (text.isEmpty) return;
    ref.read(appStateProvider.notifier).addWish(text);
    _wish.clear();
  }

  void _onSupport(WishItem wish) {
    if (!ref.read(appStateProvider).isLoggedIn) {
      toast(context, '登录后可助力愿望');
      context.push('/settings');
      return;
    }
    ref.read(appStateProvider.notifier).supportWish(wish.id);
  }

  TagTone _statusTone(String status) {
    if (status.contains('上线')) return TagTone.purple;
    if (status.contains('立项')) return TagTone.success;
    return TagTone.info;
  }

  @override Widget build(BuildContext context) {
    final wishes = ref.watch(wishesProvider);
    final supported = ref.watch(appStateProvider.select((s) => s.supportedWishIds));
    return TabPage( scroll: true, bottom: 96 + MediaQuery.paddingOf(context).bottom, children: [ const PageHeader(title: '许愿池', subtitle: '开源许愿池：社区求推荐、求开发认领'), vgap(AppSpacing.sm),
        _pool(wishes, supported), ], );
  }

  Widget _pool(List<WishItem> wishes, Set<String> supported) => col([ card([ t('许个愿', AppTextStyles.title), vgap(AppSpacing.sm), TextField( controller: _wish, maxLines: 2,
            decoration: InputDecoration(hintText: '想要一个什么样的开源工具？写下痛点…', border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)), filled: true, fillColor: AppColors.surface, hintStyle: const TextStyle(color: AppColors.inkTertiary)),
          ), vgap(AppSpacing.sm), PrimaryButton(label: '许愿', icon: Icons.volunteer_activism_rounded, onTap: _submitWish), ]), vgap(AppSpacing.md),
        SectionHeader(title: '大家的愿望', subtitle: '点「+1 助力」让更多开发者看到'), vgap(AppSpacing.sm), if (wishes.isEmpty) const EmptyState(emoji: '🌠', title: '还没有愿望', description: '写下第一个愿望，等开发者来认领吧'),
        for (final wish in wishes)
          _WishCard(wish: wish, supported: supported.contains(wish.id), onSupport: () => _onSupport(wish), statusTone: _statusTone(wish.status)), ]);
}

class _WishCard extends StatelessWidget {
  const _WishCard({required this.wish, required this.supported, required this.onSupport, required this.statusTone});
  final WishItem wish;
  final bool supported;
  final VoidCallback onSupport;
  final TagTone statusTone;
  @override Widget build(BuildContext context) => GlassCard( margin: const EdgeInsets.only(bottom: AppSpacing.sm), child: col([
          row([Expanded(child: TagPill(label: wish.status, tone: statusTone, fontSize: 10)), if (wish.category.isNotEmpty) TagPill(label: wish.category, fontSize: 10)]), vgap(AppSpacing.sm),
          t(wish.content, AppTextStyles.bodyStrong), vgap(AppSpacing.sm), t('${wish.authorName} · ${wish.time}', AppTextStyles.tiny), vgap(AppSpacing.md), row([
            const Icon(Icons.favorite_rounded, size: 15, color: AppColors.brand), hgap(4), t('${formatCount(wish.supporters)} 人附议', AppTextStyles.small), const Spacer(),
            supported ? const TagPill(label: '已助力', tone: TagTone.success, fontSize: 11) : Pill(label: '+1 助力', onTap: onSupport), ]), ]), );
}
