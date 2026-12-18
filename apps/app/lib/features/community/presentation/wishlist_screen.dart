import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 许愿池（Tab 页）：愿望输入 + 电子宠物 + 卷王榜 / 猎人榜二级 Tab。
class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});
  @override ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

const _tabs = ['许愿池', '电子宠物', '卷王榜', '猎人榜'];
const _medals = ['🥇', '🥈', '🥉'];
const _kings = [('@rust_lover', '128 commits · 凌晨 3 点提交'), ('@night_owl', '96 commits · 深夜连写 5 小时'), ('@sloth_dev', '64 commits · 周末补班上线')];
const _hunters = [('@bug_hunter', '3 单悬赏 · ¥320'), ('@patch_fixer', '2 单 · ¥180'), ('@repo_rover', '1 单 · ¥80')];

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  final _wish = TextEditingController();
  int _tab = 0;
  bool _fed = false;
  @override void dispose() { _wish.dispose(); super.dispose(); }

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

  @override Widget build(BuildContext context) {
    final wishes = ref.watch(wishesProvider);
    final supported = ref.watch(appStateProvider.select((s) => s.supportedWishIds));
    return TabPage( scroll: true, children: [ const PageHeader(title: '许愿池', subtitle: '开源许愿池：社区求推荐、求开发认领'), vgap(AppSpacing.sm),
        ChipRow<String>(values: _tabs, selected: _tabs[_tab], label: (t) => t, onChanged: (v) => setState(() => _tab = _tabs.indexOf(v))), vgap(AppSpacing.sm), if (_tab == 0) _pool(wishes, supported),
        if (_tab == 1) _PetCard(fed: _fed, onFeed: () => setState(() => _fed = true)), if (_tab == 2) _board(_kings, '本周提交卷王'), if (_tab == 3) _board(_hunters, '赏金猎人榜'), ], );
  }

  Widget _pool(List<WishItem> wishes, Set<String> supported) => col([ card([ t('许个愿', AppTextStyles.title), vgap(AppSpacing.sm), TextField( controller: _wish, maxLines: 2,
            decoration: InputDecoration(hintText: '想要一个什么样的开源工具？写下痛点…', border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)), filled: true, fillColor: AppColors.surface, hintStyle: const TextStyle(color: AppColors.inkTertiary)),
          ), vgap(AppSpacing.sm), PrimaryButton(label: '许愿', icon: Icons.volunteer_activism_rounded, onTap: _submitWish), ]), vgap(AppSpacing.md),
        SectionHeader(title: '大家的愿望', subtitle: '点「+1 助力」让更多开发者看到'), vgap(AppSpacing.sm), if (wishes.isEmpty) const EmptyState(emoji: '🌠', title: '还没有愿望', description: '写下第一个愿望，等开发者来认领吧'),
        for (final wish in wishes)
          _WishCard(wish: wish, supported: supported.contains(wish.id), onSupport: () => ref.read(appStateProvider.notifier).supportWish(wish.id), statusTone: _statusTone(wish.status)), ]);

  Widget _board(List<(String, String)> rows, String title) => col([ SectionHeader(title: title, subtitle: '近 7 天 · 按数值排序'), vgap(AppSpacing.sm), for (var i = 0; i < rows.length; i++)
          card([row([emojiTile(_medals[i], size: 36), hgap(AppSpacing.md), fill(col([t(rows[i].$1, AppTextStyles.title), t(rows[i].$2, AppTextStyles.small)])), TagPill(label: 'TOP${i + 1}', fontSize: 10)])]),
      ]);
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.fed, required this.onFeed});
  final bool fed;
  final VoidCallback onFeed;
  @override Widget build(BuildContext context) => GlassCard( child: row([
          Container(width: 64, height: 64, alignment: Alignment.center, decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[2]), borderRadius: BorderRadius.circular(AppRadius.lg)), child: const Text('🐛', style: TextStyle(fontSize: 32))),
          hgap(AppSpacing.md), fill(col([ t('极客电子宠物 · CodeCat（已连续打卡 5 天）', AppTextStyles.title), vgap(2), t(fed ? '今日已喂食 🥬' : '今日还没喂食，点按钮投喂它', AppTextStyles.small), vgap(6),
            ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: fed ? 1 : 0.3, minHeight: 6, backgroundColor: AppColors.surfaceSunken, color: AppColors.success)),
          ])), const Spacer(), Pill(label: fed ? '已喂食' : '喂食', emoji: fed ? '🥬' : '🍎', selected: fed, onTap: onFeed), ]), );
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
            supported ? const TagPill(label: '已助力', tone: TagTone.success, fontSize: 11) : Pill(label: '+1 助力', icon: Icons.add_rounded, onTap: onSupport), ]), ]), );
}
