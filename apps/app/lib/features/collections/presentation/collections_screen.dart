import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// Awesome 宝藏合集：按主题分组的精选清单，卡片可折叠展开内部仓库。
class CollectionsScreen extends ConsumerStatefulWidget {
  const CollectionsScreen({super.key});

  @override
  ConsumerState<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends ConsumerState<CollectionsScreen> {
  final Set<String> _collapsed = {};

  void _toggle(String id) => setState(() {
    if (_collapsed.contains(id)) {
      _collapsed.remove(id);
    } else {
      _collapsed.add(id);
    }
  });

  @override
  Widget build(BuildContext context) {
    final collections = ref.watch(collectionsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: 'Awesome 宝藏合集'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.sm,
                    AppSpacing.page,
                    AppSpacing.lg,
                  ),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              '精选 Awesome 清单 · 已剔除死链与停更项目',
                              style: AppTextStyles.small,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final c in collections)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _CollectionCard(
                          collection: c,
                          collapsed: _collapsed.contains(c.id),
                          onToggle: () => _toggle(c.id),
                          onRepoTap: (repo) => context.push('/repo/${repo.id}'),
                        ),
                      ),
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
class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.collection,
    required this.collapsed,
    required this.onToggle,
    required this.onRepoTap,
  });

  final AwesomeCollection collection;
  final bool collapsed;
  final VoidCallback onToggle;
  final ValueChanged<Repo> onRepoTap;

  @override
  Widget build(BuildContext context) {
    final c = collection;
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: AppColors.covers[c.repoCount % AppColors.covers.length]),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(c.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: AppTextStyles.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(c.subtitle, style: AppTextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Icon(
                  collapsed ? Icons.expand_more_rounded : Icons.expand_less_rounded,
                  size: 22,
                  color: AppColors.inkTertiary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.folder_rounded, size: 13, color: AppColors.inkTertiary),
              const SizedBox(width: 3),
              Text('${c.repoCount} 个项目', style: AppTextStyles.tiny),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.schedule_rounded, size: 13, color: AppColors.inkTertiary),
              const SizedBox(width: 3),
              Text('更新于 ${formatDate(c.updatedAt)}', style: AppTextStyles.tiny),
            ],
          ),
          if (!collapsed) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final repo in c.items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _CollectionRepoRow(repo: repo, onTap: () => onRepoTap(repo)),
              ),
          ],
        ],
      ),
    );
  }
}

class _CollectionRepoRow extends StatelessWidget {
  const _CollectionRepoRow({required this.repo, required this.onTap});

  final Repo repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: CoverArt(repo: repo, radius: 10, height: 44),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(repo.titleZh, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  repo.summaryZh.startsWith('AI说人话') ? repo.summaryZh : 'AI说人话：${repo.summaryZh}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.inkTertiary),
        ],
      ),
    );
  }
}
