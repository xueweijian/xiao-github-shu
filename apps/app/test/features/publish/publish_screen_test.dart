import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/publish/presentation/publish_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('未连接 GitHub 时显示「连接 GitHub 授权」按钮', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishScreen()),
      ),
    );

    expect(find.text('连接 GitHub 授权'), findsOneWidget);
    expect(find.text('发布项目'), findsOneWidget);
    expect(find.text('从我的仓库选一个'), findsOneWidget);
    expect(find.text('手动填写发布'), findsOneWidget);
    expect(find.text('AI 种草工坊'), findsOneWidget);
  });

  testWidgets('封面色块可选中；添加图片按钮弹演示 toast', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const PublishScreen()),
      ),
    );

    // 4 个封面渐变色块
    final covers = find.bySemanticsLabel(RegExp(r'封面\d'));
    expect(covers, findsNWidgets(4));

    // 选中第二个封面
    final cover = find.bySemanticsLabel('封面1');
    await tester.ensureVisible(cover);
    await tester.tap(cover);
    await tester.pump();

    // 点「＋ 添加图片」→ 演示 toast
    final add = find.textContaining('添加图片');
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pump();

    expect(find.text('已添加 1 张图片（演示）'), findsOneWidget);
  });
}
