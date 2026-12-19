import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

// 项目体检：总分环 + 同类对比 + 检查项 + 协议与维护建议。
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key, required this.repoId});
  final String repoId;

  @override Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(healthReportProvider(repoId));
    final repo = ref.watch(repoProvider(repoId));
    if (report == null) {
      return Scaffold(body: GradientBackground(child: SafeArea(child: Column(children: [ const AppTopBar(title: '项目体检'),
        const Expanded(child: EmptyState(emoji: '🩺', title: '暂无体检报告', description: '这个仓库还没有生成体检单。')), ]))));
    }
    final passed = report.checks.where((c) => c.passed).length;
    final score = report.checks.isEmpty ? 0 : (passed / report.checks.length * 100).round();
    const median = 68;
    final riskColor = switch (report.licenseRisk) {
      'low' => AppColors.success, 'medium' => AppColors.amber, _ => AppColors.danger, };

    return Scaffold(body: GradientBackground(child: SafeArea(child: Column(children: [ const AppTopBar(title: '项目体检 · 水军照妖镜'), Expanded(child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96), children: [ card([row([
            SizedBox(width: 110, height: 110, child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(value: score / 100, strokeWidth: 10, color: score >= 70 ? AppColors.success : AppColors.amber, backgroundColor: AppColors.surfaceSunken),
              col([t('$score', AppTextStyles.h1), t('分', AppTextStyles.tiny)], align: CrossAxisAlignment.center), ])), hgap(AppSpacing.lg), Expanded(child: col([
              t(repo?.titleZh ?? report.repo.fullName, AppTextStyles.h3, max: 2), vgap(),
              Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [HealthBadge(level: report.health), DeployBadge(level: report.deployLevel)]), vgap(),
              t('真·自来水 ${report.repo.genuine}%', AppTextStyles.small), ])), ])]), vgap(AppSpacing.md), card([
            row([Text('📊', style: AppTextStyles.h3), hgap(AppSpacing.xs), et('与同类对比', AppTextStyles.h3)]), vgap(), _CompareRow(label: '本项目', value: score, color: AppColors.brand), vgap(),
            _CompareRow(label: '同类中位分', value: median, color: AppColors.inkSecondary), ]), vgap(AppSpacing.md), SectionHeader(title: '🔍 深度安全与合规检测', subtitle: '绿灯项越多，越适合放心上车'), vgap(),
          ...report.checks.map((check) => _CheckRow(checkLabel: check.label, passed: check.passed, detail: check.detail)), vgap(AppSpacing.md), card([ SectionHeader(title: '📋 体检明细'), vgap(),
            _DetailRow(label: '最近提交', detail: report.lastCommitDaysAgo == 0 ? '今天有提交' : '${report.lastCommitDaysAgo} 天前'), _DetailRow(label: '维护者回复', detail: '平均 ${report.maintainerReplyHours} 小时'),
            _DetailRow(label: '开源协议', detail: report.licenseHint, valueColor: riskColor), _DetailRow(label: '硬件门槛', detail: '内存 ${report.ramMb} MB${report.gpuRequired ? ' · 需要 GPU' : ' · 无需 GPU'}'),
          ]), vgap(AppSpacing.md),
          card([row([Text('🩺', style: AppTextStyles.h3), hgap(AppSpacing.xs), t('叔的建议', AppTextStyles.h3)]), vgap(), t(report.verdict, AppTextStyles.body)], color: AppColors.brandSoft),
          if (repo != null) Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: t('最近更新：${formatRelativeTime(repo.updatedAt)}', AppTextStyles.tiny)), ], )), ]))));
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;
  @override Widget build(BuildContext context) => row([ SizedBox(width: 84, child: t('$label $value', AppTextStyles.small)), hgap(AppSpacing.sm),
    Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: value / 100, minHeight: 8, color: color, backgroundColor: AppColors.surfaceSunken))), ]);
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.checkLabel, required this.passed, required this.detail});
  final String checkLabel;
  final bool passed;
  final String detail;
  @override Widget build(BuildContext context) => Padding( padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: GlassCard(child: row([
      Icon(passed ? Icons.check_circle_rounded : Icons.cancel_rounded, color: passed ? AppColors.success : AppColors.danger, size: 22), hgap(AppSpacing.md),
      Expanded(child: col([t(checkLabel, AppTextStyles.bodyStrong, max: 2), vgap(2), t(detail, AppTextStyles.tiny, max: 2)])), SizedBox(width: 60, child: ClipRRect(borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(value: passed ? 1 : 0, minHeight: 8, color: passed ? AppColors.success : AppColors.danger, backgroundColor: AppColors.surfaceSunken))), ])), );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.detail, this.valueColor});
  final String label;
  final String detail;
  final Color? valueColor;
  @override Widget build(BuildContext context) => Padding( padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: row([ SizedBox(width: 84, child: t(label, AppTextStyles.tiny)),
      Expanded(child: t(detail, AppTextStyles.body.copyWith(color: valueColor ?? AppColors.ink), max: 3)), ]), );
}
