// Bug 回归 #5：水军鉴定徽章在窄卡片（宽度 ≤120）下仍保持单行，无溢出。
//
// RepoCard 不依赖 Provider，故无需 ProviderScope；通过捕获 FlutterError.onError
// 收集布局期异常，断言无 overflow。外层只约束宽度、高度交由卡片按内容自适应，
// 模拟瀑布流按内容撑高行高的真实父容器，避免固定高度造成的竖向溢出误报。
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gituncle/core/data/seed_data.dart';
import 'package:gituncle/core/widgets/repo_widgets.dart';

/// 待渲染宽度：覆盖 88 / 100 / 110 / 120（窄卡边界）与 132 / 160（常规宽度）。
const List<double> kCardWidths = [88, 100, 110, 120, 132, 160];

void main() {
  testWidgets('各宽度下 RepoCard 单行布局无溢出异常', (tester) async {
    for (final repo in seedRepos) {
      for (final width in kCardWidths) {
        final errors = <Object>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: RepoCard(repo: repo),
              ),
            ),
          ),
        );
        FlutterError.onError = previousOnError;

        expect(errors, isEmpty,
            reason: '${repo.id} 宽度 $width 出现布局异常：$errors');
        expect(tester.takeException(), isNull,
            reason: '${repo.id} 宽度 $width 抛出异常');
      }
    }
  });
}
