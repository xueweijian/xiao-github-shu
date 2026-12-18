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
import '../../../core/widgets/ui.dart';

/// 傻瓜式下载：自动识别设备，按平台列出安装包，小白三步上手
class DownloadScreen extends ConsumerStatefulWidget {
  const DownloadScreen({super.key, required this.repoId});
  final String repoId;
  @override ConsumerState<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends ConsumerState<DownloadScreen> {
  static const _platforms = ['macOS', 'Windows', 'Linux', 'Android', 'Docker'];
  String _platform = 'macOS';

  String _versionOf(String fileName) => RegExp(r'(\d+\.\d+\.\d+)').firstMatch(fileName)?.group(1) ?? '最新版';

  Future<void> _openReleases(Repo repo) async {
    final uri = Uri.https('github.com', '/${repo.owner}/${repo.name}/releases');
    try { await launchUrl(uri, mode: LaunchMode.externalApplication); } catch (_) { /* 演示环境静默失败 */ }
  }

  @override Widget build(BuildContext context) {
    final repo = ref.watch(repoProvider(widget.repoId));
    if (repo == null) {
      return Scaffold(backgroundColor: AppColors.bgGradient.first, body: GradientBackground( child: SafeArea(child: Column(children: [ const AppTopBar(title: '傻瓜式下载'),
        Expanded(child: EmptyState(emoji: '📦', title: '找不到这个项目', description: '项目可能已被移除，或链接已经失效。', action: PrimaryButton(label: '返回上一页', expand: false, onTap: () => context.pop()))), ]))));
    }

    final device = ref.watch(deviceProfileProvider);
    final assets = ref.watch(downloadsProvider(widget.repoId));
    final primary = assets.isEmpty ? null : assets.firstWhere((a) => a.isPrimary, orElse: () => assets.first);
    final platformAssets = assets.where((a) => a.platform == _platform).toList();
    final dockerCommand = 'docker run -d --name ${repo.name.toLowerCase()} -p 8080:8080 ${repo.owner}/${repo.name}';

    return Scaffold(backgroundColor: AppColors.bgGradient.first, body: GradientBackground(child: SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 96), children: [ AppTopBar(title: '傻瓜式下载', trailing: RoundIconButton(
          icon: Icons.open_in_new_rounded, label: 'GitHub Releases', onTap: () => _openReleases(repo))), const PageHeader(title: '一键下对版本', subtitle: '已为你跳过 18 个复杂 Release 文件，极速镜像直连'),
        PrimaryButton(label: '点这一个下载就对了（v${primary == null ? '最新版' : _versionOf(primary.fileName)} · 国内高速镜像）', icon: Icons.download_rounded, colors: const [Color(0xFF22C55E), Color(0xFF16A34A)],
          onTap: () => toast(context, '已开始下载：${primary?.fileName ?? repo.fullName}（演示环境不会真的下载）')), vgap(AppSpacing.lg), GlassCard(child: col([
          row([const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.success), hgap(8), t('✅ 已识别你的设备', AppTextStyles.bodyStrong)]), vgap(AppSpacing.sm),
          _DeviceRow(label: '机型', value: device.model), _DeviceRow(label: '系统', value: device.os), _DeviceRow(label: '架构', value: device.arch), _DeviceRow(label: '内存', value: device.ram), ])),
        vgap(AppSpacing.lg), Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final p in _platforms) Pill(label: p, selected: p == _platform, onTap: () => setState(() => _platform = p)), ]), vgap(AppSpacing.md), if (_platform == 'Docker') GlassCard(child: col([
            t('暂无该平台安装包，可尝试 Docker 方式', AppTextStyles.bodyStrong), vgap(AppSpacing.sm), t('下面这条命令复制后在终端里执行即可拉取镜像。', AppTextStyles.small), vgap(AppSpacing.md), _CodeBlock(command: dockerCommand), ]))
        else if (platformAssets.isEmpty) GlassCard(child: t('暂无该平台安装包，可尝试 Docker 方式', AppTextStyles.bodyStrong)) else for (final asset in platformAssets)
            Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: _AssetCard( asset: asset, version: _versionOf(asset.fileName), date: formatDate(repo.updatedAt),
              onDownload: () => toast(context, '已开始下载：${asset.fileName}（演示环境不会真的下载）'))), vgap(AppSpacing.lg), GlassCard(child: col([ t('小白三步走', AppTextStyles.h3), vgap(AppSpacing.sm),
          const _StepRow(emoji: '📥', title: '下载', body: '在上面列表里点「下载」，选对应平台的安装包。'), const _StepRow(emoji: '🖱️', title: '双击 / 命令', body: 'macOS / Windows 双击安装包；Linux 在终端运行 AppImage。'),
          const _StepRow(emoji: '🌐', title: '打开浏览器', body: '启动后自动打开本地页面，浏览器里就能直接用。'), ])), vgap(AppSpacing.lg), GlassCard(child: col([
          row([et('命令行安装', AppTextStyles.h3), RoundIconButton(icon: Icons.copy_rounded, size: 36, label: '复制命令',
            onTap: () { Clipboard.setData(ClipboardData(text: dockerCommand)); toast(context, '已复制安装命令'); })]), vgap(AppSpacing.sm), _CodeBlock(command: dockerCommand), ])), vgap(AppSpacing.lg),
        PrimaryButton(label: '打开 GitHub Releases', icon: Icons.open_in_new_rounded, colors: const [AppColors.info, AppColors.purple], onTap: () => _openReleases(repo)), ]), )));
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.label, required this.value});
  final String label;
  final String value;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 4), child: row([
    SizedBox(width: 44, child: t(label, AppTextStyles.tiny)), Expanded(child: t(value, AppTextStyles.bodyStrong)), ]));
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.asset, required this.version, required this.date, required this.onDownload});
  final DownloadAsset asset;
  final String version;
  final String date;
  final VoidCallback onDownload;

  @override Widget build(BuildContext context) => GlassCard(child: col([ row([et(asset.fileName, AppTextStyles.bodyStrong), if (asset.isPrimary) const TagPill(label: '推荐', tone: TagTone.success)]),
    vgap(6), Wrap(spacing: AppSpacing.md, runSpacing: 4, children: [ t('大小 ${asset.sizeLabel}', AppTextStyles.small), t('版本 v$version', AppTextStyles.small), t('更新 $date', AppTextStyles.small)]),
    vgap(4), t(asset.recommendedFor, AppTextStyles.tiny, max: 2), if (asset.checksum != null) Padding(padding: const EdgeInsets.only(top: 4), child: t(asset.checksum!, AppTextStyles.micro)),
    vgap(AppSpacing.md), PrimaryButton(label: '下载', emoji: '⬇️', height: 44, onTap: onDownload), ]));
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.emoji, required this.title, required this.body});
  final String emoji;
  final String title;
  final String body;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: row([ Text(emoji, style: const TextStyle(fontSize: 16)), hgap(8),
    Expanded(child: col([t(title, AppTextStyles.label), t(body, AppTextStyles.small, max: 2)])), ]));
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.command});
  final String command;
  @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: AppColors.surfaceSunken, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Text(command, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.ink), maxLines: 2, overflow: TextOverflow.ellipsis));
}
