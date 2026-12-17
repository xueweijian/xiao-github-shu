import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';

/// 傻瓜式下载：自动识别设备，按平台列出安装包，小白三步上手
class DownloadScreen extends ConsumerStatefulWidget {
  const DownloadScreen({super.key, required this.repoId});

  final String repoId;

  @override
  ConsumerState<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends ConsumerState<DownloadScreen> {
  static const List<String> _platforms = ['macOS', 'Windows', 'Linux', 'Android', 'Docker'];
  String _platform = 'macOS';

  String _versionOf(String fileName) {
    final match = RegExp(r'(\d+\.\d+\.\d+)').firstMatch(fileName);
    return match?.group(1) ?? '最新版';
  }

  Future<void> _openReleases(Repo repo) async {
    final uri = Uri.https('github.com', '/${repo.owner}/${repo.name}/releases');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // 演示环境 / 无浏览器时静默失败
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repoProvider(widget.repoId));
    if (repo == null) {
      return Scaffold(
        backgroundColor: AppColors.bgGradient.first,
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                const AppTopBar(title: '傻瓜式下载'),
                Expanded(
                  child: EmptyState(
                    emoji: '📦',
                    title: '找不到这个项目',
                    description: '项目可能已被移除，或链接已经失效。',
                    action: PrimaryButton(
                      label: '返回上一页',
                      expand: false,
                      onTap: () => context.pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final device = ref.watch(deviceProfileProvider);
    final assets = ref.watch(downloadsProvider(widget.repoId));
    final platformAssets = assets.where((a) => a.platform == _platform).toList();
    final dockerCommand =
        'docker run -d --name ${repo.name.toLowerCase()} -p 8080:8080 ${repo.owner}/${repo.name}';

    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96),
            children: [
              AppTopBar(title: '傻瓜式下载', trailing: RoundIconButton(
                icon: Icons.open_in_new_rounded,
                label: 'GitHub Releases',
                onTap: () => _openReleases(repo),
              )),
              const PageHeader(title: '一键下对版本', subtitle: '已为你跳过 18 个复杂 Release 文件，极速镜像直连'),

              // 设备识别卡
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.success),
                        const SizedBox(width: 8),
                        Text('✅ 已识别你的设备', style: AppTextStyles.bodyStrong),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _DeviceRow(label: '机型', value: device.model),
                    _DeviceRow(label: '系统', value: device.os),
                    _DeviceRow(label: '架构', value: device.arch),
                    _DeviceRow(label: '内存', value: device.ram),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 平台切换
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final p in _platforms)
                    Pill(
                      label: p,
                      selected: p == _platform,
                      onTap: () => setState(() => _platform = p),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (_platform == 'Docker')
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('暂无该平台安装包，可尝试 Docker 方式', style: AppTextStyles.bodyStrong),
                      const SizedBox(height: AppSpacing.sm),
                      Text('下面这条命令复制后在终端里执行即可拉取镜像。', style: AppTextStyles.small),
                      const SizedBox(height: AppSpacing.md),
                      _CodeBlock(command: dockerCommand),
                    ],
                  ),
                )
              else if (platformAssets.isEmpty)
                GlassCard(
                  child: Text('暂无该平台安装包，可尝试 Docker 方式', style: AppTextStyles.bodyStrong),
                )
              else
                for (final asset in platformAssets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _AssetCard(
                      asset: asset,
                      version: _versionOf(asset.fileName),
                      date: formatDate(repo.updatedAt),
                      onDownload: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('已开始下载：${asset.fileName}（演示环境不会真的下载）')),
                        );
                      },
                    ),
                  ),

              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('小白三步走', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    const _StepRow(emoji: '📥', title: '下载', body: '在上面列表里点「下载」，选对应平台的安装包。'),
                    const _StepRow(emoji: '🖱️', title: '双击 / 命令', body: 'macOS / Windows 双击安装包；Linux 在终端运行 AppImage。'),
                    const _StepRow(emoji: '🌐', title: '打开浏览器', body: '启动后自动打开本地页面，浏览器里就能直接用。'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('命令行安装', style: AppTextStyles.h3),
                        RoundIconButton(
                          icon: Icons.copy_rounded,
                          size: 36,
                          label: '复制命令',
                          onTap: () async {
                            await Clipboard.setData(ClipboardData(text: dockerCommand));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已复制安装命令')));
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _CodeBlock(command: dockerCommand),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: '打开 GitHub Releases',
                icon: Icons.open_in_new_rounded,
                colors: const [AppColors.info, AppColors.purple],
                onTap: () => _openReleases(repo),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(width: 44, child: Text(label, style: AppTextStyles.tiny)),
          Expanded(child: Text(value, style: AppTextStyles.bodyStrong)),
        ],
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({
    required this.asset,
    required this.version,
    required this.date,
    required this.onDownload,
  });

  final DownloadAsset asset;
  final String version;
  final String date;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  asset.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
              ),
              if (asset.isPrimary) const TagPill(label: '推荐', tone: TagTone.success),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: 4,
            children: [
              Text('大小 ${asset.sizeLabel}', style: AppTextStyles.small),
              Text('版本 v$version', style: AppTextStyles.small),
              Text('更新 $date', style: AppTextStyles.small),
            ],
          ),
          const SizedBox(height: 4),
          Text(asset.recommendedFor, style: AppTextStyles.tiny, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (asset.checksum != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(asset.checksum!, style: AppTextStyles.micro, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: '下载', emoji: '⬇️', height: 44, onTap: onDownload),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.emoji, required this.title, required this.body});

  final String emoji;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.label),
                Text(body, style: AppTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.command});

  final String command;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        command,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.ink),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
