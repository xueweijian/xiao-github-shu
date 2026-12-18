// 健康报告属性（I10）。
import 'package:flutter_test/flutter_test.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';

void main() {
  group('I10 healthReportFor 结构约束', () {
    test('每个种子仓库的报告：checks 非空、ramMb>0、verdict 非空', () {
      for (final r in seedRepos) {
        final report = healthReportFor(r);
        expect(report.checks, isNotEmpty, reason: '${r.id} 无检查项');
        expect(report.ramMb, greaterThan(0), reason: '${r.id} ramMb 非正');
        expect(report.verdict, isNotEmpty, reason: '${r.id} verdict 为空');
        expect(report.openIssueRatio, greaterThanOrEqualTo(0), reason: '${r.id} issue 比率越界');
        expect(report.openIssueRatio, lessThanOrEqualTo(1), reason: '${r.id} issue 比率越界');
        expect(report.licenseRisk, isIn(['low', 'medium', 'high']),
            reason: '${r.id} licenseRisk 越界');
        for (final check in report.checks) {
          expect(check.label, isNotEmpty);
          expect(check.detail, isNotEmpty);
        }
      }
    });

    test('legacy-tool（ICU 仓库）健康评级不是 thriving', () {
      final legacy = seedRepos.firstWhere((r) => r.id == 'legacy-tool');
      final report = healthReportFor(legacy);
      expect(report.health, isNot(HealthLevel.thriving));
      expect(legacy.health, isNot(HealthLevel.thriving));
    });
  });
}
