import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 开源平替：付费软件的免费开源替代一键搜，热门标签快速过滤。
class AlternativesScreen extends ConsumerStatefulWidget {
  const AlternativesScreen({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override ConsumerState<AlternativesScreen> createState() => _AlternativesScreenState();
}

class _AlternativesScreenState extends ConsumerState<AlternativesScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  String _query = '';

  @override void dispose() { _controller.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final catalog = ref.watch(alternativesCatalogProvider);
    final results = _query.trim().isEmpty ? const <Repo>[] : ref.watch(alternativesProvider(_query.trim()));
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - AppSpacing.page * 2 - AppSpacing.md) / 2;

    return Scaffold(backgroundColor: AppColors.bgGradient.first, body: GradientBackground(child: SafeArea(
      child: ListView(padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, MediaQuery.paddingOf(context).bottom + 96), children: [ const AppTopBar(title: '开源平替'),
        const PageHeader(title: '付费软件的免费开源替代', subtitle: '省下的都是真金白银，数据还握在自己手里'), if (_query.trim().isEmpty) Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            for (final m in catalog.take(4)) Pill(label: m.paidName, emoji: m.paidEmoji, selected: false, onTap: () { _controller.text = m.paidName; setState(() => _query = m.paidName); }), ]),
        vgap(AppSpacing.md), Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppColors.line)),
          child: row([const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm),
            Expanded(child: TextField(controller: _controller, onChanged: (v) => setState(() => _query = v), decoration: const InputDecoration(border: InputBorder.none, hintText: '搜收费软件找免费开源平替',
                hintStyle: TextStyle(color: AppColors.inkTertiary))))])), vgap(AppSpacing.lg), if (_query.trim().isEmpty) for (final mapping in catalog) _AlternativeCard(mapping: mapping)
        else if (results.isEmpty) EmptyState(emoji: '🔍', title: '没找到对应的平替', description: '换个关键词试试，或者去许愿池让大家帮你找。', action: PrimaryButton(label: '去搜索页找更多', expand: false,
              onTap: () => context.push('/search?q=${Uri.encodeComponent(_query.trim())}'))) else Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [
            for (final repo in results) SizedBox(width: cardWidth, child: RepoCard(repo: repo, onTap: () => context.push('/repo/${repo.id}'))), ]), vgap(AppSpacing.lg),
        GlassCard(onTap: () => context.push('/wishlist'), child: row([ const Text('💡', style: TextStyle(fontSize: 18)), hgap(AppSpacing.sm),
          Expanded(child: t('搜不到？去许愿池许个愿，让社区帮你找平替 →', AppTextStyles.bodyStrong, max: 2)), const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary), ])), ]), )));
  }
}

class _AlternativeCard extends StatelessWidget {
  const _AlternativeCard({required this.mapping});
  final AlternativeMapping mapping;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: GlassCard(child: col([ row([
      Text(mapping.paidEmoji, style: const TextStyle(fontSize: 22)), hgap(AppSpacing.sm), Expanded(child: t('${mapping.paidName} 免费平替 →', AppTextStyles.h3)),
      TagPill(label: mapping.priceHint, tone: TagTone.success, fontSize: 11), ]), vgap(AppSpacing.sm), for (final repo in mapping.repos)
      GlassCard(color: AppColors.surfaceMuted, padding: const EdgeInsets.all(AppSpacing.sm), onTap: () => context.push('/repo/${repo.id}'), child: row([
        CoverArt(repo: repo, radius: 10, height: 48), hgap(AppSpacing.sm), Expanded(child: col([t(repo.name, AppTextStyles.title), t(repo.summaryZh, AppTextStyles.small, max: 2)])), ])),
    vgap(AppSpacing.sm), t(mapping.reason, AppTextStyles.small, max: 2), ])));
}
