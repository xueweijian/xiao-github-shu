import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';

/// 许愿池（Tab 页）：小绿点电子宠物 + 愿望列表 + 助力。
class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  final _wish = TextEditingController();
  bool _fed = false;

  @override
  void dispose() {
    _wish.dispose();
    super.dispose();
  }

  void _submitWish() {
    final text = _wish.text.trim();
    if (text.isEmpty) return;
    ref.read(appStateProvider.notifier).addWish(text);
    _wish.clear();
  }

  TagTone _statusTone(String status) {
    if (status.contains('上线')) return TagTone.purple;
    if (status.contains('立项')) return TagTone.success;
    return TagTone.info;
  }

  @override
  Widget build(BuildContext context) {
    final wishes = ref.watch(wishesProvider);
    final supported = ref.watch(appStateProvider.select((s) => s.supportedWishIds));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(title: '许愿池', subtitle: '开源许愿池：社区求推荐、求开发认领'),
                _PetCard(fed: _fed, onFeed: () => setState(() => _fed = true)),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('许个愿', style: AppTextStyles.title),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _wish,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: '想要一个什么样的开源工具？写下痛点…',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.input,
                            borderSide: BorderSide(color: AppColors.line),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          hintStyle: TextStyle(color: AppColors.inkTertiary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      PrimaryButton(label: '许愿', icon: Icons.volunteer_activism_rounded, onTap: _submitWish),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SectionHeader(title: '大家的愿望', subtitle: '点「+1 助力」让更多开发者看到'),
                const SizedBox(height: AppSpacing.sm),
                if (wishes.isEmpty)
                  const EmptyState(emoji: '🌠', title: '还没有愿望', description: '写下第一个愿望，等开发者来认领吧'),
                for (final wish in wishes)
                  _WishCard(
                    wish: wish,
                    supported: supported.contains(wish.id),
                    onSupport: () => ref.read(appStateProvider.notifier).supportWish(wish.id),
                    statusTone: _statusTone(wish.status),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.fed, required this.onFeed});

  final bool fed;
  final VoidCallback onFeed;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppColors.covers[2]),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Text('🐛', style: TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('极客电子宠物 · CodeCat（已连续打卡 5 天）', style: AppTextStyles.title),
                const SizedBox(height: 2),
                Text(fed ? '今日已喂食 🥬' : '今日还没喂食，点按钮投喂它', style: AppTextStyles.small),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: fed ? 1 : 0.3,
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceSunken,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Pill(
            label: fed ? '已喂食' : '喂食',
            emoji: fed ? '🥬' : '🍎',
            selected: fed,
            onTap: onFeed,
          ),
        ],
      ),
    );
  }
}

class _WishCard extends StatelessWidget {
  const _WishCard({required this.wish, required this.supported, required this.onSupport, required this.statusTone});

  final WishItem wish;
  final bool supported;
  final VoidCallback onSupport;
  final TagTone statusTone;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TagPill(label: wish.status, tone: statusTone, fontSize: 10)),
              if (wish.category.isNotEmpty) TagPill(label: wish.category, fontSize: 10),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(wish.content, style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppSpacing.sm),
          Text('${wish.authorName} · ${wish.time}', style: AppTextStyles.tiny),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(Icons.favorite_rounded, size: 15, color: AppColors.brand),
              const SizedBox(width: 4),
              Text('${formatCount(wish.supporters)} 人附议', style: AppTextStyles.small),
              const Spacer(),
              if (supported)
                const TagPill(label: '已助力', tone: TagTone.success, fontSize: 11)
              else
                Pill(
                  label: '+1 助力',
                  icon: Icons.add_rounded,
                  onTap: onSupport,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
