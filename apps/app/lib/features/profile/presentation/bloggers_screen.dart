import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/models/models.dart';

/// 宝藏博主：只推大事、不刷屏的关注列表。
class BloggersScreen extends ConsumerWidget {
  const BloggersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bloggers = ref.watch(bloggersProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(title: '宝藏博主', showBack: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: Text('只推大事，不刷屏', style: AppTextStyles.small),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                  itemCount: bloggers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) => _BloggerCard(blogger: bloggers[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BloggerCard extends ConsumerWidget {
  const _BloggerCard({required this.blogger});

  final FollowedBlogger blogger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = blogger.author;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(text: author.avatarText, colorIndex: author.colorIndex, size: 44),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(author.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('@${author.login}', style: AppTextStyles.tiny),
                  ],
                ),
              ),
              Pill(
                label: blogger.isFollowing ? '已关注' : '关注',
                selected: blogger.isFollowing,
                onTap: () => ref.read(appStateProvider.notifier).toggleFollowAuthor(author.login),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(blogger.tagline, style: AppTextStyles.body, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${blogger.repoCount} 个项目 · ★ ${formatCount(blogger.starTotal)}',
            style: AppTextStyles.tiny,
          ),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            color: AppColors.brandSoft,
            padding: const EdgeInsets.all(AppSpacing.sm),
            shadow: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🗞', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('大事：${blogger.bigNews}', style: AppTextStyles.body, maxLines: 3, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
