// Bug 回归 #6：GitHub Actions 工作流 YAML 可解析且结构键齐全。
//
// Dart 侧不引入 YAML 依赖：先用文本性质断言 `name:` / `on:` / `jobs:` 存在，
// 再通过 python3 + PyYAML 做一次 `yaml.safe_load` 解析校验；若环境无 python3 /
// PyYAML，则跳过解析部分并在 docs/08 记录。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// 历史反例（已修复，Round-2）：release-android.yml 步骤 name 里曾有未加引号的
// `secrets: ...` 冒号串，PyYAML 报 `mapping values are not allowed here`。
// 修复：把步骤 name 整个加双引号。现已全量参与解析校验，不再豁免。

Future<bool> _pythonAvailable() async {
  try {
    final result = await Process.run('python3', ['-c', 'import yaml']);
    return result.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

void main() {
  final workflowsDir = Directory('../../.github/workflows');

  File wfFile(String name) => File('${workflowsDir.path}/$name');

  test('工作流文件齐全且含 name: / on: / jobs: 结构键', () {
    expect(workflowsDir.existsSync(), isTrue);
    final files = workflowsDir.listSync().whereType<File>().toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source.contains('name:'), isTrue, reason: '${file.path} 缺 name:');
      expect(source.contains('on:'), isTrue, reason: '${file.path} 缺 on:');
      expect(source.contains('jobs:'), isTrue, reason: '${file.path} 缺 jobs:');
    }
  });

  test('每个工作流 YAML 都可被 yaml.safe_load 解析（含 release-android.yml）', () async {
    final available = await _pythonAvailable();
    if (!available) {
      // 环境缺少 python3 或 PyYAML：跳过 YAML 解析校验，仅保留文本结构断言。
      return;
    }
    final files = workflowsDir.listSync().whereType<File>().toList();
    for (final file in files) {
      final result = await Process.run('python3', [
        '-c',
        'import yaml,sys; yaml.safe_load(open(sys.argv[1]))',
        file.path,
      ]);
      expect(result.exitCode, 0,
          reason: '${file.path} YAML 解析失败：${result.stderr}');
    }
  });

  test('4 条 workflow 清单与必需 job/step/签名兜底断言齐全', () {
    const expected = {
      'ci.yml',
      'deploy-web.yml',
      'release-android.yml',
      'sync-repos.yml',
    };
    final onDisk = workflowsDir
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(onDisk, containsAll(expected),
        reason: 'workflow 文件与清单不一致');

    // ci.yml：三个 job + analyze 零问题门禁 + test 带并发与覆盖率。
    final ci = wfFile('ci.yml').readAsStringSync();
    for (final job in ['analyze-and-test', 'build-web', 'build-android']) {
      expect(ci, contains(job), reason: 'ci.yml 缺 job $job');
    }
    expect(ci, contains('Analyze'), reason: 'ci.yml 缺 Analyze 门禁步骤');
    expect(ci, contains('--concurrency'), reason: 'ci.yml Test 步骤缺 --concurrency');
    expect(ci, contains('--coverage'), reason: 'ci.yml Test 步骤丢 --coverage');

    // deploy-web.yml：base href / 产物目录显式变量、404 兜底、产物校验。
    final dw = wfFile('deploy-web.yml').readAsStringSync();
    expect(dw, contains('BASE_HREF'), reason: 'deploy-web.yml 缺 BASE_HREF 变量');
    expect(dw, contains('WEB_DIST'), reason: 'deploy-web.yml 缺 WEB_DIST 变量');
    expect(dw, contains('404'), reason: 'deploy-web.yml 缺 SPA 404 兜底');
    expect(dw, contains('404.html'), reason: 'deploy-web.yml 缺 404.html 产物');
    expect(dw, contains('base href'), reason: 'deploy-web.yml 产物校验缺 base href');
    expect(dw, contains('Validate'), reason: 'deploy-web.yml 缺产物校验步骤');
    expect(dw, contains('configure-pages'), reason: 'deploy-web.yml 缺 configure-pages');

    // release-android.yml：keystore 两步分支、门禁拆分、SIGNING.txt 标注。
    final ra = wfFile('release-android.yml').readAsStringSync();
    expect(ra, contains('Decode keystore'), reason: 'release-android.yml 缺 keystore 步骤');
    expect(ra, contains('signing_mode'), reason: 'release-android.yml 缺 signing_mode 输出');
    expect(ra, contains('Analyze gate'), reason: 'release-android.yml 缺 Analyze gate');
    expect(ra, contains('Test gate'), reason: 'release-android.yml 缺 Test gate');
    expect(ra, contains('SIGNING.txt'), reason: 'release-android.yml 缺 SIGNING.txt');
    expect(ra, contains('debug-signed'), reason: 'release-android.yml 缺 debug 签名标注');

    // sync-repos.yml：定时同步脚本与 PR 动作仍在。
    final sr = wfFile('sync-repos.yml').readAsStringSync();
    expect(sr, contains('sync_repos.dart'), reason: 'sync-repos.yml 缺同步脚本步骤');
    expect(sr, contains('create-pull-request'), reason: 'sync-repos.yml 缺 PR 动作');
  });

  test('workflow 不残留 Node 20 时代的 checkout/upload-artifact v4', () {
    for (final name in [
      'ci.yml',
      'deploy-web.yml',
      'release-android.yml',
      'sync-repos.yml',
    ]) {
      final source = wfFile(name).readAsStringSync();
      expect(source, isNot(contains('actions/checkout@v4')),
          reason: '$name 残留 actions/checkout@v4');
      expect(source, isNot(contains('actions/upload-artifact@v4')),
          reason: '$name 残留 actions/upload-artifact@v4');
    }
  });
}
