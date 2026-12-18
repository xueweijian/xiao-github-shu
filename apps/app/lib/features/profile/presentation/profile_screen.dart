import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 我的主页：个人档案 + 贡献热格 + 大事订阅 + 快捷入口 + 赞过/收藏。
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const _entries = [('📝', '私密笔记', '/notes'), ('⭐', 'Star 宝库', '/star-garden'), ('📦', '下载中心', '/hardware'), ('🏆', '开源斗兽场', '/arena'), ('🔍', '平替搜索', '/alternatives'), ('🎁', '每日盲盒', '/blindbox'), ('🪪', '成分名片', '/archetype'), ('✔️', '宝藏博主', '/bloggers'), ('💬', '消息', '/messages'), ('🤝', '组队求贤', '/team-up'), ('🖥️', '可视化', '/visualizations'), ('⚙️', 'AI 端点设置', '/settings')];
  static const _subRows = [('project', '宝藏博主发新项目'), ('release', '我 Star 的项目发版'), ('hot', '关注项目冲上热榜')];
  final Map<String, bool> _subs = {'project': true, 'release': true, 'hot': true};

  @override Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final starred = ref.watch(starredReposProvider);
    final saved = ref.watch(savedReposProvider);
    final liked = ref.watch(likedReposProvider);
    final notes = ref.watch(notesProvider);
    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 96), child: col([
              _header(state), vgap(AppSpacing.md), GlassCard(child: row([ StatBlock(value: '${state.followedAuthors.length}', label: '关注'), const StatBlock(value: '1.2k', label: '粉丝'),
                StatBlock(value: '${starred.length}', label: 'Star'), StatBlock(value: '${notes.length}', label: '私人笔记'), ], main: MainAxisAlignment.spaceEvenly)), vgap(AppSpacing.md), _contribution(),
              vgap(AppSpacing.md), _favoritesRow(saved, notes), vgap(AppSpacing.md), _subscribe(), vgap(AppSpacing.md), GlassCard( padding: const EdgeInsets.all(AppSpacing.md),
                child: GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 0.95, mainAxisSpacing: AppSpacing.sm, crossAxisSpacing: AppSpacing.sm, children: [for (final e in _entries) _entryCell(e, () => context.push(e.$3))]),
              ), vgap(AppSpacing.xl), SectionHeader(title: '我赞过的', subtitle: liked.isEmpty ? '还没有点赞记录' : '${liked.length} 个项目'), vgap(AppSpacing.sm), _rail(liked, '去发现页点个赞吧'), vgap(AppSpacing.xl),
              SectionHeader(title: '我收藏的', subtitle: saved.isEmpty ? '还没有收藏项目' : '${saved.length} 个项目'), vgap(AppSpacing.sm), _rail(saved, '收藏过的仓库会出现在这里'), vgap(AppSpacing.xxl),
              Center(child: t('GitUncle v0.1.0 · Flutter', AppTextStyles.tiny)), ], align: CrossAxisAlignment.start), ), ), ), );
  }

  Widget _header(AppState state) {
    final login = state.userLogin.isEmpty ? 'geek_user' : state.userLogin;
    return row([ AppAvatar(text: state.userName, size: 64, colorIndex: 2), hgap(AppSpacing.md),
      Expanded(child: col([t(state.userName, AppTextStyles.h1), t('@$login', AppTextStyles.small)], align: CrossAxisAlignment.start)),
      if (!state.githubConnected) Pill(label: '连接 GitHub', emoji: '🔗', onTap: () => context.push('/auth/github')), ]);
  }

  Widget _favoritesRow(List<Repo> saved, List<PrivateNote> notes) => GlassCard(onTap: () => context.push('/notes'), child: row([
    emojiTile('📁', size: 40), hgap(AppSpacing.md),
    fill(col([t('我的私人笔记 & 收藏夹', AppTextStyles.title), vgap(2), t('${saved.length} 个收藏 · ${notes.length} 篇笔记', AppTextStyles.small)])),
    const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary), ]));

  Widget _subscribe() => card([ row([const Text('🗞', style: TextStyle(fontSize: 16)), hgap(6), et('只看大事反骚扰订阅', AppTextStyles.h3)]), hint('只推大事，不刷屏'), for (final (key, title) in _subRows)
          Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: row([et(title, AppTextStyles.small), Switch(value: _subs[key]!, activeThumbColor: AppColors.success, onChanged: (v) => setState(() => _subs[key] = v))])),
      ]);

  Color _heat(int index) {
    final v = (index * 37 + (index ~/ 7) * 13) % 10;
    if (v < 3) return AppColors.success.withValues(alpha: 0.12);
    return AppColors.success.withValues(alpha: 0.25 + 0.6 * v / 10);
  }

  Widget _contribution() => GlassCard(child: col([ t('🐙 连续提交 12 天 · 叔的赛博猫饱食度 100%', AppTextStyles.bodyStrong), vgap(AppSpacing.md),
        Wrap(spacing: 5, runSpacing: 5, children: [for (var i = 0; i < 35; i++) Container(width: 24, height: 24, decoration: BoxDecoration(color: _heat(i), borderRadius: BorderRadius.circular(6)))]),
        vgap(AppSpacing.md), t('本月贡献 142 commits · 击败 94% 同级开发者', AppTextStyles.tiny), ], align: CrossAxisAlignment.start));

  Widget _entryCell((String, String, String) entry, VoidCallback onTap) => Semantics( button: true, label: entry.$2, child: GestureDetector( behavior: HitTestBehavior.opaque, onTap: onTap,
          child: col([
            Container(width: 46, height: 46, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(AppRadius.lg)), child: Text(entry.$1, style: const TextStyle(fontSize: 22))),
            vgap(6), t(entry.$2, AppTextStyles.tiny), ], align: CrossAxisAlignment.center), ), );

  Widget _rail(List<Repo> repos, String emptyHint) {
    if (repos.isEmpty) return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm), child: t(emptyHint, AppTextStyles.small));
    return SizedBox( height: 168, child: ListView.separated( scrollDirection: Axis.horizontal, itemCount: repos.length, separatorBuilder: (_, _) => hgap(AppSpacing.sm), itemBuilder: (_, i) {
          final repo = repos[i];
          return SizedBox( width: 150, child: GlassCard(padding: const EdgeInsets.all(10), onTap: () => context.push('/repo/${repo.id}'), child: col([ CoverArt(repo: repo, radius: 12, height: 72),
              vgap(8), t(repo.name, AppTextStyles.title), vgap(4),
              row([const Icon(Icons.star_rounded, size: 13, color: AppColors.amber), hgap(3), Text('${repo.stats.stars}', style: AppTextStyles.tiny)]), ], align: CrossAxisAlignment.start)), );
        }, ), );
  }
}
