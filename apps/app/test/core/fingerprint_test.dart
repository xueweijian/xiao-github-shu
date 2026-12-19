// 等价性守护测试：把种子数据层与设计 token 的公共导出物序列化成确定性 JSON，
// 与 `seed_fingerprint.golden.json` 做逐值比对。
//
// 改动前先跑一次：`UPDATE_GOLDEN=1 flutter test test/core/fingerprint_test.dart`
// 重新生成 golden；之后所有改动都必须让本测试与 golden 一致。
import 'dart:convert';
import 'dart:io';

import 'package:gituncle/app/theme/tokens.dart';
import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/models/models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _author(Author a) => {
      'login': a.login,
      'name': a.name,
      'avatarText': a.avatarText,
      'colorIndex': a.colorIndex,
      'followers': a.followers,
      'bio': a.bio,
    };

Map<String, Object?> _repo(Repo r) => {
      'id': r.id,
      'owner': r.owner,
      'name': r.name,
      'descriptionEn': r.descriptionEn,
      'titleZh': r.titleZh,
      'summaryZh': r.summaryZh,
      'tags': r.tags,
      'category': r.category.name,
      'language': r.language,
      'license': r.license,
      'stats': {
        'stars': r.stats.stars,
        'forks': r.stats.forks,
        'contributors': r.stats.contributors,
        'usedBy': r.stats.usedBy,
        'discussions': r.stats.discussions,
        'openIssues': r.stats.openIssues,
      },
      'languages': [
        for (final l in r.languages) {'language': l.language, 'percent': l.percent},
      ],
      'coverIndex': r.coverIndex,
      'createdAt': r.createdAt,
      'updatedAt': r.updatedAt,
      'snapshots': [
        for (final s in r.snapshots) {'date': s.date, 'stars': s.stars},
      ],
      'deployLevel': r.deployLevel.name,
      'health': r.health.name,
      'author': _author(r.author),
      'likes': r.likes,
      'demoUrl': r.demoUrl,
      'quickTry': r.quickTry,
      'genuine': r.genuine,
      'hasChinese': r.hasChinese,
      'isNew': r.isNew,
      'isClassic': r.isClassic,
    };

Map<String, Object?> _comment(Comment c) => {
      'id': c.id,
      'repoId': c.repoId,
      'author': _author(c.author),
      'content': c.content,
      'createdAt': c.createdAt,
      'likes': c.likes,
      'isAuthor': c.isAuthor,
      'replies': [for (final r in c.replies) _comment(r)],
    };

Map<String, Object?> _note(PrivateNote n) => {
      'id': n.id,
      'repoId': n.repoId,
      'title': n.title,
      'content': n.content,
      'updatedAt': n.updatedAt,
      'tags': n.tags,
      'isPinned': n.isPinned,
    };

Map<String, Object?> _blogger(FollowedBlogger b) => {
      'author': _author(b.author),
      'tagline': b.tagline,
      'bigNews': b.bigNews,
      'repoCount': b.repoCount,
      'starTotal': b.starTotal,
      'isFollowing': b.isFollowing,
    };

Map<String, Object?> _message(ActivityMessage m) => {
      'id': m.id,
      'kind': m.kind.name,
      'title': m.title,
      'body': m.body,
      'time': m.time,
      'unread': m.unread,
      'repoFullName': m.repoFullName,
    };

Map<String, Object?> _wish(WishItem w) => {
      'id': w.id,
      'content': w.content,
      'authorName': w.authorName,
      'supporters': w.supporters,
      'time': w.time,
      'status': w.status,
      'category': w.category,
    };

Map<String, Object?> _teamUp(TeamUpPost t) => {
      'id': t.id,
      'project': t.project,
      'authorName': t.authorName,
      'role': t.role,
      'description': t.description,
      'tags': t.tags,
      'time': t.time,
      'applicants': t.applicants,
    };

Map<String, Object?> _collection(AwesomeCollection c) => {
      'id': c.id,
      'title': c.title,
      'subtitle': c.subtitle,
      'emoji': c.emoji,
      'repoCount': c.repoCount,
      'itemIds': [for (final r in c.items) r.id],
      'updatedAt': c.updatedAt,
    };

Map<String, Object?> _battle(ArenaBattle b) => {
      'id': b.id,
      'title': b.title,
      'subtitle': b.subtitle,
      'leftId': b.left.id,
      'rightId': b.right.id,
      'leftVotes': b.leftVotes,
      'rightVotes': b.rightVotes,
      'dimensions': b.dimensions,
      'leftScores': b.leftScores,
      'rightScores': b.rightScores,
      'tags': b.tags,
    };

Map<String, Object?> _alternative(AlternativeMapping a) => {
      'paidName': a.paidName,
      'paidEmoji': a.paidEmoji,
      'repoIds': [for (final r in a.repos) r.id],
      'reason': a.reason,
      'priceHint': a.priceHint,
    };

Map<String, Object?> _scene(HardwareScene h) => {
      'id': h.id,
      'name': h.name,
      'emoji': h.emoji,
      'hint': h.hint,
      'repoIds': [for (final r in h.repos) r.id],
    };

Map<String, Object?> _download(DownloadAsset d) => {
      'platform': d.platform,
      'fileName': d.fileName,
      'sizeLabel': d.sizeLabel,
      'recommendedFor': d.recommendedFor,
      'isPrimary': d.isPrimary,
      'checksum': d.checksum,
    };

Map<String, Object?> _codeFile(CodeFile f) => {
      'path': f.path,
      'language': f.language,
      'summary': f.summary,
      'code': f.code,
      'explanations': [
        for (final e in f.explanations)
          {
            'startLine': e.startLine,
            'endLine': e.endLine,
            'plainText': e.plainText,
            'isPitfall': e.isPitfall,
          },
      ],
    };

Map<String, Object?> _visualization(VisualizationShowcase v) => {
      'kind': v.kind.name,
      'repoId': v.repo.id,
      'headline': v.headline,
      'payload': v.payload,
    };

Map<String, Object?> _report(HealthReport r) => {
      'health': r.health.name,
      'deployLevel': r.deployLevel.name,
      'lastCommitDaysAgo': r.lastCommitDaysAgo,
      'openIssueRatio': r.openIssueRatio,
      'maintainerReplyHours': r.maintainerReplyHours,
      'licenseHint': r.licenseHint,
      'licenseRisk': r.licenseRisk,
      'ramMb': r.ramMb,
      'gpuRequired': r.gpuRequired,
      'verdict': r.verdict,
      'checks': [
        for (final c in r.checks) {'label': c.label, 'passed': c.passed, 'detail': c.detail},
      ],
    };

Map<String, Object?> fingerprint() => {
      'seedRepos': [for (final r in seedRepos) _repo(r)],
      'seedComments': {
        for (final entry in seedComments.entries)
          entry.key: [for (final c in entry.value) _comment(c)],
      },
      'seedNotes': [for (final n in seedNotes) _note(n)],
      'seedBloggers': [for (final b in seedBloggers) _blogger(b)],
      'seedMessages': [for (final m in seedMessages) _message(m)],
      'seedWishes': [for (final w in seedWishes) _wish(w)],
      'seedTeamUps': [for (final t in seedTeamUps) _teamUp(t)],
      'seedCollections': [for (final c in seedCollections) _collection(c)],
      'seedBattles': [for (final b in seedBattles) _battle(b)],
      'seedAlternatives': [for (final a in seedAlternatives) _alternative(a)],
      'seedHardwareScenes': [for (final h in seedHardwareScenes) _scene(h)],
      'kDownloadRepoId': kDownloadRepo.id,
      'seedDownloads': [for (final d in seedDownloads) _download(d)],
      'seedDevice': {
        'model': seedDevice.model,
        'os': seedDevice.os,
        'arch': seedDevice.arch,
        'ram': seedDevice.ram,
      },
      'seedCodeFiles': [for (final f in seedCodeFiles) _codeFile(f)],
      'seedVisualizations': [for (final v in seedVisualizations) _visualization(v)],
      'seedArchetype': {
        'title': seedArchetype.title,
        'subtitle': seedArchetype.subtitle,
        'traits': seedArchetype.traits,
        'stats': seedArchetype.stats,
        'period': seedArchetype.period,
        'matchedPercent': seedArchetype.matchedPercent,
        'matchedDesc': seedArchetype.matchedDesc,
      },
      'healthReports': {
        for (final r in seedRepos) r.id: _report(healthReportFor(r)),
      },
    };

void main() {
  test('种子数据指纹与 golden 一致', () {
    final golden = File('test/core/seed_fingerprint.golden.json');
    final current = jsonEncode(fingerprint());
    if (Platform.environment['UPDATE_GOLDEN'] == '1') {
      golden.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(fingerprint()));
      return;
    }
    expect(golden.existsSync(), isTrue, reason: '缺少 golden 文件，请先 UPDATE_GOLDEN=1 生成');
    final expected = jsonEncode(jsonDecode(golden.readAsStringSync()));
    expect(current, expected, reason: '种子数据导出物发生变化，必须保持 API 与数值不变');
  });

  test('设计 token 数值不变', () {
    expect(AppColors.brand, const Color(0xFFFF5A36));
    expect(AppColors.brandSoft, const Color(0xFFFFF1EC));
    expect(AppColors.brandDeep, const Color(0xFFE0441F));
    expect(AppColors.flame, const Color(0xFFFF7A1A));
    expect(AppColors.amber, const Color(0xFFF5A524));
    expect(AppColors.success, const Color(0xFF22C55E));
    expect(AppColors.danger, const Color(0xFFEF4444));
    expect(AppColors.info, const Color(0xFF3B82F6));
    expect(AppColors.purple, const Color(0xFF7C5CFF));
    expect(AppColors.ink, const Color(0xFF14161A));
    expect(AppColors.inkSecondary, const Color(0xFF5B616E));
    expect(AppColors.inkTertiary, const Color(0xFF9AA1AD));
    expect(AppColors.surface, const Color(0xFFFFFFFF));
    expect(AppColors.surfaceMuted, const Color(0xFFF4F5F7));
    expect(AppColors.surfaceSunken, const Color(0xFFECEEF2));
    expect(AppColors.line, const Color(0xFFECEEF2));
    expect(AppColors.lineStrong, const Color(0xFFDDE1E7));
    // Round-8：背景从暖色渐变改为 iOS 浅灰 #F5F5F7（内容层零玻璃）；新增 bg / hairline。
    expect(AppColors.bgGradient, [const Color(0xFFF5F5F7), const Color(0xFFF5F5F7), const Color(0xFFF5F5F7)]);
    expect(AppColors.bg, const Color(0xFFF5F5F7));
    expect(AppColors.hairline, const Color(0xFFE5E5EA));
    expect(AppColors.covers.length, 8);

    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 12);
    expect(AppSpacing.lg, 16);
    expect(AppSpacing.xl, 20);
    expect(AppSpacing.xxl, 24);
    expect(AppSpacing.xxxl, 32);
    expect(AppSpacing.page, 16);

    expect(AppRadius.sm, 10);
    expect(AppRadius.md, 14);
    expect(AppRadius.lg, 18);
    expect(AppRadius.xl, 22);
    expect(AppRadius.xxl, 28);
    expect(AppRadius.pill, 999);

    // Round-8：内容卡片改发丝级投影（1px 模糊替代 18px 厚灰阴影），仅悬浮层保留柔和投影。
    expect(AppShadows.hairline.first.blurRadius, 1);
    expect(AppShadows.card.first.blurRadius, 1);
    expect(AppShadows.soft.first.blurRadius, 6);
    expect(AppShadows.floating.first.blurRadius, 20);
    expect(AppShadows.brandGlow.first.blurRadius, 20);

    expect(AppTextStyles.hero.fontSize, 30);
    expect(AppTextStyles.h1.fontSize, 24);
    expect(AppTextStyles.h2.fontSize, 20);
    expect(AppTextStyles.h3.fontSize, 17);
    expect(AppTextStyles.title.fontSize, 15);
    expect(AppTextStyles.body.fontSize, 14);
    expect(AppTextStyles.bodyStrong.fontSize, 14);
    expect(AppTextStyles.small.fontSize, 12);
    expect(AppTextStyles.tiny.fontSize, 11);
    expect(AppTextStyles.micro.fontSize, 10);
    expect(AppTextStyles.label.fontSize, 13);
    expect(AppTextStyles.button.fontSize, 15);
  });
}
