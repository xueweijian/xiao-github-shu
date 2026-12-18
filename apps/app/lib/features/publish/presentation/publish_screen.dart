import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 发布项目（Tab 页）：GitHub 连接态卡 + 封面/配图 + 两种发布方式 + AI 工坊入口。
class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key});
  @override ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  final _name = TextEditingController();
  final _summary = TextEditingController();
  final _tags = TextEditingController();
  RepoCategory _category = RepoCategory.recommend;
  int _cover = 0;
  int _images = 0;

  @override void dispose() { _name.dispose(); _summary.dispose(); _tags.dispose(); super.dispose(); }

  List<String> _parseTags() => _tags.text.split(RegExp('[,，#]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  void _requireAuth() {
    final connected = ref.read(appStateProvider).githubConnected;
    if (!connected) { toast(context, '请先连接 GitHub 授权，再选择仓库'); context.push('/auth/github'); return; }
    context.push('/publish/select');
  }

  void _publish() {
    final state = ref.read(appStateProvider);
    final name = _name.text.trim();
    if (name.isEmpty) return toast(context, '先填一下项目名吧');
    final repo = ref.read(appStateProvider.notifier).publishRepo( owner: state.userLogin, name: name, titleZh: name, summaryZh: _summary.text.trim().isEmpty ? '作者还没有填写简介。' : _summary.text.trim(),
          tags: _parseTags(), );
    if (!mounted) return;
    toast(context, '已发布');
    context.push('/repo/${repo.id}');
  }

  Widget _field(TextEditingController c, String hint, {int maxLines = 1}) => TextField( controller: c, maxLines: maxLines,
        decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)), filled: true, fillColor: AppColors.surface, hintStyle: const TextStyle(color: AppColors.inkTertiary)),
      );

  @override Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 96), child: col([
              const PageHeader(title: '发布项目', subtitle: '让更多人发现你的优秀开源作品'), vgap(AppSpacing.md), _GithubCard(connected: state.githubConnected, login: state.userLogin), vgap(AppSpacing.sm),
              _EntryCard(emoji: '🔗', title: '从我的仓库选一个', subtitle: '授权后同步你的 GitHub 收藏与仓库', onTap: _requireAuth), vgap(AppSpacing.sm), _manualCard(), vgap(AppSpacing.sm),
              _EntryCard(emoji: '✨', title: 'AI 种草工坊', subtitle: '一句话生成小红书风种草文案', onTap: () => context.push('/publish/ai')), vgap(AppSpacing.md), hint('发布须知：发布后以社区分享形式公开展示，不会修改你的 GitHub 仓库。'), ]), ),
        ), ), );
  }

  Widget _manualCard() => card([ row([emojiTile('✍️'), hgap(AppSpacing.md), Expanded(child: col([t('手动填写发布', AppTextStyles.title), t('填写项目名与一句话说人话', AppTextStyles.small)]))]), vgap(AppSpacing.md),
        _field(_name, '项目名，如 my-awesome-repo'), vgap(AppSpacing.sm), _field(_summary, '一句话说人话：这个项目解决了什么痛点', maxLines: 2), vgap(AppSpacing.sm), _field(_tags, '标签，逗号分隔，如：AI, 效率工具'), vgap(AppSpacing.sm),
        _coverRow(), vgap(AppSpacing.sm), _addImage(), vgap(AppSpacing.sm),
        row([t('分类', AppTextStyles.label), hgap(AppSpacing.sm), Expanded(child: DropdownButton<RepoCategory>(value: _category, isExpanded: true, underline: const SizedBox.shrink(), items: [for (final c in RepoCategory.values) DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.label}'))], onChanged: (v) => setState(() => _category = v ?? _category)))]),
        vgap(AppSpacing.md), PrimaryButton(label: '立即发布项目', icon: Icons.rocket_launch_rounded, onTap: _publish), ]);

  Widget _coverRow() => col([ t('封面', AppTextStyles.label), vgap(AppSpacing.sm), row([for (var i = 0; i < 4; i++) ...[if (i > 0) hgap(AppSpacing.sm), _swatch(i)]]), ]);

  Widget _swatch(int i) {
    final selected = _cover == i;
    return Semantics( label: '封面$i', child: GestureDetector( onTap: () => setState(() => _cover = i), child: Container( width: 52, height: 52,
          decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[i]), borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: selected ? AppColors.brand : AppColors.line, width: selected ? 2.5 : 1)),
        ), ), );
  }

  Widget _addImage() => GestureDetector( onTap: () { setState(() => _images++); toast(context, '已添加 $_images 张图片（演示）'); }, child: Container( height: 48, alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppColors.lineStrong, width: 1)),
          child: row([const Icon(Icons.add_rounded, size: 18, color: AppColors.inkSecondary), hgap(6), t('＋ 添加图片（GIF/实拍）', AppTextStyles.small)], main: MainAxisAlignment.center), ), );
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.emoji, required this.title, required this.subtitle, required this.onTap});
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override Widget build(BuildContext context) => GlassCard( onTap: onTap,
        child: row([emojiTile(emoji), hgap(AppSpacing.md), Expanded(child: col([t(title, AppTextStyles.title), t(subtitle, AppTextStyles.small)])), const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary)]),
      );
}

class _GithubCard extends StatelessWidget {
  const _GithubCard({required this.connected, required this.login});
  final bool connected;
  final String login;
  @override Widget build(BuildContext context) => GlassCard( child: row([ emojiTile('🐙'), hgap(AppSpacing.md),
          Expanded(child: col([t(connected ? '已连接 GitHub' : '授权连接 GitHub 账号', AppTextStyles.title), t(connected ? '@$login' : '授权后即可同步收藏与仓库，自动给原仓库加星', AppTextStyles.small)])),
          connected ? Pill(label: '切换仓库', onTap: () => context.push('/publish/select')) : PrimaryButton(label: '连接 GitHub 授权', expand: false, onTap: () => context.push('/auth/github')), ]), );
}
