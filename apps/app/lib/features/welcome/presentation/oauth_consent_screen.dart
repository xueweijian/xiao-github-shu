import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// GitHub OAuth 授权确认页：展示账户与权限清单，确认后写入连接态。
class OAuthConsentScreen extends ConsumerWidget {
  const OAuthConsentScreen({super.key});
  static const _perms = [ (granted: true, text: '读取你的公开仓库与 Star 列表'), (granted: true, text: '读取 GitHub 用户名与头像'), (granted: true, text: '为你的仓库生成种草文案'), (granted: false, text: '不会读取你的私有代码仓库'), ];

  @override Widget build(BuildContext context, WidgetRef ref) {
    final login = ref.watch(appStateProvider).userLogin;
    final account = login.isEmpty ? 'geek_user' : login;
    return Scaffold( body: GradientBackground(colors: AppColors.authGradient, child: SafeArea( child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppTopBar(title: 'GitHub 授权', onBack: () => context.pop()), Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
            children: [ GlassCard(child: row([ AppAvatar(text: 'G', size: 44, colorIndex: 0), hgap(AppSpacing.md), const Icon(Icons.swap_horiz_rounded, size: 20, color: AppColors.inkTertiary),
                hgap(AppSpacing.md), const Text('🐙', style: TextStyle(fontSize: 26)), hgap(AppSpacing.sm),
                col([t('@$account', AppTextStyles.title), t('GitHub OAuth App · GitUncle', AppTextStyles.small)]), ])), vgap(AppSpacing.md), GlassCard(child: col([
                t('授权内容（叔郑重承诺：不越权、不篡改）', AppTextStyles.bodyStrong), vgap(AppSpacing.md), for (final p in _perms) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: row([
                    Icon(p.granted ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 18, color: p.granted ? AppColors.success : AppColors.danger), hgap(AppSpacing.sm),
                    et(p.text, AppTextStyles.body), ])), hint('🔒 采用 GitHub 官方 Standard OAuth 2.0 协议，密码由 GitHub 处理，小 github 叔无法获取你的密码。'), ])), vgap(AppSpacing.xxl),
              PrimaryButton(label: '确认授权并登录', icon: Icons.check_circle_rounded, colors: const [Color(0xFF22C55E), Color(0xFF16A34A)],
                onTap: () { ref.read(appStateProvider.notifier).connectGithub(login: account); context.go('/discover'); }), vgap(AppSpacing.md),
              Center(child: Semantics(button: true, label: '取消授权', child: GestureDetector( behavior: HitTestBehavior.opaque, onTap: () => context.canPop() ? context.pop() : context.go('/welcome'),
                child: Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm), child: Text('取消', style: AppTextStyles.bodyStrong))))), ])), ]), )), );
  }
}
