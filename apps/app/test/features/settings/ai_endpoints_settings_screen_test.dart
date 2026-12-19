import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/ai/config.dart';
import 'package:gituncle/core/ai/cover_provider.dart';
import 'package:gituncle/core/ai/http_client.dart';
import 'package:gituncle/core/ai/llm_client.dart';
import 'package:gituncle/core/ai/openai_image_provider.dart';
import 'package:gituncle/core/ai/pollinations_provider.dart';
import 'package:gituncle/core/ai/providers.dart';
import 'package:gituncle/core/data/local_store.dart';
import 'package:gituncle/core/providers/app_state.dart';
import 'package:gituncle/features/settings/presentation/ai_endpoints_settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/fake_http_client.dart';
import '../../ai/fake_probe.dart';

Map<String, Object?> _seed({
  Map<String, String>? llm,
  Map<String, String>? image,
  String provider = 'pollinations',
}) =>
    {
      'llm': llm ?? {'baseUrl': '', 'apiKey': '', 'model': ''},
      'image': image ?? {'baseUrl': '', 'apiKey': '', 'model': ''},
      'imageProvider': provider,
    };

Future<void> seedStore(Map<String, Object?> settings) async {
  SharedPreferences.setMockInitialValues({'ai_settings': jsonEncode(settings)});
  LocalStore.init(await SharedPreferences.getInstance());
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    LocalStore.init(await SharedPreferences.getInstance());
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required LlmClient llm,
    required CoverImageProvider provider,
  }) async {
    // 账号卡 + 端点卡纵向较长，放大测试视口避免按钮在 600px 折叠视口外被点空。
    tester.view.physicalSize = const Size(800, 1500);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          llmClientProvider.overrideWith((ref) => llm),
          coverImageProviderProvider.overrideWith((ref) => provider),
        ],
        child: const MaterialApp(home: AiEndpointsSettingsScreen()),
      ),
    );
  }

  testWidgets('未登录态：账号卡显示未登录，不出现退出登录', (tester) async {
    final fakeLlm = FakeAiHttpClient();
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));
    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    expect(find.text('未登录'), findsOneWidget);
    expect(find.text('退出登录'), findsNothing);
  });

  testWidgets('有效 PAT + 用户名保存并绑定，写入本机状态', (tester) async {
    final fakeLlm = FakeAiHttpClient();
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));
    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    // 账号卡字段：0=用户名，1=PAT；其后才是 LLM / 生图字段。
    await tester.enterText(find.byType(TextField).at(0), 'octocat');
    await tester.enterText(find.byType(TextField).at(1), 'ghp_local_secret_777');
    await tester.tap(find.text('保存并绑定'));
    await tester.pump();

    final container = ProviderScope.containerOf(tester.element(find.byType(AiEndpointsSettingsScreen)));
    final state = container.read(appStateProvider);
    expect(state.isLoggedIn, isTrue);
    expect(state.userLogin, 'octocat');
    expect(state.githubPat, 'ghp_local_secret_777');

    final raw = LocalStore.readJson('app_state') as Map;
    expect(raw['userLogin'], 'octocat');
    expect(raw['githubPat'], 'ghp_local_secret_777');

    expect(find.text('退出登录'), findsOneWidget);
  });

  testWidgets('非法 PAT（无 ghp_/github_pat_ 前缀）提示且保持未登录', (tester) async {
    final fakeLlm = FakeAiHttpClient();
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));
    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    await tester.enterText(find.byType(TextField).at(0), 'octocat');
    await tester.enterText(find.byType(TextField).at(1), 'sk-legacy-key');
    await tester.tap(find.text('保存并绑定'));
    await tester.pump();

    expect(find.textContaining('无效的 Personal Access Token'), findsOneWidget);
    final container = ProviderScope.containerOf(tester.element(find.byType(AiEndpointsSettingsScreen)));
    expect(container.read(appStateProvider).isLoggedIn, isFalse);
  });

  testWidgets('已登录后退出登录，清空登录态与 PAT', (tester) async {
    final fakeLlm = FakeAiHttpClient();
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));
    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    final container = ProviderScope.containerOf(tester.element(find.byType(AiEndpointsSettingsScreen)));
    container.read(appStateProvider.notifier).loginWithPat(login: 'octocat', pat: 'ghp_abc');
    await tester.pump();

    expect(find.text('退出登录'), findsOneWidget);
    await tester.tap(find.text('退出登录'));
    await tester.pump();

    final state = container.read(appStateProvider);
    expect(state.isLoggedIn, isFalse);
    expect(state.userLogin, '');
    expect(state.githubPat, '');
  });

  testWidgets('保存 LLM 配置写入本地存储；清除后运行时配置回退为空', (tester) async {
    final fakeLlm = FakeAiHttpClient(
      response: {'choices': [{'message': {'content': 'ok'}}]},
    );
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));

    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    // 账号卡占 0/1；LLM 卡片：2=Base URL，3=API Key，4=Model
    await tester.enterText(find.byType(TextField).at(2), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextField).at(3), 'sk-local-test-key');
    await tester.enterText(find.byType(TextField).at(4), 'gpt-4o-mini');

    await tester.tap(find.text('保存').first);
    await tester.pump();

    final raw = LocalStore.readJson('ai_settings') as Map;
    final llm = raw['llm'] as Map;
    expect(llm['baseUrl'], 'https://api.example.com/v1');
    expect(llm['apiKey'], 'sk-local-test-key');
    expect(llm['model'], 'gpt-4o-mini');

    await tester.tap(find.text('清除').first);
    await tester.pump();

    final raw2 = LocalStore.readJson('ai_settings') as Map;
    final llm2 = raw2['llm'] as Map;
    expect(llm2['baseUrl'], '');
    expect(llm2['apiKey'], '');
    expect(llm2['model'], '');
  });

  testWidgets('LLM 未配置：测试连接提示 AI 文案与伴读入口会隐藏', (tester) async {
    final fakeLlm = FakeAiHttpClient();
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));

    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    await tester.tap(find.text('测试连接').first);
    await tester.pump();

    expect(find.text('未配置 LLM 端点，AI 文案与 AI 伴读入口会隐藏'), findsOneWidget);
    expect(fakeLlm.callCount, 0);
  });

  testWidgets('LLM 测试连接鉴权失败 → 弹原因，且不含密钥', (tester) async {
    await seedStore(_seed(llm: {
      'baseUrl': 'https://api.example.com/v1',
      'apiKey': 'sk-secret-777',
      'model': 'gpt-4o-mini',
    }));
    final fakeLlm = FakeAiHttpClient(
      failure: AiFailure(kind: AiFailureKind.auth, message: '鉴权失败（HTTP 401），请检查 API Key'),
    );
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));

    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    await tester.tap(find.text('测试连接').first);
    await tester.pump();

    expect(find.textContaining('鉴权失败'), findsOneWidget);
    final snackbars = tester.widgetList<SnackBar>(find.byType(SnackBar));
    expect(
      snackbars.every((s) => (s.content as Text).data!.contains('sk-secret-777') == false),
      isTrue,
    );
  });

  testWidgets('LLM 测试连接成功 → 弹连接成功', (tester) async {
    await seedStore(_seed(llm: {
      'baseUrl': 'https://api.example.com/v1',
      'apiKey': '',
      'model': 'gpt-4o-mini',
    }));
    final fakeLlm = FakeAiHttpClient(response: {'choices': [{'message': {'content': 'ok'}}]});
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));

    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    await tester.tap(find.text('测试连接').first);
    await tester.pump();

    expect(find.text('LLM 连接成功'), findsOneWidget);
    expect(fakeLlm.callCount, 1);
  });

  testWidgets('生图来源切换为自备端点并持久化；切回 Pollinations 显示免 Key 提示', (tester) async {
    final fakeImage = FakeAiHttpClient(
      response: {
        'data': [
          {'url': 'https://cdn.example.com/cover.png'},
        ],
      },
    );
    final provider = OpenAiImageProvider(
      const AiEndpointConfig(baseUrl: 'https://api.example.com/v1', model: 'dall-e-3'),
      http: fakeImage,
    );

    await pumpScreen(tester, llm: LlmClient(FakeAiHttpClient()), provider: provider);

    // 切到自备端点
    await tester.tap(find.text('自备端点（OpenAI 兼容）'));
    await tester.pump();

    final raw = LocalStore.readJson('ai_settings') as Map;
    expect(raw['imageProvider'], 'openAi');

    // 自备端点字段出现并保存（账号卡占 0/1；生图 5=Base URL，7=Model）
    await tester.enterText(find.byType(TextField).at(5), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextField).at(7), 'dall-e-3');
    await tester.ensureVisible(find.text('保存').last);
    await tester.pump();
    await tester.tap(find.text('保存').last);
    await tester.pump();

    final raw2 = LocalStore.readJson('ai_settings') as Map;
    final image = raw2['image'] as Map;
    expect(image['baseUrl'], 'https://api.example.com/v1');
    expect(image['model'], 'dall-e-3');

    // 切回 Pollinations
    await tester.ensureVisible(find.text('Pollinations（免 Key）'));
    await tester.pump();
    await tester.tap(find.text('Pollinations（免 Key）'));
    await tester.pump();

    expect(find.textContaining('Pollinations 免费档'), findsOneWidget);
  });

  testWidgets('未配置态展示来源标签与端点标题', (tester) async {
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));

    await pumpScreen(tester, llm: LlmClient(FakeAiHttpClient()), provider: provider);

    expect(find.text('未配置'), findsOneWidget);
    expect(find.text('Pollinations 免 Key'), findsOneWidget);
    expect(find.text('LLM 文案端点'), findsOneWidget);
    expect(find.text('生图封面端点'), findsOneWidget);
  });
}
