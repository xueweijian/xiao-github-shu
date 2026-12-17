import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';

/// GitHub OAuth 授权确认页：展示账户与权限清单，确认后写入连接态。
class OAuthConsentScreen extends ConsumerWidget {
  const OAuthConsentScreen({super.key});

  static const List<({bool granted, String text})> _permissions = [
    (granted: true, text: '读取你的公开仓库与 Star 列表'),
    (granted: true, text: '读取 GitHub 用户名与头像'),
    (granted: true, text: '为你的仓库生成种草文案'),
    (granted: false, text: '不会读取你的私有代码仓库'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final login = state.userLogin.isEmpty ? 'geek_user' : state.userLogin;

    return Scaffold(
      body: GradientBackground(
        colors: AppColors.authGradient,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(
                title: 'GitHub 授权',
                onBack: () => context.pop(),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                  children: [
                    GlassCard(
                      child: Row(
                        children: [
                          AppAvatar(text: login, size: 48, colorIndex: 1),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('@$login', style: AppTextStyles.title),
                                const SizedBox(height: 2),
                                Text('GitHub OAuth App · GitUncle', style: AppTextStyles.small),
                              ],
                            ),
                          ),
                          const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.inkTertiary),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('授权内容（叔郑重承诺：不越权、不篡改）', style: AppTextStyles.bodyStrong),
                          const SizedBox(height: AppSpacing.md),
                          for (final perm in _permissions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.md),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    perm.granted ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                    size: 18,
                                    color: perm.granted ? AppColors.success : AppColors.danger,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(perm.text, style: AppTextStyles.body),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '🔒 采用 GitHub 官方 Standard OAuth 2.0 协议，密码由 GitHub 处理，小 github 叔无法获取你的密码。',
                            style: AppTextStyles.tiny,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    PrimaryButton(
                      label: '确认授权并登录',
                      icon: Icons.check_circle_rounded,
                      colors: const [Color(0xFF22C55E), Color(0xFF16A34A)],
                      onTap: () {
                        ref.read(appStateProvider.notifier).connectGithub(login: login);
                        context.go('/discover');
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Semantics(
                        button: true,
                        label: '取消授权',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/welcome');
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                            child: Text('取消', style: AppTextStyles.bodyStrong),
                          ),
                        ),
                      ),
                    ),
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
