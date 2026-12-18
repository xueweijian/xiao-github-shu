import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 宝藏博主：只推大事、不刷屏的关注列表，可按博主订阅大事提醒。
class BloggersScreen extends ConsumerStatefulWidget {
  const BloggersScreen({super.key});
  @override ConsumerState<BloggersScreen> createState() => _BloggersScreenState();
}

class _BloggersScreenState extends ConsumerState<BloggersScreen> {
  final Set<String> _bigSubs = {};

  @override Widget build(BuildContext context) {
    final bloggers = ref.watch(bloggersProvider);
    return Scaffold( body: GradientBackground( child: SafeArea( child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [ const AppTopBar(title: '宝藏博主', showBack: true),
            Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm), child: t('只推大事，不刷屏', AppTextStyles.small)), Expanded( child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl), itemCount: bloggers.length, separatorBuilder: (_, _) => vgap(AppSpacing.md),
                itemBuilder: (_, i) => _card(bloggers[i]), ), ), ]), ), ), );
  }

  Widget _card(FollowedBlogger b) {
    final author = b.author;
    final sub = _bigSubs.contains(author.login);
    return card([ row([ AppAvatar(text: author.avatarText, colorIndex: author.colorIndex, size: 44), hgap(AppSpacing.md),
        Expanded(child: col([t(author.name, AppTextStyles.title), t('@${author.login}', AppTextStyles.tiny)], align: CrossAxisAlignment.start)),
        Pill(label: b.isFollowing ? '已关注' : '关注', selected: b.isFollowing, onTap: () => ref.read(appStateProvider.notifier).toggleFollowAuthor(author.login)), ]), vgap(AppSpacing.sm),
      t(b.tagline, AppTextStyles.body, max: 2), vgap(AppSpacing.sm), t('${b.repoCount} 个项目 · ★ ${formatCount(b.starTotal)}', AppTextStyles.tiny), vgap(AppSpacing.sm),
      GlassCard(color: AppColors.brandSoft, padding: const EdgeInsets.all(AppSpacing.sm), shadow: false, child: row([const Text('🗞', style: TextStyle(fontSize: 14)), hgap(6), et('大事：${b.bigNews}', AppTextStyles.body, max: 3)], align: CrossAxisAlignment.start)),
      Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: row([et('大事订阅', AppTextStyles.small), Switch(value: sub, activeThumbColor: AppColors.success, onChanged: (_) => setState(() => sub ? _bigSubs.remove(author.login) : _bigSubs.add(author.login)))])),
    ]);
  }
}
