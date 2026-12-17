import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 开源平替：付费软件的免费开源替代一键搜
class AlternativesScreen extends ConsumerStatefulWidget {
  const AlternativesScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<AlternativesScreen> createState() => _AlternativesScreenState();
}

class _AlternativesScreenState extends ConsumerState<AlternativesScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(alternativesCatalogProvider);
    final results = _query.trim().isEmpty ? const <Repo>[] : ref.watch(alternativesProvider(_query.trim()));
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - AppSpacing.page * 2 - AppSpacing.md) / 2;

    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96),
            children: [
              const AppTopBar(title: '开源平替'),
              const PageHeader(title: '付费软件的免费开源替代', subtitle: '省下的都是真金白银，数据还握在自己手里'),
              // 搜索框
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: '搜收费软件找免费开源平替',
                          hintStyle: AppTextStyles.small,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (_query.trim().isEmpty)
                for (final mapping in catalog) _AlternativeCard(mapping: mapping)
              else if (results.isEmpty)
                EmptyState(
                  emoji: '🔍',
                  title: '没找到对应的平替',
                  description: '换个关键词试试，或者去许愿池让大家帮你找。',
                  action: PrimaryButton(
                    label: '去搜索页找更多',
                    expand: false,
                    onTap: () => context.push('/search?q=${Uri.encodeComponent(_query.trim())}'),
                  ),
                )
              else
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final repo in results)
                      SizedBox(
                        width: cardWidth,
                        child: RepoCard(repo: repo, onTap: () => context.push('/repo/${repo.id}')),
                      ),
                  ],
                ),

              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                onTap: () => context.push('/wishlist'),
                child: Row(
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '搜不到？去许愿池许个愿，让社区帮你找平替 →',
                        style: AppTextStyles.bodyStrong,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlternativeCard extends StatelessWidget {
  const _AlternativeCard({required this.mapping});

  final AlternativeMapping mapping;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(mapping.paidEmoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${mapping.paidName} 免费平替 →',
                    style: AppTextStyles.h3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TagPill(label: mapping.priceHint, tone: TagTone.success, fontSize: 11),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final repo in mapping.repos)
              GlassCard(
                color: AppColors.surfaceMuted,
                padding: const EdgeInsets.all(AppSpacing.sm),
                onTap: () => context.push('/repo/${repo.id}'),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CoverArt(repo: repo, radius: 10, height: 48),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(repo.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(
                            repo.summaryZh,
                            style: AppTextStyles.small,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(mapping.reason, style: AppTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
