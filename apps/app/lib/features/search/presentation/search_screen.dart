import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/api/repo_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 全局智能搜索：输入即搜；空输入展示热搜标签、社区求助广场与合集 / 平替入口。
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  String _query = '';
  static const _tags = ['🤖 AI 说人话', '⚡ 效率工具', '📦 垃圾佬/NAS', '🍎 苹果生态', '🎨 设计', '🎬 影音', 'AI 画图', 'NAS 相册', 'PDF 处理', '本地部署', '开源平替'];
  static const _helps = [('📷', '摄影师阿飞', '求推荐 Mac 上超轻量免费录屏软件？', 30), ('🗄', '后端阿凯', '有没有本地部署的 NAS 相册替代方案？', 50), ('📄', '设计小周', '求一个 PDF 合并拆分的开源工具', 20)];
  @override void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery.trim();
  }
  @override void dispose() { _controller.dispose(); super.dispose(); }
  void _onChanged(String value) => setState(() => _query = value.trim());
  void _fillTag(String tag) {
    _controller.text = tag;
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: tag.length));
    setState(() => _query = tag.trim());
  }
  @override Widget build(BuildContext context) {
    // 本地结果先行；远端到达且成功后升级，失败 / 空回退本地。
    final localResults = _query.isEmpty ? const <Repo>[] : ref.watch(searchProvider(_query));
    final remoteFeed = ref.watch(searchRemoteProvider(_query)).value;
    final results = (remoteFeed != null && remoteFeed.isRemote) ? remoteFeed.repos : localResults;
    return Scaffold( body: GradientBackground( child: SafeArea( child: Column(children: [ const AppTopBar(title: '全局智能搜索'), Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md), child: _field(), ), Expanded( child: Column(children: [
                  if (_query.isNotEmpty) _SearchSourceRow(feed: remoteFeed, onRetry: () => ref.invalidate(searchRemoteProvider(_query))),
                  Expanded(child: _query.isEmpty ? _emptyView(context)
                  : results.isEmpty ? EmptyState( emoji: '🔍', title: '没搜到匹配的项目', description: '换个关键词，或去许愿池提个需求',
                          action: PrimaryButton(label: '去许愿池许愿', emoji: '🪙', expand: false, onTap: () => context.push('/wishlist')), ) : ListView.separated(
                          padding: EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), itemCount: results.length, separatorBuilder: (_, _) => vgap(AppSpacing.sm),
                          itemBuilder: (_, i) => _SearchRepoRow(repo: results[i], onTap: () => context.push('/repo/${results[i].id}')), ), ), ]), ), ]), ), ), );
  }
  Widget _field() => Container( height: 48, padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.92), borderRadius: AppRadius.input, border: Border.all(color: AppColors.line)), child: row([
          const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary), hgap(AppSpacing.sm), Expanded( child: TextField( controller: _controller, onChanged: _onChanged,
              onSubmitted: _onChanged, textInputAction: TextInputAction.search,
              decoration: const InputDecoration(border: InputBorder.none, hintText: '搜项目、关键词、一句话需求…', hintStyle: TextStyle(color: AppColors.inkTertiary), isDense: true), ), ),
          if (_controller.text.isNotEmpty) GestureDetector(onTap: () { _controller.clear(); _onChanged(''); }, child: const Icon(Icons.close_rounded, size: 18, color: AppColors.inkTertiary)), ]), );
  Widget _emptyView(BuildContext context) => SingleChildScrollView( padding: EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), child: col([
          SectionHeader(title: '热搜标签', subtitle: '点选即可填入搜索框'), vgap(AppSpacing.sm),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [for (final tag in _tags) Pill(label: tag, onTap: () => _fillTag(tag))]), vgap(AppSpacing.lg),
          SectionHeader(title: '社区求助广场', subtitle: '别人的需求，也许正好是你的拿手项目'), vgap(AppSpacing.sm), for (final h in _helps) ...[ card([
              row([Text(h.$1, style: const TextStyle(fontSize: 16)), hgap(6), et(h.$2, AppTextStyles.title)]), vgap(AppSpacing.sm), t(h.$3, AppTextStyles.small, max: 2), vgap(AppSpacing.sm),
              row([Text('🔥 悬赏 ¥${h.$4}', style: AppTextStyles.tiny.copyWith(color: AppColors.brandDeep)), const Spacer()]),
            ]), vgap(AppSpacing.sm), ], SectionHeader(title: '去逛逛', subtitle: '不知道搜什么？从合集和平替入手'), vgap(AppSpacing.sm), row([
            Expanded(child: GlassCard(onTap: () => context.push('/collections'), padding: const EdgeInsets.all(AppSpacing.md), child: col([Text('🗂️', style: const TextStyle(fontSize: 22)), vgap(6), t('Awesome 宝藏合集', AppTextStyles.title), vgap(4), t('精选清单，按主题归类', AppTextStyles.small)], align: CrossAxisAlignment.start))),
            hgap(AppSpacing.sm),
            Expanded(child: GlassCard(onTap: () => context.push('/alternatives'), padding: const EdgeInsets.all(AppSpacing.md), child: col([Text('🔄', style: const TextStyle(fontSize: 22)), vgap(6), t('开源平替', AppTextStyles.title), vgap(4), t('收费软件的免费替代', AppTextStyles.small)], align: CrossAxisAlignment.start))),
          ]), ], align: CrossAxisAlignment.start), );
}

/// 搜索来源行：远端成功标「GitHub 实时」，兜底标「本地种子兜底」；兜底时附失败原因小字与重试按钮。
class _SearchSourceRow extends StatelessWidget {
  const _SearchSourceRow({required this.feed, required this.onRetry});
  final RepoFeedResult? feed;
  final VoidCallback onRetry;

  @override Widget build(BuildContext context) {
    if (feed == null) return const SizedBox.shrink();
    final isRemote = feed!.isRemote;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: col([
        row([
          TagPill(label: isRemote ? 'GitHub 实时' : '本地种子兜底', tone: isRemote ? TagTone.success : TagTone.neutral),
          const Spacer(),
          if (!isRemote && feed!.error != null) Pill(label: '重试', icon: Icons.refresh_rounded, onTap: onRetry, fontSize: 12),
        ]),
        if (!isRemote && feed!.error != null) ...[vgap(4), t(feed!.error!, AppTextStyles.tiny, max: 2)],
      ], align: CrossAxisAlignment.start),
    );
  }
}

class _SearchRepoRow extends StatelessWidget {
  const _SearchRepoRow({required this.repo, required this.onTap});
  final Repo repo;
  final VoidCallback onTap;
  @override Widget build(BuildContext context) {
    final summary = repo.summaryZh.startsWith('AI说人话') ? repo.summaryZh : 'AI说人话：${repo.summaryZh}';
    return GlassCard( onTap: onTap, padding: const EdgeInsets.all(AppSpacing.md), child: row([ SizedBox(width: 64, child: CoverArt(repo: repo, radius: 10, height: 72)), hgap(AppSpacing.sm),
        Expanded(child: col([ t(repo.name, AppTextStyles.title), vgap(2), t(summary, AppTextStyles.small, max: 2), vgap(6),
          Wrap(spacing: 6, runSpacing: 6, children: [const Icon(Icons.star_rounded, size: 13, color: AppColors.ink), hgap(2), Text(formatCount(repo.stats.stars), style: AppTextStyles.tiny), hgap(AppSpacing.sm), TagPill(label: repo.category.label, fontSize: 10)]),
        ], align: CrossAxisAlignment.start)), ], align: CrossAxisAlignment.start), );
  }
}
