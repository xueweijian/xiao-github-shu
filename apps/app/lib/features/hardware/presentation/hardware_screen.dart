import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/data/seed_data.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 垃圾佬 · NAS 专区：按硬件场景推荐可捡的开源项目，支持本地搜索过滤。
class HardwareScreen extends ConsumerStatefulWidget {
  const HardwareScreen({super.key});
  @override ConsumerState<HardwareScreen> createState() => _HardwareScreenState();
}

class _HardwareScreenState extends ConsumerState<HardwareScreen> {
  final _search = TextEditingController();
  String _query = '';
  int _selected = 0;

  static const _tips = [ '软路由入门：N100 四口小主机百元级起步，跑 Docker 旁路由最省心；别上来就买多核大内存。', 'NAS 入门：2 盘位群晖 / 铁威马 + 旧硬盘先练手，照片同步、文件备份优先于花哨功能。', '旧物利用：闲置安卓手机可刷 Home Assistant / 监控面板，能组网就别扔抽屉里。',
    '内存建议：跑 Docker 基础服务 8GB 起步；相册、AI 类服务建议 16GB 以上。', ];

  bool _match(String text) => text.toLowerCase().contains(_query.trim().toLowerCase());

  @override void dispose() { _search.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final all = ref.watch(hardwareScenesProvider);
    final scenes = all.where((s) => _query.trim().isEmpty || _match(s.name) || _match(s.hint) || s.repos.any((r) => _match(r.titleZh) || _match(r.name))).toList();
    final idx = scenes.isEmpty ? -1 : _selected.clamp(0, scenes.length - 1);
    final scene = idx < 0 ? null : scenes[idx];
    final repos = scene == null ? const [] : scene.repos .where((r) => _query.trim().isEmpty || _match(r.titleZh) || _match(r.name)).toList();
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - AppSpacing.page * 2 - AppSpacing.md) / 2;

    return Scaffold(backgroundColor: AppColors.bgGradient.first, body: GradientBackground(child: SafeArea(
      child: ListView(padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), children: [ const AppTopBar(title: '垃圾佬·NAS 专区'),
        const PageHeader(title: '捡垃圾也能捡出私有云', subtitle: '旧手机 / 小主机 / 树莓派，榨干每一分电费'), Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md), decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.line)), child: row([const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm),
            Expanded(child: TextField(controller: _search, onChanged: (v) => setState(() => _query = v), decoration: const InputDecoration(border: InputBorder.none, hintText: '搜索硬件场景 / 仓库名',
                hintStyle: TextStyle(color: AppColors.inkTertiary))))]))), Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [ for (var i = 0; i < scenes.length; i++)
            Pill(label: scenes[i].name, emoji: scenes[i].emoji, selected: i == idx, onTap: () => setState(() => _selected = i)), ]), if (scenes.isEmpty) ...[ vgap(AppSpacing.md),
          EmptyState(emoji: '🔍', title: '没有匹配的硬件场景', description: '换个关键词试试，或清空搜索查看全部场景。',
              action: PrimaryButton(label: '清空搜索', expand: false, onTap: () { _search.clear(); setState(() => _query = ''); })), ],
        if (scene != null) ...[ vgap(AppSpacing.md),
          row([Text(scene.emoji, style: const TextStyle(fontSize: 15)), hgap(6), Expanded(child: t(scene.hint, AppTextStyles.small, max: 2))]), vgap(AppSpacing.md),
          Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [ for (final repo in repos) SizedBox(width: cardWidth, child: RepoCard(repo: repo,
              onTap: () => context.push('/repo/${repo.id}'))), ]), ], vgap(AppSpacing.lg), GlassCard(child: col([
          row([const Text('📦', style: TextStyle(fontSize: 20)), hgap(8), t('傻瓜式下载', AppTextStyles.h3)]), vgap(6), t('不知道选哪个安装包？系统自动识别设备，一键下对版本。', AppTextStyles.small), vgap(AppSpacing.md),
          PrimaryButton(label: '进入傻瓜式下载', emoji: '📦', onTap: () => context.push('/repo/${kDownloadRepo.id}/download')), ])), vgap(AppSpacing.lg), GlassCard(child: col([
          row([const Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.amber), hgap(8), t('我该买什么', AppTextStyles.h3)]), vgap(AppSpacing.sm),
          for (final tip in _tips) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: row([t('· ', AppTextStyles.bodyStrong), Expanded(child: t(tip, AppTextStyles.small, max: 3))])), ])), ]), )));
  }
}
