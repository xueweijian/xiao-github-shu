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
}
