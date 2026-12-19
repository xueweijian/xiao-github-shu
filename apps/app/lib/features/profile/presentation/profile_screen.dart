import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 我的主页：个人档案 + 贡献热格 + 大事订阅 + 快捷入口 + 赞过/收藏。
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // 快捷入口去重：私密笔记/收藏夹走中间卡片，每日盲盒/斗兽场/平替搜索归发现页，
  // 此处只保留「我的」域内且无其他主入口的功能。
  static const _entries = [
    ('⭐', 'Star 宝库', '/star-garden'),
    ('📦', '下载中心', '/hardware'),
    ('🪪', '成分名片', '/archetype'),
    ('✔️', '宝藏博主', '/bloggers'),
    ('💬', '消息', '/messages'),
    ('🤝', '组队求贤', '/team-up'),
    ('🖥️', '可视化', '/visualizations'),
    ('⚙️', 'AI 端点设置', '/settings'),
    ('🌟', '许愿池', '/wishlist'),
    ('✍️', '发布', '/publish'),
  ];
  static const _subRows = [('project', '宝藏博主发新项目'), ('release', '我 Star 的项目发版'), ('hot', '关注项目冲上热榜')];
  final Map<String, bool> _subs = {'project': true, 'release': true, 'hot': true};

  void _onSubChanged(String key, bool value) {
    if (!ref.read(appStateProvider).isLoggedIn) {
      toast(context, '登录后可订阅大事推送');
      context.push('/settings');
      return;
    }
    setState(() => _subs[key] = value);
  }

  @override Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final starred = ref.watch(starredReposProvider);
    final saved = ref.watch(savedReposProvider);
    final liked = ref.watch(likedReposProvider);
    final notes = ref.watch(notesProvider);
    final bottomPad = 96 + MediaQuery.paddingOf(context).bottom;
    return Scaffold( body: GradientBackground( child: SafeArea( child: SingleChildScrollView( padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, bottomPad), child: col([
              _header(state), vgap(AppSpacing.md), GlassCard(child: row([ StatBlock(value: '${state.followedAuthors.length}', label: '关注'), const StatBlock(value: '—', label: '粉丝'),
                StatBlock(value: '${starred.length}', label: 'Star'), StatBlock(value: '${notes.length}', label: '私人笔记'), ], main: MainAxisAlignment.spaceEvenly)), vgap(AppSpacing.md), _contribution(state, starred.length),
              vgap(AppSpacing.md), _favoritesRow(saved, notes), vgap(AppSpacing.md), _subscribe(), vgap(AppSpacing.md), GlassCard( padding: const EdgeInsets.all(AppSpacing.md),
                child: GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 0.95, mainAxisSpacing: AppSpacing.sm, crossAxisSpacing: AppSpacing.sm, children: [for (final e in _entries) _entryCell(e, () => context.push(e.$3))]),
              ), vgap(AppSpacing.xl), SectionHeader(title: '我赞过的', subtitle: liked.isEmpty ? '还没有点赞记录' : '${liked.length} 个项目'), vgap(AppSpacing.sm), _rail(liked, '去发现页点个赞吧'), vgap(AppSpacing.xl),
              SectionHeader(title: '我收藏的', subtitle: saved.isEmpty ? '还没有收藏项目' : '${saved.length} 个项目'), vgap(AppSpacing.sm), _rail(saved, '收藏过的仓库会出现在这里'), vgap(AppSpacing.xxl),
              Center(child: t('GitUncle v0.1.0 · Flutter', AppTextStyles.tiny)), ], align: CrossAxisAlignment.start), ), ), ), );
  }

  Widget _header(AppState state) {
    final logged = state.isLoggedIn;
    return row([ AppAvatar(text: logged ? state.userName : '我', size: 64, colorIndex: 2), hgap(AppSpacing.md),
      Expanded(child: col([t(logged ? state.userName : '未登录', AppTextStyles.h1), t(logged ? '@${state.userLogin}' : '登录后同步你的 Star / 关注 / 笔记', AppTextStyles.small)], align: CrossAxisAlignment.start)),
      if (!logged) Pill(label: '登录 GitHub', emoji: '🔗', onTap: () => context.push('/settings')), ]);
  }

  Widget _favoritesRow(List<Repo> saved, List<PrivateNote> notes) => GlassCard(onTap: () => context.push('/notes'), child: row([
    emojiTile('📁', size: 40), hgap(AppSpacing.md),
    fill(col([t('我的私人笔记 & 收藏夹', AppTextStyles.title), vgap(2), t('${saved.length} 个收藏 · ${notes.length} 篇笔记', AppTextStyles.small)])),
    const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary), ]));

  Widget _subscribe() => card([ row([const Text('🗞', style: TextStyle(fontSize: 16)), hgap(6), et('只看大事反骚扰订阅', AppTextStyles.h3)]), hint('只推大事，不刷屏'), for (final (key, title) in _subRows)
          Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: row([et(title, AppTextStyles.small), Switch(value: _subs[key]!, activeThumbColor: AppColors.success, onChanged: (v) => _onSubChanged(key, v))])),
      ]);

  static const _kHeatDays = 7, _kHeatWeeks = 26, _kHeatGap = 4.0;
  static const _weekLabels = ['一', '', '三', '', '五', '', ''];

  Color _heat(int index, int seed) {
    final v = (index * 37 + (index ~/ _kHeatDays) * 13 + seed * 7) % 10;
    if (v < 3) return AppColors.success.withValues(alpha: 0.12);
    return AppColors.success.withValues(alpha: 0.25 + 0.6 * v / 10);
  }

  Widget _contribution(AppState state, int starredCount) {
    if (!state.isLoggedIn) {
      return GlassCard(child: col([
        t('贡献热力图', AppTextStyles.bodyStrong),
        vgap(AppSpacing.sm),
        t('登录后展示你的贡献热力图', AppTextStyles.small),
      ], align: CrossAxisAlignment.start));
    }

    final now = DateTime.now();
    // 每一列对应一周；按月份归组，首列挂月份标签。
    final monthOf = <int, String>{};
    for (var c = 0; c < _kHeatWeeks; c++) {
      final date = now.subtract(Duration(days: (_kHeatWeeks - 1 - c) * 7));
      final label = '${date.month}月';
      monthOf.putIfAbsent(c, () => label);
    }

    return GlassCard(child: col([
      t('贡献热力图', AppTextStyles.bodyStrong),
      vgap(AppSpacing.md),
      LayoutBuilder(builder: (context, constraints) {
        const labelWidth = 30.0;
        final cell = (constraints.maxWidth - labelWidth - 24) / _kHeatWeeks;
        final cellSize = cell.clamp(9.0, 16.0);
        return SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            SizedBox(height: 18, child: Center(child: t('', AppTextStyles.tiny, max: 1))),
            for (var d = 0; d < _kHeatDays; d++)
              SizedBox(height: cellSize + _kHeatGap, child: Center(child: t(_weekLabels[d], AppTextStyles.tiny, max: 1))),
          ]),
          hgap(AppSpacing.xs),
          for (var c = 0; c < _kHeatWeeks; c++)
            Column(children: [
              SizedBox(height: 18, child: Center(child: t(monthOf[c]!, AppTextStyles.tiny, max: 1))),
              for (var d = 0; d < _kHeatDays; d++)
                Padding(padding: EdgeInsets.only(bottom: _kHeatGap),
                  child: Container(width: cellSize, height: cellSize, decoration: BoxDecoration(color: _heat(c * _kHeatDays + d, starredCount), borderRadius: BorderRadius.circular(4)))),
            ]),
        ]));
      }),
      vgap(AppSpacing.md),
      t('示例热力图 · 同步 GitHub 后展示真实贡献', AppTextStyles.tiny),
    ], align: CrossAxisAlignment.start));
  }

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
              row([const Icon(Icons.star_rounded, size: 13, color: AppColors.amber), hgap(3), Text(formatCompactNumber(repo.stats.stars), style: AppTextStyles.tiny)]), ], align: CrossAxisAlignment.start)), );
        }, ), );
  }
}
