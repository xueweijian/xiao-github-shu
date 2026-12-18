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
  }) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            llmClientProvider.overrideWith((ref) => llm),
            coverImageProviderProvider.overrideWith((ref) => provider),
          ],
          child: const MaterialApp(home: AiEndpointsSettingsScreen()),
        ),
      );

  testWidgets('保存 LLM 配置写入本地存储；清除后运行时配置回退为空', (tester) async {
    final fakeLlm = FakeAiHttpClient(
      response: {'choices': [{'message': {'content': 'ok'}}]},
    );
    final provider = PollinationsImageProvider(probe: FakeProbe(status: 200));

    await pumpScreen(tester, llm: LlmClient(fakeLlm), provider: provider);

    // LLM 卡片：TextField 0=Base URL，1=API Key，2=Model
    await tester.enterText(find.byType(TextField).at(0), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextField).at(1), 'sk-local-test-key');
    await tester.enterText(find.byType(TextField).at(2), 'gpt-4o-mini');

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

    // 自备端点字段出现并保存（按钮可能在视口外，先滚动到可见）
    await tester.enterText(find.byType(TextField).at(3), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextField).at(5), 'dall-e-3');
    await tester.ensureVisible(find.text('保存').last);
    await tester.pump();
    await tester.tap(find.text('保存').last);
    await tester.pump();

    final raw2 = LocalStore.readJson('ai_settings') as Map;
    final image = raw2['image'] as Map;
    expect(image['baseUrl'], 'https://api.example.com/v1');
    expect(image['model'], 'dall-e-3');

    // 切回 Pollinations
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
