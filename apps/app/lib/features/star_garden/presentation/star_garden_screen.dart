import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/data/seed_data.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

enum _Folder { ai, nas, efficiency, icu }

const _folderMeta = <_Folder, ({String label, String sub, IconData icon, List<Color> colors})>{
  _Folder.ai: (label: 'AI 炼丹神器', sub: '大模型 / 图像 / 音视频', icon: Icons.auto_awesome_rounded, colors: [Color(0xFFFF8A5B), Color(0xFFFF3D6E)]),
  _Folder.nas: (label: 'NAS 自部署', sub: '群晖 / Docker / 私有云', icon: Icons.storage_rounded, colors: [Color(0xFF5B8DEF), Color(0xFF7C5CFF)]),
  _Folder.efficiency: (label: '摸鱼效率工具', sub: '快捷键 / 跨平台传文件', icon: Icons.bolt_rounded, colors: [Color(0xFF22C55E), Color(0xFF14B8A6)]),
  _Folder.icu: (label: '已进 ICU 停更预警', sub: '超 1 年无 Commit / 寻找平替', icon: Icons.warning_rounded, colors: [Color(0xFFF59E0B), Color(0xFFEF4444)]),
};

_Folder _folderOf(Repo r) {
  if (r.health == HealthLevel.icu || r.health == HealthLevel.abandoned) return _Folder.icu;
  return switch (r.category) {
    RepoCategory.ai => _Folder.ai,
    RepoCategory.hardware => _Folder.nas,
    _ => _Folder.efficiency,
  };
}

/// 我的 Star 宝库：智能文件夹归类 + Changelog 快报，支持手动改归类。
class StarGardenScreen extends ConsumerStatefulWidget {
  const StarGardenScreen({super.key});
  @override ConsumerState<StarGardenScreen> createState() => _StarGardenScreenState();
}

class _StarGardenScreenState extends ConsumerState<StarGardenScreen> {
  final _search = TextEditingController();
  _Folder? _folder;

  @override void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _openTagSheet(BuildContext context, WidgetRef ref, Repo repo) => showModalBottomSheet<void>( context: context,
    builder: (sheet) => ListView(padding: const EdgeInsets.symmetric(vertical: AppSpacing.md), children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.sm), child: t('为 ${repo.fullName} 选择归类', AppTextStyles.bodyStrong)),
      for (final category in RepoCategory.values) ListTile(leading: Text(category.emoji, style: const TextStyle(fontSize: 18)), title: Text(category.label),
          onTap: () { ref.read(appStateProvider.notifier).setMyStarTag(repo.id, category.label); Navigator.of(sheet).pop(); }), ]), );

  @override Widget build(BuildContext context) {
    final starred = ref.watch(starredReposProvider);
    final q = _search.text.trim().toLowerCase();
    List<Repo> list = starred;
    if (_folder != null) list = list.where((r) => _folderOf(r) == _folder).toList();
    if (q.isNotEmpty) list = list.where((r) => [r.name, r.titleZh, ...r.tags].join(' ').toLowerCase().contains(q)).toList();
    final counts = { for (final f in _Folder.values) f: starred.where((r) => _folderOf(r) == f).length };

    return Scaffold(body: GradientBackground(child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [ const AppTopBar(title: '我的 Star 宝库', showBack: true),
      Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm), child: t('AI 自动归类你的 Star', AppTextStyles.small)),
      if (starred.isNotEmpty) ...[
        Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm), child: GlassCard(color: AppColors.brandSoft, shadow: false, padding: const EdgeInsets.all(AppSpacing.md),
          child: row([const Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.brandDeep), hgap(AppSpacing.sm), et('已同步 ${starred.length} 个吃灰仓库，AI 自动归类完成', AppTextStyles.small, max: 2)])),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm), child: Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppColors.line)),
            child: row([const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm), Expanded(child: TextField(controller: _search, onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(border: InputBorder.none, hintText: '搜模糊记忆：比如那个给照片加水印的工具', hintStyle: TextStyle(color: AppColors.inkTertiary))))]))),
      ],
      Expanded(child: starred.isEmpty
        ? Column(children: [ Expanded(child: EmptyState(emoji: '🌱', title: '还没有 Star 仓库', description: 'Star 过的仓库会自动归类到这里',
              action: PrimaryButton(label: '去发现页逛逛', expand: false, onTap: () => context.go('/discover')))), const _Examples(), ])
        : ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl), children: [
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
              for (final f in _Folder.values) SizedBox(width: (MediaQuery.sizeOf(context).width - AppSpacing.page * 2 - AppSpacing.sm) / 2,
                child: _FolderCard(meta: _folderMeta[f]!, count: counts[f]!, selected: _folder == f, onTap: () => setState(() => _folder = _folder == f ? null : f))),
            ]),
            vgap(AppSpacing.lg),
            SectionHeader(title: '最近更新 · Changelog 省流快报', subtitle: _folder == null ? '全部已 Star 仓库' : _folderMeta[_folder]!.label),
            vgap(AppSpacing.sm),
            for (final repo in list) _RepoRow(repo: repo, onTag: () => _openTagSheet(context, ref, repo)),
          ]),
      ), ]))));
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.meta, required this.count, required this.selected, required this.onTap});
  final ({String label, String sub, IconData icon, List<Color> colors}) meta;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  @override Widget build(BuildContext context) => Semantics(button: true, label: meta.label, selected: selected, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap,
      child: Container(padding: const EdgeInsets.all(AppSpacing.md), decoration: BoxDecoration(gradient: LinearGradient(colors: meta.colors), borderRadius: BorderRadius.circular(AppRadius.xl),
        border: selected ? Border.all(color: Colors.white, width: 2) : null, boxShadow: AppShadows.soft),
        child: col([ row([Icon(meta.icon, size: 20, color: Colors.white), const Spacer(), TagPill(label: '$count 个', tone: TagTone.dark, fontSize: 10)]),
          vgap(AppSpacing.md), Text(meta.label, style: AppTextStyles.bodyStrong.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
          vgap(2), Text(meta.sub, style: AppTextStyles.tiny.copyWith(color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis) ]),
      )));
}

class _RepoRow extends StatelessWidget {
  const _RepoRow({required this.repo, required this.onTag});
  final Repo repo;
  final VoidCallback onTag;
  @override Widget build(BuildContext context) => GlassCard(margin: const EdgeInsets.only(bottom: AppSpacing.sm), child: col([
    row([ et(repo.name, AppTextStyles.title, max: 1),
      row([const Icon(Icons.star_rounded, size: 13, color: AppColors.amber), hgap(3), t(formatCount(repo.stats.stars), AppTextStyles.tiny)]),
      hgap(AppSpacing.sm), t(formatRelativeTime(repo.updatedAt), AppTextStyles.tiny), ]),
    vgap(2), t(repo.titleZh, AppTextStyles.tiny, max: 1),
    vgap(AppSpacing.xs),
    for (final tag in repo.tags.take(2)) Padding(padding: const EdgeInsets.only(top: 2), child: row([Text('·', style: AppTextStyles.bodyStrong), hgap(AppSpacing.xs), t(tag, AppTextStyles.tiny)])),
    vgap(AppSpacing.sm),
    row([const Spacer(), Semantics(button: true, label: '改归类', child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTag,
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.pill)),
          child: const Text('🏷 改归类', style: TextStyle(fontSize: 10)))))]),
  ]));
}

/// 空态示例归类：仅展示种子仓库样例，标注「示例」，不可误认为已 Star。
class _Examples extends StatelessWidget {
  const _Examples();
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: col([ SectionHeader(title: '示例归类', subtitle: '仅供参考，这些仓库你还没有 Star'),
    vgap(AppSpacing.sm), Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [ for (final repo in seedRepos.take(3))
        SizedBox(width: 160, child: GlassCard(padding: const EdgeInsets.all(10), child: col([ CoverArt(repo: repo, radius: 12, height: 80), vgap(8), t(repo.name, AppTextStyles.title), vgap(4),
          const TagPill(label: '示例', fontSize: 10), ]))), ]), ]));
}
