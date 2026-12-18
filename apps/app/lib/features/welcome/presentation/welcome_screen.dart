import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 欢迎首屏：品牌引导 + 登录入口，未登录也可随便逛逛。
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});
  static const _points = [(emoji: '🎲', label: '趣味种草'), (emoji: '📈', label: '涨星热榜'), (emoji: '🔍', label: '水军鉴定')];

  @override Widget build(BuildContext context, WidgetRef ref) => Scaffold( body: GradientBackground( colors: AppColors.welcomeGradient, child: SafeArea( child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page), child: col([ const Spacer(flex: 2),
            Center(child: SizedBox(width: 148, height: 148, child: Stack(alignment: Alignment.center, children: [ const Text('🐙', style: TextStyle(fontSize: 64)),
              CustomPaint(size: const Size(148, 148), painter: _CatPainter()), ]))), vgap(AppSpacing.xxl), t('小 github 叔 GitUncle', AppTextStyles.hero, max: null, align: TextAlign.center),
            vgap(AppSpacing.sm), t('先看效果，再逛源码', AppTextStyles.h3, max: null, align: TextAlign.center), vgap(AppSpacing.xs), t('中国首家小红书形态开源发现社区', AppTextStyles.small, max: 2, align: TextAlign.center),
            vgap(AppSpacing.xl), Wrap(alignment: WrapAlignment.center, spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [for (final p in _points) Pill(label: p.label, emoji: p.emoji)]),
            const Spacer(flex: 3), PrimaryButton(label: '连接 GitHub 账号登录', icon: Icons.link_rounded, onTap: () => context.push('/auth/github')), vgap(AppSpacing.md),
            Center(child: Semantics(button: true, label: '随便逛逛', child: GestureDetector( behavior: HitTestBehavior.opaque,
              onTap: () { ref.read(appStateProvider.notifier).markOnboardingSeen(); context.go('/discover'); }, child: Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: row([Text('随便逛逛', style: AppTextStyles.bodyStrong), hgap(2), const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.ink)]))))), vgap(AppSpacing.md),
            t('登录即代表同意《用户协议》和《隐私政策》', AppTextStyles.tiny, max: 2, align: TextAlign.center), vgap(AppSpacing.md), ], align: CrossAxisAlignment.stretch), ), ), ), );
}

/// 纯几何形状绘制的猫叔插画（emoji 作为兜底衬在底层）。
class _CatPainter extends CustomPainter {
  static const _stripes = [AppColors.brand, AppColors.flame, AppColors.amber, AppColors.success, AppColors.info, AppColors.purple];
  @override void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 - 10);
    final head = Paint()..color = AppColors.ink;
    final ears = Path() ..moveTo(c.dx - 30, c.dy - 16)..lineTo(c.dx - 26, c.dy - 42)..lineTo(c.dx - 8, c.dy - 25)..close()
      ..moveTo(c.dx + 30, c.dy - 16)..lineTo(c.dx + 26, c.dy - 42)..lineTo(c.dx + 8, c.dy - 25)..close();
    canvas.drawPath(ears, head); canvas.drawCircle(c, 38, head);
    final eye = Paint()..color = AppColors.surface, pupil = Paint()..color = AppColors.ink;
    for (final dx in [-15.0, 15.0]) {
      canvas.drawCircle(Offset(c.dx + dx, c.dy - 4), 10, eye);
      canvas.drawCircle(Offset(c.dx + dx, c.dy - 4), 4, pupil);
    }
    final bookY = c.dy + 26;
    for (var i = 0; i < _stripes.length; i++) {
      canvas.drawRect(Rect.fromLTWH(c.dx - 27 + i * 9, bookY, 8, 16), Paint()..color = _stripes[i]);
    }
  }
  @override bool shouldRepaint(_) => false;
}
