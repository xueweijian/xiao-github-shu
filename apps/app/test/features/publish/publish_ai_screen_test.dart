import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/copy_service.dart';
import 'package:gituncle/core/ai/llm_client.dart';
import 'package:gituncle/core/ai/providers.dart';
import 'package:gituncle/core/ai/result.dart';
import 'package:gituncle/features/publish/presentation/publish_ai_screen.dart';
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

/// 说明：旧版用例断言「三步跑起来 / 部署门槛」等本地模板文案。
/// 用户已拍板「未配置 Key 的文本 AI 就不存在，不允许假 AI」，本地模板不再作为 AI 结果展示，
/// 因此该模板路径断言已按新行为改写为 fake LLM 返回文本的断言。

void main() {
  testWidgets('未配置 LLM：整页空态，不渲染生成按钮与输入框', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: const MaterialApp(home: PublishAiScreen())),
    );

    expect(find.text('AI 种草工坊未启用'), findsOneWidget);
    expect(find.text('去配置 AI 端点'), findsOneWidget);
    // 不显示输入框 / 生成按钮 / 本地模板结果。
    expect(find.byType(TextField), findsNothing);
    expect(find.text('一键生成种草文案'), findsNothing);
  });

  // 入口 onTap = context.push('/settings')（路由在 router.dart 注册，本次改动不持有该文件）。
  // 此测试在纯 MaterialApp home 下断言入口与空态存在；go_router 跳转落地由 app 既有路由 /
  // settings 页面测试覆盖（测试 harness 内自建 GoRouter 时 push 不落地，故不在这里断言目标页）。
  testWidgets('未配置 LLM：空态提供「去配置 AI 端点」入口，不渲染表单', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiCopyServiceProvider.overrideWith((ref) => _FakeCopyService(available: false))],
        child: const MaterialApp(home: PublishAiScreen()),
      ),
    );

    expect(find.text('AI 种草工坊未启用'), findsOneWidget);
    expect(find.text('去配置 AI 端点'), findsOneWidget);
    expect(find.text('一键生成种草文案'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('已配置 + fake 成功：出现返回文本与复制 / 用作发布', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiCopyServiceProvider.overrideWith(
            (ref) => _FakeCopyService(
              available: true,
              result: const AiCopyResult(
                text: '【MyRepo】相见恨晚🔥\n正文第一段：把痛点一把解决。\n正文第二段：部署简单到双击就能跑。',
                source: AiResultSource.remote,
              ),
            ),
          ),
        ],
        child: const MaterialApp(home: PublishAiScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'MyRepo');
    await tester.tap(find.text('一键生成种草文案'));
    await tester.pump();

    expect(find.textContaining('【MyRepo】相见恨晚🔥'), findsOneWidget);
    expect(find.textContaining('正文第一段'), findsOneWidget);
    expect(find.text('复制'), findsOneWidget);
    expect(find.text('用作发布'), findsOneWidget);
  });

  testWidgets('fake 返回 null：弹失败 toast，不出任何候选卡', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiCopyServiceProvider.overrideWith((ref) => _FakeCopyService(available: true, result: null))],
        child: const MaterialApp(home: PublishAiScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'MyRepo');
    await tester.tap(find.text('一键生成种草文案'));
    await tester.pump();

    expect(find.text('AI 生成失败，请检查端点设置或稍后重试'), findsOneWidget);
    expect(find.text('复制'), findsNothing);
    expect(find.text('用作发布'), findsNothing);
  });

  testWidgets('语气风格胶囊文案完整可见，不被裁切', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiCopyServiceProvider.overrideWith((ref) => _FakeCopyService(available: true))],
        child: const MaterialApp(home: PublishAiScreen()),
      ),
    );

    expect(find.text('小红书体'), findsOneWidget);
    expect(find.text('极客硬核'), findsOneWidget);
    expect(find.text('沙雕整活'), findsOneWidget);
    expect(find.text('部署型'), findsOneWidget);
  });
}
