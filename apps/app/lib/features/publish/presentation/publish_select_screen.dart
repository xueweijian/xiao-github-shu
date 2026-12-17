import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';

/// 示例仓库（本文件内静态数据，接入真实授权后替换为 GitHub 同步列表）。
class _DemoRepo {
  const _DemoRepo({
    required this.name,
    required this.description,
    required this.language,
    required this.stars,
  });

  final String name;
  final String description;
  final String language;
  final int stars;
}

const List<_DemoRepo> _demoRepos = [
  _DemoRepo(
    name: 'scrcpy',
    description: '电脑反向控制安卓设备，低延迟投屏，开源神器。',
    language: 'Java',
    stars: 94200,
  ),
  _DemoRepo(
    name: 'my-awesome-cli',
    description: '命令行待办清单，支持快捷键与本地同步。',
    language: 'TypeScript',
    stars: 1286,
  ),
  _DemoRepo(
    name: 'photo-watermark',
    description: '批量给照片加徕卡水印，保留 EXIF，免费离线。',
    language: 'Python',
    stars: 864,
  ),
  _DemoRepo(
    name: 'term-pet',
    description: '终端里养一只催你写代码的电子宠物，Rust 编写。',
    language: 'Rust',
    stars: 342,
  ),
];

/// 选择我的仓库：单选后带参数进入 AI 种草工坊。
class PublishSelectScreen extends ConsumerStatefulWidget {
  const PublishSelectScreen({super.key});

  @override
  ConsumerState<PublishSelectScreen> createState() => _PublishSelectScreenState();
}

class _PublishSelectScreenState extends ConsumerState<PublishSelectScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final connected = ref.watch(appStateProvider.select((s) => s.githubConnected));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: '选择我的仓库'),
              Expanded(
                child: connected ? _buildList() : _buildAuthHint(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthHint() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('还没有连接 GitHub', style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.sm),
              Text('授权后才能拉取你名下的仓库并选择发布。', style: AppTextStyles.small),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: '去授权',
                icon: Icons.link_rounded,
                onTap: () => context.push('/auth/github'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.lg),
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemCount: _demoRepos.length,
            itemBuilder: (context, index) {
              final repo = _demoRepos[index];
              final selected = _selected == repo.name;
              return GlassCard(
                onTap: () => setState(() => _selected = repo.name),
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.brand : AppColors.lineStrong,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(repo.name, style: AppTextStyles.title),
                          const SizedBox(height: 2),
                          Text(repo.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              TagPill(label: repo.language, fontSize: 10),
                              const SizedBox(width: AppSpacing.sm),
                              const Icon(Icons.star_rounded, size: 12, color: AppColors.amber),
                              const SizedBox(width: 3),
                              Text(formatCount(repo.stars), style: AppTextStyles.tiny),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.lg),
          child: PrimaryButton(
            label: '下一步：AI 生成种草文案',
            icon: Icons.auto_awesome_rounded,
            onTap: _selected == null
                ? null
                : () => context.push('/publish/ai?repo=${Uri.encodeComponent(_selected!)}'),
          ),
        ),
      ],
    );
  }
}
