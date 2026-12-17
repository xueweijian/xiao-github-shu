import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';

/// 发布项目（Tab 页）：GitHub 连接态卡 + 两种发布方式 + AI 种草工坊入口。
class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key});

  @override
  ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  final _name = TextEditingController();
  final _summary = TextEditingController();
  final _tags = TextEditingController();
  RepoCategory _category = RepoCategory.recommend;

  @override
  void dispose() {
    _name.dispose();
    _summary.dispose();
    _tags.dispose();
    super.dispose();
  }

  List<String> _parseTags() => _tags.text
      .split(RegExp('[,，#]'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  void _requireAuth() {
    final connected = ref.read(appStateProvider).githubConnected;
    if (!connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先连接 GitHub 授权，再选择仓库')),
      );
      context.push('/auth/github');
      return;
    }
    context.push('/publish/select');
  }

  void _publish() {
    final state = ref.read(appStateProvider);
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('先填一下项目名吧')));
      return;
    }
    final repo = ref.read(appStateProvider.notifier).publishRepo(
          owner: state.userLogin,
          name: name,
          titleZh: name,
          summaryZh: _summary.text.trim().isEmpty ? '作者还没有填写简介。' : _summary.text.trim(),
          tags: _parseTags(),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已发布')));
    context.push('/repo/${repo.id}');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final connected = state.githubConnected;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(title: '发布项目', subtitle: '让更多人发现你的优秀开源作品'),
                _GithubCard(connected: connected, login: state.userLogin),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  onTap: _requireAuth,
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.brandSoft,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: const Text('🔗', style: TextStyle(fontSize: 22)),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('从我的仓库选一个', style: AppTextStyles.title),
                            const SizedBox(height: 2),
                            Text('授权后同步你的 GitHub 收藏与仓库', style: AppTextStyles.small),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.purpleSoft,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: const Text('✍️', style: TextStyle(fontSize: 22)),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('手动填写发布', style: AppTextStyles.title),
                                const SizedBox(height: 2),
                                Text('填写项目名与一句话说人话', style: AppTextStyles.small),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _name,
                        decoration: const InputDecoration(
                          hintText: '项目名，如 my-awesome-repo',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.input,
                            borderSide: BorderSide(color: AppColors.line),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          hintStyle: TextStyle(color: AppColors.inkTertiary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _summary,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: '一句话说人话：这个项目解决了什么痛点',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.input,
                            borderSide: BorderSide(color: AppColors.line),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          hintStyle: TextStyle(color: AppColors.inkTertiary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _tags,
                        decoration: const InputDecoration(
                          hintText: '标签，逗号分隔，如：AI, 效率工具',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.input,
                            borderSide: BorderSide(color: AppColors.line),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          hintStyle: TextStyle(color: AppColors.inkTertiary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Text('分类', style: AppTextStyles.label),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: DropdownButton<RepoCategory>(
                              value: _category,
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              items: [
                                for (final c in RepoCategory.values)
                                  DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.label}')),
                              ],
                              onChanged: (v) => setState(() => _category = v ?? _category),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PrimaryButton(label: '立即发布项目', icon: Icons.rocket_launch_rounded, onTap: _publish),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                GlassCard(
                  onTap: () => context.push('/publish/ai'),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.brandSoft,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: const Text('✨', style: TextStyle(fontSize: 22)),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AI 种草工坊', style: AppTextStyles.title),
                            const SizedBox(height: 2),
                            Text('一句话生成小红书风种草文案', style: AppTextStyles.small),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Text(
                    '发布须知：发布后以社区分享形式公开展示，不会修改你的 GitHub 仓库。',
                    style: AppTextStyles.tiny,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GithubCard extends StatelessWidget {
  const _GithubCard({required this.connected, required this.login});

  final bool connected;
  final String login;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Text('🐙', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(connected ? '已连接 GitHub' : '授权连接 GitHub 账号', style: AppTextStyles.title),
                const SizedBox(height: 2),
                Text(
                  connected ? '@$login' : '授权后即可同步收藏与仓库，自动给原仓库加星',
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
          if (connected)
            Pill(label: '切换仓库', onTap: () => context.push('/publish/select'))
          else
            PrimaryButton(
              label: '连接 GitHub 授权',
              expand: false,
              onTap: () => context.push('/auth/github'),
            ),
        ],
      ),
    );
  }
}
