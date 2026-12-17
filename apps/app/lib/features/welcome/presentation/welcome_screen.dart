import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';

/// 欢迎首屏：品牌引导 + 登录入口，未登录也可随便逛逛。
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  static const List<({String emoji, String label})> _sellingPoints = [
    (emoji: '🎲', label: '趣味种草'),
    (emoji: '📈', label: '涨星热榜'),
    (emoji: '🔍', label: '水军鉴定'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: GradientBackground(
        colors: AppColors.welcomeGradient,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 2),
                Center(child: _Mascot()),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  '小 github 叔 GitUncle',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.hero,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '先看效果，再逛源码',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h3,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '中国首家小红书形态开源发现社区',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.small,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final point in _sellingPoints)
                      Pill(label: point.label, emoji: point.emoji),
                  ],
                ),
                const Spacer(flex: 3),
                PrimaryButton(
                  label: '连接 GitHub 账号登录',
                  icon: Icons.link_rounded,
                  onTap: () => context.push('/auth/github'),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Semantics(
                    button: true,
                    label: '随便逛逛',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        ref.read(appStateProvider.notifier).markOnboardingSeen();
                        context.go('/discover');
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('随便逛逛', style: AppTextStyles.bodyStrong),
                            const SizedBox(width: 2),
                            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.ink),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '登录即代表同意《用户协议》和《隐私政策》',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.tiny,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Mascot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 148,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.covers[1],
        ),
        boxShadow: AppShadows.brandGlow,
      ),
      child: const Text('🐙', style: TextStyle(fontSize: 64)),
    );
  }
}
