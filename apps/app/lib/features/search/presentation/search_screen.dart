import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 全局智能搜索：输入即搜；空输入展示热搜标签与合集 / 平替入口。
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery.trim();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) => setState(() => _query = value.trim());

  void _fillTag(String tag) {
    _controller.text = tag;
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: tag.length));
    setState(() => _query = tag.trim());
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty ? const <Repo>[] : ref.watch(searchProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.bgGradient.first,
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: '全局智能搜索'),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.md,
                ),
                child: _SearchField(
                  controller: _controller,
                  onChanged: _onChanged,
                  onSubmitted: _onChanged,
                ),
              ),
              Expanded(
                child: _query.isEmpty
                    ? _EmptySearchView(onFill: _fillTag)
                    : results.isEmpty
                        ? _NoResultView()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              0,
                              AppSpacing.page,
                              AppSpacing.lg,
                            ),
                            itemCount: results.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final repo = results[index];
                              return _SearchRepoRow(
                                repo: repo,
                                onTap: () => context.push('/repo/${repo.id}'),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: AppRadius.input,
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: AppColors.inkTertiary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: '搜项目、关键词、一句话需求…',
                hintStyle: TextStyle(color: AppColors.inkTertiary),
                isDense: true,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: const Icon(Icons.close_rounded, size: 18, color: AppColors.inkTertiary),
            ),
        ],
      ),
    );
  }
}

class _EmptySearchView extends StatelessWidget {
  const _EmptySearchView({required this.onFill});

  final ValueChanged<String> onFill;

  static const _tags = [
    '🤖 AI 说人话',
    '⚡ 效率工具',
    '📦 垃圾佬/NAS',
    '🍎 苹果生态',
    '🎨 设计',
    '🎬 影音',
    'AI 画图',
    'NAS 相册',
    'PDF 处理',
    '本地部署',
    '开源平替',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.lg,
      ),
      children: [
        SectionHeader(title: '热搜标签', subtitle: '点选即可填入搜索框'),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final t in _tags) Pill(label: t, onTap: () => onFill(t)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: '去逛逛', subtitle: '不知道搜什么？从合集和平替入手'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: GlassCard(
                onTap: () => context.push('/collections'),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🗂️', style: TextStyle(fontSize: 22)),
                    SizedBox(height: 6),
                    Text('Awesome 宝藏合集', style: AppTextStyles.title),
                    SizedBox(height: 4),
                    Text('精选清单，按主题归类', style: AppTextStyles.small),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GlassCard(
                onTap: () => context.push('/alternatives'),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🔄', style: TextStyle(fontSize: 22)),
                    SizedBox(height: 6),
                    Text('开源平替', style: AppTextStyles.title),
                    SizedBox(height: 4),
                    Text('收费软件的免费替代', style: AppTextStyles.small),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NoResultView extends StatelessWidget {
  const _NoResultView();

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      emoji: '🔍',
      title: '没搜到匹配的项目',
      description: '换个关键词，或去许愿池提个需求',
      action: PrimaryButton(
        label: '去许愿池许愿',
        emoji: '🪙',
        expand: false,
        onTap: () => context.push('/wishlist'),
      ),
    );
  }
}

class _SearchRepoRow extends StatelessWidget {
  const _SearchRepoRow({required this.repo, required this.onTap});

  final Repo repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: CoverArt(repo: repo, radius: 10, height: 48),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(repo.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  repo.summaryZh.startsWith('AI说人话') ? repo.summaryZh : 'AI说人话：${repo.summaryZh}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.small,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 13, color: AppColors.ink),
                    const SizedBox(width: 2),
                    Text(formatCount(repo.stats.stars), style: AppTextStyles.tiny),
                    const SizedBox(width: AppSpacing.sm),
                    TagPill(label: repo.category.label, fontSize: 10),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
