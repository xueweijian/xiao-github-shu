// 路由全覆盖属性（I8）：28 个页面类均被 router.dart 引用，对应页面文件存在。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// router.dart 中引用的全部页面类（与 import 一一对应）。
const List<String> kScreenClasses = [
  'DiscoverScreen',
  'HotScreen',
  'ArenaScreen',
  'PublishScreen',
  'PublishAiScreen',
  'PublishSelectScreen',
  'WishlistScreen',
  'ProfileScreen',
  'WelcomeScreen',
  'OAuthConsentScreen',
  'RepoDetailScreen',
  'RepoSourceScreen',
  'CodeReaderScreen',
  'HealthScreen',
  'DownloadScreen',
  'VisualizationsScreen',
  'SearchScreen',
  'CollectionsScreen',
  'TeamUpScreen',
  'MessagesScreen',
  'BlindboxScreen',
  'ArchetypeScreen',
  'BloggersScreen',
  'StarGardenScreen',
  'NotesListScreen',
  'NoteEditorScreen',
  'HardwareScreen',
  'AlternativesScreen',
];

void main() {
  test('router.dart 引用了全部 28 个页面类', () {
    final routerFile = File('lib/app/router.dart');
    expect(routerFile.existsSync(), isTrue);
    final source = routerFile.readAsStringSync();
    for (final className in kScreenClasses) {
      expect(source.contains(className), isTrue, reason: 'router.dart 未引用 $className');
    }
    expect(kScreenClasses.length, 28);
  });

  test('每个 import 对应的页面文件存在于 lib/features', () {
    final routerFile = File('lib/app/router.dart');
    final source = routerFile.readAsStringSync();
    final importRegex = RegExp(r"import '\.\./features/([^']+)';");
    final imports = importRegex.allMatches(source).map((m) => m.group(1)!).toList();
    expect(imports.length, 28, reason: 'import 数量不是 28');
    for (final rel in imports) {
      final file = File('lib/features/$rel');
      expect(file.existsSync(), isTrue, reason: '页面文件缺失：lib/features/$rel');
    }
  });
}
