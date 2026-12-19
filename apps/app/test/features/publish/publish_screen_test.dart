import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/cover_provider.dart';
import 'package:gituncle/core/ai/cover_service.dart';
import 'package:gituncle/core/ai/copy_service.dart';
import 'package:gituncle/core/ai/llm_client.dart';
import 'package:gituncle/core/ai/pollinations_provider.dart';
import 'package:gituncle/core/ai/providers.dart';
import 'package:gituncle/core/ai/result.dart';
import 'package:gituncle/features/publish/presentation/publish_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../ai/fake_http_client.dart';
import '../../ai/fake_probe.dart';

/// 假文案服务：不发真实网络请求；isAvailable 由测试指定。
class _FakeCopyService extends AiCopyService {
  _FakeCopyService({required this.available})
      : super(settings: const AiSettings(), llm: LlmClient(FakeAiHttpClient()));

  final bool available;

  @override
  bool get isAvailable => available;

  @override
  Future<AiCopyResult?> generate({
    required String repoName,
    String description = '',
    String style = '小红书体',
  }) async =>
      null;
}

/// 假封面服务：不发真实网络请求；返回预设结果（远端 URL 或 fallback 渐变）。
class _FakeCoverService extends CoverImageService {
  _FakeCoverService({this.result})
      : super(provider: PollinationsImageProvider(probe: FakeProbe(status: 200)));

  final CoverImageResult? result;

  @override
  bool get isAvailable => true;

  @override
  Future<CoverImageResult> generate(String prompt) async =>
      result ?? const CoverImageResult(url: null, source: AiResultSource.fallback);
}

Scrollable _mainScroll(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((e) => e.widget)
    .whereType<Scrollable>()
    .firstWhere((s) => s.axis == Axis.vertical);

void main() {
  testWidgets('未配置 LLM 时不渲染「AI 种草工坊」入口卡片', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: const MaterialApp(home: PublishScreen())),
    );

    expect(find.text('连接 GitHub 授权'), findsOneWidget);
    expect(find.text('发布项目'), findsOneWidget);
    expect(find.text('从我的仓库选一个'), findsOneWidget);
    expect(find.text('手动填写发布'), findsOneWidget);
    // 用户拍板：没有 Key 就没有这个功能（不是置灰、不是 disabled）。
    expect(find.text('AI 种草工坊'), findsNothing);
  });

  testWidgets('已配置 LLM 时显示「AI 种草工坊」入口卡片', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiCopyServiceProvider.overrideWith((ref) => _FakeCopyService(available: true))],
        child: const MaterialApp(home: PublishScreen()),
      ),
    );

    expect(find.text('AI 种草工坊'), findsOneWidget);
  });

  testWidgets('封面色块可选中；无演示图片按钮', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: const MaterialApp(home: PublishScreen())),
    );

    // 4 个封面渐变色块
    final covers = find.bySemanticsLabel(RegExp(r'封面\d'));
    expect(covers, findsNWidgets(4));

    // 选中第二个封面
    final cover = find.bySemanticsLabel('封面1');
    await tester.ensureVisible(cover);
    await tester.tap(cover);
    await tester.pump();

    // 演示用的「添加图片」壳按钮已移除
    expect(find.textContaining('添加图片'), findsNothing);
  });

  testWidgets('AI 封面远端成功：点击后展示远端封面图', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coverImageServiceProvider.overrideWith(
            (ref) => _FakeCoverService(
              result: const CoverImageResult(url: 'https://example.test/a.png', source: AiResultSource.remote),
            ),
          ),
        ],
        child: const MaterialApp(home: PublishScreen()),
      ),
    );

    // 先生成封面需要非空项目名（与真实交互一致）。
    await tester.enterText(find.byType(TextField).first, 'MyRepo');
    final tile = find.byKey(const ValueKey('ai-cover-tile'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();

    // 远端 URL 封面被展示在封面行里。
    final image = tester.widget<Image>(find.byType(Image).first);
    expect((image.image as NetworkImage).url, 'https://example.test/a.png');
  });

  testWidgets('发布主按钮可滚动到可见区域，不被悬浮底栏遮挡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: const MaterialApp(home: PublishScreen())),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('立即发布项目'), 200.0,
        scrollable: find.byWidget(_mainScroll(tester)));
    await tester.pump();

    expect(find.text('立即发布项目'), findsOneWidget);
  });

  testWidgets('AI 封面失败回退：提示 toast，渐变封面仍然保留', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coverImageServiceProvider.overrideWith(
            (ref) => _FakeCoverService(
              result: const CoverImageResult(url: null, source: AiResultSource.fallback),
            ),
          ),
        ],
        child: const MaterialApp(home: PublishScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'MyRepo');
    final tile = find.byKey(const ValueKey('ai-cover-tile'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();

    expect(find.text('封面生成失败，已回退渐变封面'), findsOneWidget);
    // 现有 4 个渐变色块仍在，选中态保持不变。
    expect(find.bySemanticsLabel(RegExp(r'封面\d')), findsNWidgets(4));
  });
}
