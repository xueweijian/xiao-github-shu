import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 用 PAT 登录引导页：本版本不做网页 OAuth 跳转，引导用户在 GitHub 生成
/// Personal Access Token 后到「设置」页粘贴绑定。PAT 仅存本机、不上传、不写日志。
class OAuthConsentScreen extends ConsumerWidget {
  const OAuthConsentScreen({super.key});

  static const _steps = [
    '打开 GitHub → Settings → Developer settings → Personal access tokens',
    '生成 Token（classic），勾选 public_repo / read:user 等只读权限',
    '复制生成的 ghp_... 或 github_pat_...，到「设置」页粘贴保存',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: GradientBackground(
        colors: AppColors.authGradient,
        child: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppTopBar(title: '用 PAT 登录 GitHub', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                children: [
                  GlassCard(
                    child: col([
                      t('生成 Personal Access Token 三步', AppTextStyles.bodyStrong),
                      vgap(AppSpacing.md),
                      for (var i = 0; i < _steps.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: row([
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(11)),
                              child: Text('${i + 1}', style: AppTextStyles.tiny),
                            ),
                            hgap(AppSpacing.sm),
                            et(_steps[i], AppTextStyles.body),
                          ]),
                        ),
                      hint('只读公开仓库与 Star / 用户名信息；不会读取你的私有代码仓库。'),
                    ], align: CrossAxisAlignment.start),
                  ),
                  vgap(AppSpacing.md),
                  GlassCard(
                    child: col([
                      row([
                        const Text('🔒', style: TextStyle(fontSize: 16)),
                        hgap(6),
                        et('隐私说明', AppTextStyles.h3),
                      ]),
                      vgap(AppSpacing.sm),
                      t('PAT 仅保存在本机本地存储，不上传服务器，也不会写入日志；退出登录后即从本机清除。本版本不跳转网页 OAuth 授权页。', AppTextStyles.small),
                    ], align: CrossAxisAlignment.start),
                  ),
                  vgap(AppSpacing.xxl),
                  PrimaryButton(
                    label: '前往设置页粘贴 PAT',
                    icon: Icons.settings_rounded,
                    onTap: () => context.push('/settings'),
                  ),
                  vgap(AppSpacing.md),
                  Center(
                    child: Semantics(
                      button: true,
                      label: '取消',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.canPop() ? context.pop() : context.go('/welcome'),
                        child: Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm), child: Text('取消', style: AppTextStyles.bodyStrong)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
