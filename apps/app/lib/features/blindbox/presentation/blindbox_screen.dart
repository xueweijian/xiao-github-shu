import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 每日盲盒：开盒抖动动画 → 揭晓当日仓库。
class BlindboxScreen extends ConsumerStatefulWidget {
  const BlindboxScreen({super.key});

  @override
  ConsumerState<BlindboxScreen> createState() => _BlindboxScreenState();
}

class _BlindboxScreenState extends ConsumerState<BlindboxScreen> with TickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  bool _opened = false;
  bool _shaking = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_opened || _shaking) return;
    setState(() => _shaking = true);
    await _shake.forward();
    if (!mounted) return;
    setState(() {
      _opened = true;
      _shaking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(blindboxProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
            children: [
              const AppTopBar(title: '每日盲盒'),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: AnimatedBuilder(
                  animation: _shake,
                  builder: (context, child) {
                    final dx = _shaking ? 10 * (2 * _shake.value - 1) : 0.0;
                    return Transform.translate(offset: Offset(dx, 0), child: child);
                  },
                  child: _opened ? _RevealCard(repoId: repo.id) : _GiftCard(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!_opened)
                PrimaryButton(
                  label: _shaking ? '开盒中…' : '开盒',
                  emoji: '🎁',
                  loading: _shaking,
                  onTap: _open,
                )
              else
                Center(
                  child: Text(
                    '今日机会已用完，明天再来（或分享给朋友 +1 次）',
                    style: AppTextStyles.small,
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('盲盒规则', style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.sm),
                    Text('· 每天免费开 1 次，抽出当日推荐的开源仓库', style: AppTextStyles.small),
                    const SizedBox(height: 4),
                    Text('· 分享给朋友可额外获得 1 次机会', style: AppTextStyles.small),
                    const SizedBox(height: 4),
                    Text('· 抽中的仓库可直接进入项目详情查看 Star、部署门槛与存活率', style: AppTextStyles.small),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GiftCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 240,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: AppColors.covers[0]),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: AppShadows.floating,
      ),
      child: const Text('🎁', style: TextStyle(fontSize: 88)),
    );
  }
}

class _RevealCard extends ConsumerWidget {
  const _RevealCard({required this.repoId});

  final String repoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoProvider(repoId));
    if (repo == null) return const SizedBox.shrink();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoverArt(repo: repo, radius: AppRadius.lg, height: 150),
          const SizedBox(height: AppSpacing.md),
          Text(repo.titleZh, style: AppTextStyles.h2, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(repo.summaryZh, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.small),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: '去项目详情',
            icon: Icons.arrow_forward_rounded,
            onTap: () => context.push('/repo/${repo.id}'),
          ),
        ],
      ),
    );
  }
}
