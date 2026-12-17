import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 我的 Star 宝库：按分类自动归类已 Star 的仓库，支持手动改归类。
class StarGardenScreen extends ConsumerWidget {
  const StarGardenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final starred = ref.watch(starredReposProvider);
    final myTags = ref.watch(appStateProvider.select((s) => s.myStarTags));

    final groups = <String, List<Repo>>{};
    final order = <String>[];
    for (final repo in starred) {
      final tag = myTags[repo.id] ?? repo.category.label;
      groups.putIfAbsent(tag, () => []).add(repo);
      if (!order.contains(tag)) order.add(tag);
    }

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(title: '我的 Star 宝库', showBack: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: Text('AI 自动归类你的 Star', style: AppTextStyles.small),
              ),
              Expanded(
                child: starred.isEmpty
                    ? EmptyState(
                        emoji: '🌱',
                        title: '还没有 Star 仓库',
                        description: 'Star 过的仓库会自动归类到这里',
                        action: PrimaryButton(
                          label: '去发现页逛逛',
                          expand: false,
                          onTap: () => context.go('/discover'),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                        children: [
                          for (final tag in order)
                            _GroupSection(
                              tag: tag,
                              repos: groups[tag]!,
                              onTagRepo: (repo) => _openTagSheet(context, ref, repo),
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

  Future<void> _openTagSheet(BuildContext context, WidgetRef ref, Repo repo) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.sm),
              child: Text('为 ${repo.fullName} 选择归类', style: AppTextStyles.bodyStrong),
            ),
            for (final category in RepoCategory.values)
              ListTile(
                leading: Text(category.emoji, style: const TextStyle(fontSize: 18)),
                title: Text(category.label),
                onTap: () {
                  ref.read(appStateProvider.notifier).setMyStarTag(repo.id, category.label);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        );
      },
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({required this.tag, required this.repos, required this.onTagRepo});

  final String tag;
  final List<Repo> repos;
  final void Function(Repo repo) onTagRepo;

  @override
  Widget build(BuildContext context) {
    final emoji = repos.first.category.emoji;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: '$emoji $tag', subtitle: '${repos.length} 个'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final repo in repos)
                SizedBox(
                  width: 160,
                  child: GlassCard(
                    padding: const EdgeInsets.all(10),
                    onTap: () => context.push('/repo/${repo.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            CoverArt(repo: repo, radius: 12, height: 80),
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Semantics(
                                button: true,
                                label: '改归类',
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onTagRepo(repo),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.overlay,
                                      borderRadius: BorderRadius.circular(AppRadius.pill),
                                    ),
                                    child: const Text('🏷 改归类', style: TextStyle(fontSize: 10, color: Colors.white)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(repo.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.title),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 13, color: AppColors.amber),
                            const SizedBox(width: 3),
                            Text('${repo.stats.stars}', style: AppTextStyles.tiny),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
