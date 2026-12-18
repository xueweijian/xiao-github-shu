import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/ai/providers.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 发布项目（Tab 页）：GitHub 连接态卡 + 封面/配图 + 两种发布方式 + AI 工坊入口。
///
/// 文本类 AI（种草工坊）遵循用户拍板的约定：**未配置 LLM 端点 → 功能入口不存在**
/// （不是置灰、不是 disabled、不返回本地模板假装 AI）；只有 `isAvailable` 为真才渲染入口卡。
/// 封面生图默认走免 Key 的 Pollinations provider（`isAvailable` 恒真），失败由服务层回退渐变封面。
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

  /// AI 封面生成中：防重复点击；生成成功后记录远端 URL，失败保持渐变选中态。
  bool _loadingCover = false;
  String? _aiCoverUrl;
  bool _coverAvailable = true;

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

  /// 用「项目名 + 简介（若已填）」拼 prompt 调封面服务；远端 URL 展示在封面行并作为选中封面，
  /// 失败回退渐变封面并提示，全程不抛异常。
  Future<void> _generateCover() async {
    if (_loadingCover) return;
    final name = _name.text.trim();
    final summary = _summary.text.trim();
    if (name.isEmpty) { toast(context, '先填一下项目名，再生成 AI 封面'); return; }
    final prompt = summary.isEmpty ? name : '$name：$summary';
    setState(() => _loadingCover = true);
    try {
      final result = await ref.read(coverImageServiceProvider).generate(prompt);
      if (!mounted) return;
      if (result.isRemote && result.url != null) {
        setState(() => _aiCoverUrl = result.url);
      } else {
        toast(context, '封面生成失败，已回退渐变封面');
      }
    } catch (_) {
      if (!mounted) return;
      toast(context, '封面生成失败，已回退渐变封面');
    } finally {
      if (mounted) setState(() => _loadingCover = false);
    }
  }

  Widget _field(TextEditingController c, String hint, {int maxLines = 1}) => TextField( controller: c, maxLines: maxLines,
        decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)), filled: true, fillColor: AppColors.surface, hintStyle: const TextStyle(color: AppColors.inkTertiary)),
      );

  @override Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    // 未配置 LLM 时「AI 种草工坊」入口完全不渲染（用户拍板：没有 Key 就没有这个功能）。
    final aiAvailable = ref.watch(aiCopyServiceProvider).isAvailable;
    _coverAvailable = ref.watch(coverImageServiceProvider).isAvailable;
    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 96), child: col([
              const PageHeader(title: '发布项目', subtitle: '让更多人发现你的优秀开源作品'), vgap(AppSpacing.md), _GithubCard(connected: state.githubConnected, login: state.userLogin), vgap(AppSpacing.sm),
              _EntryCard(emoji: '🔗', title: '从我的仓库选一个', subtitle: '授权后同步你的 GitHub 收藏与仓库', onTap: _requireAuth), vgap(AppSpacing.sm), _manualCard(), vgap(AppSpacing.sm),
              if (aiAvailable) ...[
                _EntryCard(emoji: '✨', title: 'AI 种草工坊', subtitle: '一句话生成小红书风种草文案', onTap: () => context.push('/publish/ai')), vgap(AppSpacing.md),
              ],
              hint('发布须知：发布后以社区分享形式公开展示，不会修改你的 GitHub 仓库。'), ]), ),
        ), ), );
  }

  Widget _manualCard() => card([ row([emojiTile('✍️'), hgap(AppSpacing.md), Expanded(child: col([t('手动填写发布', AppTextStyles.title), t('填写项目名与一句话说人话', AppTextStyles.small)]))]), vgap(AppSpacing.md),
        _field(_name, '项目名，如 my-awesome-repo'), vgap(AppSpacing.sm), _field(_summary, '一句话说人话：这个项目解决了什么痛点', maxLines: 2), vgap(AppSpacing.sm), _field(_tags, '标签，逗号分隔，如：AI, 效率工具'), vgap(AppSpacing.sm),
        if (_coverAvailable) _coverRow(), vgap(AppSpacing.sm), _addImage(), vgap(AppSpacing.sm),
        row([t('分类', AppTextStyles.label), hgap(AppSpacing.sm), Expanded(child: DropdownButton<RepoCategory>(value: _category, isExpanded: true, underline: const SizedBox.shrink(), items: [for (final c in RepoCategory.values) DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.label}'))], onChanged: (v) => setState(() => _category = v ?? _category)))]),
        vgap(AppSpacing.md), PrimaryButton(label: '立即发布项目', icon: Icons.rocket_launch_rounded, onTap: _publish), ]);

  Widget _coverRow() => col([ t('封面', AppTextStyles.label), vgap(AppSpacing.sm), row([
        for (var i = 0; i < 4; i++) ...[if (i > 0) hgap(AppSpacing.sm), _swatch(i)],
      ]), vgap(AppSpacing.sm), _aiCoverTile(), ]);

  Widget _swatch(int i) {
    final selected = _aiCoverUrl == null && _cover == i;
    return Semantics( label: '封面$i', child: GestureDetector( onTap: () => setState(() { _cover = i; _aiCoverUrl = null; }), child: Container( width: 52, height: 52,
          decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[i]), borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: selected ? AppColors.brand : AppColors.line, width: selected ? 2.5 : 1)),
        ), ), );
  }

  Widget _gradientTile(int i) => Container( width: 36, height: 36, decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[i]), borderRadius: BorderRadius.circular(AppRadius.md)));

  Widget _aiCoverTile() {
    final url = _aiCoverUrl;
    return Semantics( label: 'AI 生成封面', child: GestureDetector( key: const ValueKey('ai-cover-tile'), onTap: _generateCover, child: Container( height: 48, alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppColors.lineStrong, width: 1)),
          child: row([
            if (url != null) ...[ ClipRRect(borderRadius: BorderRadius.circular(AppRadius.sm), child: Image.network(url, width: 36, height: 36, fit: BoxFit.cover, errorBuilder: (_, _, _) => _gradientTile(0))), hgap(8)],
            _loadingCover
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.brand))
                : Icon(url == null ? Icons.auto_awesome_rounded : Icons.refresh_rounded, size: 18, color: AppColors.brand),
            hgap(6), t(url == null ? '✨ AI 生成封面' : '✨ 重新生成 AI 封面', AppTextStyles.small),
          ], main: MainAxisAlignment.center),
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
