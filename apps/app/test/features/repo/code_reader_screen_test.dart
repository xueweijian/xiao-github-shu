import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/copy_service.dart';
import 'package:gituncle/core/ai/llm_client.dart';
import 'package:gituncle/core/ai/providers.dart';
import 'package:gituncle/core/ai/result.dart';
import 'package:gituncle/features/repo/presentation/code_reader_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../ai/fake_http_client.dart';

/// 假文案服务：不发真实网络请求；可预设成功文本或返回 null。
class _FakeCopyService extends AiCopyService {
  _FakeCopyService({required this.available, this.result})
      : super(settings: const AiSettings(), llm: LlmClient(FakeAiHttpClient()));

  final bool available;
  final AiCopyResult? result;

  @override
  bool get isAvailable => available;

  @override
  Future<AiCopyResult?> generate({
    required String repoName,
    String description = '',
    String style = '小红书体',
  }) async =>
      result;
}

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

void main() {
  testWidgets('伴读页显示代码逐段解释文本', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion'))),
    );

    final target = find.text('先导入三个内部模块：流水线、Agent 工厂、配置类型。');
    await tester.drag(find.byWidget(_mainScroll(tester)), const Offset(0, -250));
    await tester.pump();
    expect(target, findsOneWidget);
  });

  testWidgets('代码块上方显示 AI 一句话总结卡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.text('AI 一句话总结'), findsOneWidget);
    expect(find.textContaining('MochiDiffusion'), findsOneWidget);
  });

  testWidgets('未配置 LLM：底部 AI 伴读提问栏不渲染', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion'))),
    );

    expect(find.byKey(const ValueKey('ai-ask-bar')), findsNothing);
  });

  testWidgets('已配置 LLM：提问后出现 fake 返回的伴读回答', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiCopyServiceProvider.overrideWith(
            (ref) => _FakeCopyService(
              available: true,
              result: const AiCopyResult(text: 'FAKE_ANSWER_123：这段代码先拆步骤再汇总。', source: AiResultSource.remote),
            ),
          ),
        ],
        child: MaterialApp(home: CodeReaderScreen(repoId: 'mochidiffusion')),
      ),
    );

    expect(find.byKey(const ValueKey('ai-ask-bar')), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '这段代码是干嘛的？');
    await tester.tap(find.text('提问'));
    await tester.pump();

    // 回答卡位于主列表末尾，懒加载需滚动到可见。
    await tester.scrollUntilVisible(find.textContaining('FAKE_ANSWER_123'), 200.0, scrollable: find.byWidget(_mainScroll(tester)));
    expect(find.textContaining('FAKE_ANSWER_123'), findsOneWidget);
  });
}
