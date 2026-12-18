import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// Awesome 宝藏合集：二级分类筛选，卡片内仓库双列小卡，可折叠展开。
class CollectionsScreen extends ConsumerStatefulWidget {
  const CollectionsScreen({super.key});
  @override ConsumerState<CollectionsScreen> createState() => _CollectionsScreenState();
}

enum _Filter { all, selfhost, media, ai, study }

extension on _Filter {
  String get label => switch (this) { _Filter.all => '全部', _Filter.selfhost => '私有云', _Filter.media => '影音库', _Filter.ai => 'AI', _Filter.study => '学习' };

  bool match(AwesomeCollection c) => switch (this) {
    _Filter.all => true, _Filter.selfhost => c.id == 'selfhost', _Filter.media => c.subtitle.contains('影院') || c.title.contains('影音'), _Filter.ai => c.id == 'ai',
    _Filter.study => c.id == 'efficiency' || c.title.contains('效率'), };
}

class _CollectionsScreenState extends ConsumerState<CollectionsScreen> {
  final Set<String> _collapsed = {};
  _Filter _filter = _Filter.all;
  void _toggle(String id) => setState(() => _collapsed.contains(id) ? _collapsed.remove(id) : _collapsed.add(id));

  @override Widget build(BuildContext context) {
    final collections = ref.watch(collectionsProvider).where(_filter.match).toList();
    return SubPage( title: 'Awesome 宝藏合集', scroll: true, body: col([ ChipRow<_Filter>(values: _Filter.values, selected: _filter, label: (f) => f.label, onChanged: (f) => setState(() => _filter = f)),
        vgap(AppSpacing.sm), for (final c in collections)
          Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: _CollectionCard(collection: c, collapsed: _collapsed.contains(c.id), onToggle: () => _toggle(c.id), onRepoTap: (repo) => context.push('/repo/${repo.id}'))),
      ], align: CrossAxisAlignment.start), );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, required this.collapsed, required this.onToggle, required this.onRepoTap});
  final AwesomeCollection collection;
  final bool collapsed;
  final VoidCallback onToggle;
  final ValueChanged<Repo> onRepoTap;

  @override Widget build(BuildContext context) {
    final c = collection;
    return card([ GestureDetector(behavior: HitTestBehavior.opaque, onTap: onToggle, child: row([
        Container(width: 46, height: 46, alignment: Alignment.center, decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[c.repoCount % AppColors.covers.length]), borderRadius: BorderRadius.circular(AppRadius.md)), child: Text(c.emoji, style: const TextStyle(fontSize: 22))),
        hgap(AppSpacing.sm), Expanded(child: col([t(c.title, AppTextStyles.h3), t(c.subtitle, AppTextStyles.small)], align: CrossAxisAlignment.start)),
        Icon(collapsed ? Icons.expand_more_rounded : Icons.expand_less_rounded, size: 22, color: AppColors.inkTertiary), ])), vgap(AppSpacing.sm),
      row([const Icon(Icons.folder_rounded, size: 13, color: AppColors.inkTertiary), hgap(3), Text('${c.repoCount} 个项目', style: AppTextStyles.tiny), hgap(AppSpacing.sm), const Icon(Icons.schedule_rounded, size: 13, color: AppColors.inkTertiary), hgap(3), Text('更新于 ${formatDate(c.updatedAt)}', style: AppTextStyles.tiny)]),
      if (!collapsed) ...[ vgap(AppSpacing.sm),
        GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: AppSpacing.sm, crossAxisSpacing: AppSpacing.sm, children: [for (final repo in c.items) _RepoCell(repo: repo, onTap: () => onRepoTap(repo))]),
      ], ]);
  }
}

class _RepoCell extends StatelessWidget {
  const _RepoCell({required this.repo, required this.onTap});
  final Repo repo;
  final VoidCallback onTap;

  @override Widget build(BuildContext context) {
    final summary = repo.summaryZh.startsWith('AI说人话') ? repo.summaryZh : 'AI说人话：${repo.summaryZh}';
    return GlassCard(onTap: onTap, padding: const EdgeInsets.all(AppSpacing.sm), child: col([ CoverArt(repo: repo, radius: 10, height: 44), vgap(6), t(repo.titleZh, AppTextStyles.title), vgap(2),
      t(summary, AppTextStyles.small, max: 1), ], align: CrossAxisAlignment.start));
  }
}
