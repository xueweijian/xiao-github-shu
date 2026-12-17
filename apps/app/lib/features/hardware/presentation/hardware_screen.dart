import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/data/seed_data.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 垃圾佬 · NAS 专区：按硬件场景推荐可捡的开源项目
class HardwareScreen extends ConsumerStatefulWidget {
  const HardwareScreen({super.key});

  @override
  ConsumerState<HardwareScreen> createState() => _HardwareScreenState();
}

class _HardwareScreenState extends ConsumerState<HardwareScreen> {
  int _selected = 0;

  static const List<String> _buyTips = [
    '软路由入门：N100 四口小主机百元级起步，跑 Docker 旁路由最省心；别上来就买多核大内存。',
    'NAS 入门：2 盘位群晖 / 铁威马 + 旧硬盘先练手，照片同步、文件备份优先于花哨功能。',
    '旧物利用：闲置安卓手机可刷 Home Assistant / 监控面板，能组网就别扔抽屉里。',
    '内存建议：跑 Docker 基础服务 8GB 起步；相册、AI 类服务建议 16GB 以上。',
  ];

  @override
  Widget build(BuildContext context) {
    final scenes = ref.watch(hardwareScenesProvider);
    final safeIndex = scenes.isEmpty ? 0 : _selected.clamp(0, scenes.length - 1);
    final scene = scenes.isEmpty ? null : scenes[safeIndex];
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - AppSpacing.page * 2 - AppSpacing.md) / 2;

    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96),
            children: [
              const AppTopBar(title: '垃圾佬·NAS 专区'),
              const PageHeader(
                title: '捡垃圾也能捡出私有云',
                subtitle: '旧手机 / 小主机 / 树莓派，榨干每一分电费',
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (var i = 0; i < scenes.length; i++)
                    Pill(
                      label: scenes[i].name,
                      emoji: scenes[i].emoji,
                      selected: i == safeIndex,
                      onTap: () => setState(() => _selected = i),
                    ),
                ],
              ),
              if (scene != null) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Text(scene.emoji, style: const TextStyle(fontSize: 15)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(scene.hint, style: AppTextStyles.small)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final repo in scene.repos)
                      SizedBox(
                        width: cardWidth,
                        child: RepoCard(
                          repo: repo,
                          onTap: () => context.push('/repo/${repo.id}'),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('📦', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text('傻瓜式下载', style: AppTextStyles.h3),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '不知道选哪个安装包？系统自动识别设备，一键下对版本。',
                      style: AppTextStyles.small,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: '进入傻瓜式下载',
                      emoji: '📦',
                      onTap: () => context.push('/repo/${kDownloadRepo.id}/download'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.amber),
                        const SizedBox(width: 8),
                        Text('我该买什么', style: AppTextStyles.h3),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final tip in _buyTips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('· ', style: AppTextStyles.bodyStrong),
                            Expanded(
                              child: Text(tip, style: AppTextStyles.small, maxLines: 3, overflow: TextOverflow.ellipsis),
                            ),
                          ],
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
