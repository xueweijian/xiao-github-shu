import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';

/// 项目体检：总分环 + 检查项进度 + 存活率/部署门槛徽章 + 协议与维护建议。
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key, required this.repoId});

  final String repoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(healthReportProvider(repoId));
    final repo = ref.watch(repoProvider(repoId));

    if (report == null) {
      return Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                const AppTopBar(title: '项目体检'),
                const Expanded(
                  child: EmptyState(emoji: '🩺', title: '暂无体检报告', description: '这个仓库还没有生成体检单。'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final passed = report.checks.where((c) => c.passed).length;
    final score = report.checks.isEmpty ? 0 : (passed / report.checks.length * 100).round();
    final riskColor = switch (report.licenseRisk) {
      'low' => AppColors.success,
      'medium' => AppColors.amber,
      _ => AppColors.danger,
    };

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: '项目体检 · 水军照妖镜'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
                  children: [
                    GlassCard(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 110,
                            height: 110,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: score / 100,
                                  strokeWidth: 10,
                                  color: score >= 70 ? AppColors.success : AppColors.amber,
                                  backgroundColor: AppColors.surfaceSunken,
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('$score', style: AppTextStyles.h1),
                                    Text('分', style: AppTextStyles.tiny),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(repo?.titleZh ?? report.repo.fullName, style: AppTextStyles.h3, maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: [
                                    HealthBadge(level: report.health),
                                    DeployBadge(level: report.deployLevel),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text('真·自来水 ${report.repo.genuine}%', style: AppTextStyles.small),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SectionHeader(title: '🔍 深度安全与合规检测', subtitle: '绿灯项越多，越适合放心上车'),
                    const SizedBox(height: AppSpacing.sm),
                    ...report.checks.map((check) => _CheckRow(checkLabel: check.label, passed: check.passed, detail: check.detail)),
                    const SizedBox(height: AppSpacing.md),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(title: '📋 体检明细'),
                          const SizedBox(height: AppSpacing.sm),
                          _DetailRow(label: '最近提交', detail: report.lastCommitDaysAgo == 0 ? '今天有提交' : '${report.lastCommitDaysAgo} 天前'),
                          _DetailRow(label: '维护者回复', detail: '平均 ${report.maintainerReplyHours} 小时'),
                          _DetailRow(label: '开源协议', detail: report.licenseHint, valueColor: riskColor),
                          _DetailRow(
                            label: '硬件门槛',
                            detail: '内存 ${report.ramMb} MB${report.gpuRequired ? ' · 需要 GPU' : ' · 无需 GPU'}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GlassCard(
                      color: AppColors.brandSoft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('🩺', style: AppTextStyles.h3),
                              const SizedBox(width: AppSpacing.xs),
                              Text('叔的建议', style: AppTextStyles.h3),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(report.verdict, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                    if (repo != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          '最近更新：${formatRelativeTime(repo.updatedAt)}',
                          style: AppTextStyles.tiny,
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

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.checkLabel, required this.passed, required this.detail});

  final String checkLabel;
  final bool passed;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        child: Row(
          children: [
            Icon(
              passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: passed ? AppColors.success : AppColors.danger,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(checkLabel, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(detail, style: AppTextStyles.tiny),
                ],
              ),
            ),
            SizedBox(
              width: 60,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: passed ? 1 : 0,
                  minHeight: 8,
                  color: passed ? AppColors.success : AppColors.danger,
                  backgroundColor: AppColors.surfaceSunken,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.detail, this.valueColor});

  final String label;
  final String detail;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 84, child: Text(label, style: AppTextStyles.tiny)),
          Expanded(
            child: Text(
              detail,
              style: AppTextStyles.body.copyWith(color: valueColor ?? AppColors.ink),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
