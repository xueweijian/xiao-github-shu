# 11 · AI 端点接入约定（LLM 文案 + 生图封面）

> 范围：Flutter 工程 `apps/app`（包名 gituncle）内两个「用户自备端点」客户端——LLM 文案/伴读，以及封面生图；生图默认走免 Key 的 Pollinations provider，可切换自备 OpenAI 兼容端点。
> 所有权：`apps/app/lib/core/ai/**`、`apps/app/lib/features/settings/**`、`apps/app/lib/app/router.dart`（仅 `/settings` 路由）、`apps/app/lib/features/profile/presentation/profile_screen.dart`（仅入口）、`apps/app/test/ai/**`、`apps/app/test/features/settings/**`，以及本文档。不修改 `pubspec.yaml`、数据层、既有组件与既有测试；不新增第三方依赖（仅使用已有 `dio` + 手写 JSON 解析）。

## 1. 核心约定（先读）

### 1.1 文本类 AI（LLM）：未配置 = 功能不存在

- **不做**「未配置就返回本地模板、假装 AI」的半残废功能。
- 服务层暴露 `bool get isAvailable`（已配置 `baseUrl` + `model`；API Key 可留空，用于本地无鉴权端点）。
- `generate(...)` 在未配置时返回 `null`（对应 `AiCopyResult.available = false`），**不发任何网络请求**。
- 调用方（发布页文案、AI 伴读入口）据此**隐藏入口**；只有配置了端点，入口才出现。
- 发布页/工坊页的本地语气模板 `_tpl` 已从 AI 路径删除；服务层**不得**把本地模板包装成 AI 结果兜底返回。

### 1.2 生图：provider 抽象 + 默认免费 provider，失败只回退渐变封面

- 生图能力抽象为 `CoverImageProvider` 接口，默认实现为 Pollinations（免 Key、免费），可切换为用户自备的 OpenAI 兼容端点。
- 任何 provider 失败必须返回**类型化失败**（`AiFailure`），由服务层兜底；**唯一允许的视觉兜底是渐变封面**——它是真实的非 AI 视觉，不是假 AI。本轮不把 b64 图片落盘。

### 1.3 配置来源优先级

运行时设置页 > dart-define 编译期 > 未配置。

- 运行时：设置页保存到本机 `shared_preferences`（key `ai_settings`）。
- dart-define：编译期注入，见第 5 节。
- 未配置：文本 AI 入口隐藏；生图回退渐变封面。

## 2. 代码结构与公开 API

`lib/core/ai/` 下分层：

| 文件 | 职责 |
| --- | --- |
| `config.dart` | `AiEndpointConfig`（baseUrl/apiKey/model，`isConfigured`、掩码、序列化）、`AiSettings`、`AiDartDefineDefaults`、`AiSettingsResolver`、枚举 `AiConfigSource` / `AiEndpointKind` / `ImageProviderKind` |
| `result.dart` | `AiResultSource{remote, fallback}` |
| `http_client.dart` | `AiFailure{kind, message}`、`AiFailureKind{auth, client, server, timeout, network, rateLimit, parse, unknown}`、`AiHttpClient` / `DioAiHttpClient`、`HttpProbe` / `DioHttpProbe`、`normalizeBaseUrl`、`mapDioFailure` |
| `llm_client.dart` | `LlmChatMessage`、`LlmClient.chat`，解析 `choices[0].message.content` |
| `cover_provider.dart` | 抽象 `CoverImageProvider`、`CoverImageResult{url?, source}` |
| `pollinations_provider.dart` | `PollinationsImageProvider`（默认 provider）、URL 构造、尺寸上限裁剪 |
| `openai_image_provider.dart` | `OpenAiImageProvider`（自备端点），解析 `data[0].url` / `data[0].b64_json` |
| `cover_service.dart` | `CoverImageService`：远端优先，失败回退渐变封面，永不抛异常 |
| `copy_service.dart` | `AiCopyService`：`isAvailable` 透传；未配置/失败/空文案返回 null，不抛异常 |
| `providers.dart` | 可读写设置态 + 客户端 + provider + 服务层的 Riverpod 绑定；测试可 override 任意一层 |

### 2.1 Provider 接口签名

```dart
abstract class CoverImageProvider {
  String get id;
  bool get isAvailable;
  Future<CoverImageResult> generate({required String prompt, int width, int height});
}

class CoverImageResult {
  final String? url;
  final AiResultSource source; // remote 远端可用；fallback 回退渐变封面
  bool get isRemote => source == AiResultSource.remote;
}
```

### 2.2 LLM 服务签名

```dart
class AiCopyService {
  bool get isAvailable; // = settings.llm.isConfigured
  Future<AiCopyResult?> generate({required String repoName}); // 未配置/失败/空文案 → null
}

class AiCopyResult {
  final String text;
  final AiResultSource source;
}
```

## 3. 生图 provider 细节

### 3.1 Pollinations（默认，免 Key、免费）

- **直出 URL 形式**（以官方 APIDOCS 为准，见文末参考链接）：

  ```text
  https://image.pollinations.ai/prompt/{Uri.encodeComponent(prompt)}?width=W&height=H&model=flux&seed=...
  ```

  - `prompt` 必须做 URI 编码（空格、`&` 等特殊字符转义）。
  - 可选参数：`width` / `height` / `model` / `seed` / `nologo` / `enhance` / `private` / `safe`；`seed` 可空。
- **免费档限制**（截至本文档核对版本）：
  - **限频**：按 IP 限流，约 45 秒 1 张；超速返回 `402`（x402 付费要求）或 `429`（限流，带 `Retry-After`）。失败必须是类型化 `AiFailureKind.rateLimit`，错误信息里**带上下次可用时间**（来自 `Retry-After` 或默认 45 秒），供调用方提示用户。
  - **水印**：免费档结果带 Pollinations 小水印。
  - **面积上限**：768×768；请求尺寸超过上限时等比缩到上限内（宽高均不超过 768，面积不超过 768×768）。
  - **单一模型**：本轮固定 `flux`（flux.1-schnell），不做多模型选择。
  - **公开缓存**：结果公开可被缓存/读取，不要在 prompt 里携带敏感信息。
  - **尽力而为**：provider 可用性不保证；失败必须返回类型化失败，由 `CoverImageService` 回退渐变封面。
- **可用性**：`isAvailable = true`（免 Key，无需自备配置）；但「可用」不等于「当次一定出图」。

### 3.2 自备 OpenAI 兼容端点

- 配置三项：`base_url` / `api_key` / `model`。
- 请求：`POST {baseUrl}/images/generations`，body：

  ```json
  { "model": "...", "prompt": "...", "size": "768x768" }
  ```

- 响应解析：`data[0].url` 优先；仅有 `data[0].b64_json` 时，本轮不做本地落盘，结果记为 `source: fallback`、`url: null`，调用方继续走渐变封面。
- 鉴权：`api_key` 仅在 `Authorization: Bearer <key>` 请求头使用。
- `isAvailable = baseUrl` 与 `model` 均非空。

### 3.3 Provider 选择与回退

- 设置页「生图来源」：Pollinations（默认，免 Key）/ 自备端点（OpenAI 兼容）。
- 选「自备端点」但未配置齐 `baseUrl` + `model` 时：provider 解析回退到 Pollinations，页面提示「未配置自备端点，将回退 Pollinations」。
- 「自备端点」下的测试连接：先校验 provider 是否可用；不可用则提示回退，不发请求。

## 4. 设置页

- 路由：`/settings`（`AiEndpointsSettingsScreen`）；profile 宫格提供「AI 端点设置」入口。
- **LLM 卡片**：Base URL / API Key / Model 三项输入；页面明示「未配置时，AI 文案与 AI 伴读入口会隐藏」。
- **生图卡片**：来源切换（Pollinations 免 Key / 自备端点）；自备端点下展开 Base URL / API Key / Model 三项。
- **操作**：测试连接、保存、清除；保存后提示「端点已保存到本机」；清除后运行时配置回退为空。
- **来源标签**：标注当前端点来自「运行时设置 / dart-define 编译期 / 未配置」。

## 5. dart-define 编译期变量

| 变量 | 作用 | 对应端点 |
| --- | --- | --- |
| `AI_LLM_BASE_URL` | LLM 端点 Base URL | LLM 文案/伴读 |
| `AI_LLM_API_KEY` | LLM API Key（本地无鉴权端点可留空） | LLM 文案/伴读 |
| `AI_LLM_MODEL` | LLM 模型名 | LLM 文案/伴读 |
| `AI_IMAGE_BASE_URL` | 自备生图端点 Base URL | 封面生图 |
| `AI_IMAGE_API_KEY` | 自备生图 API Key | 封面生图 |
| `AI_IMAGE_MODEL` | 自备生图模型名 | 封面生图 |

优先级：设置页运行时值 > 上述 dart-define > 未配置。测试中通过显式传入，不依赖编译期常量。

## 6. 接口与失败映射约定

### 6.1 LLM（OpenAI 兼容）

- 请求：`POST {baseUrl}/chat/completions`
- body：`{ "model": "...", "messages": [{ "role": "user", "content": "..." }], "temperature": ... }`
- 解析：`choices[0].message.content`；缺 `choices`、`content` 为空/纯空白 → 失败或空结果。
- 超时：30 秒（连接 / 接收 / 发送）。

### 6.2 生图（OpenAI 兼容）

- 请求：`POST {baseUrl}/images/generations`
- body：`{ "model": "...", "prompt": "...", "size": "WxH" }`
- 解析：`data[0].url` 或 `data[0].b64_json`；`data` 缺失/为空、对象内两者皆无 → `AiFailureKind.parse`。

### 6.3 类型化失败映射

| 场景 | `AiFailureKind` |
| --- | --- |
| 401 / 403 | `auth` |
| 402 / 429（含 `Retry-After`） | `rateLimit`，message 带下次可用时间 |
| 5xx | `server` |
| 连接 / 接收 / 发送超时 | `timeout` |
| 网络不可达 / 连接拒绝 | `network` |
| 响应解析失败 | `parse` |
| 其余客户端错误 | `client` / `unknown` |

- `baseUrl` 做尾斜杠规范化，避免双斜杠路径。
- 错误 `message` **不得包含密钥原文**；`toString()` / 日志中密钥一律掩码（保留前 4 位 + `***`）。

## 7. 密钥安全与合规

- 密钥只在本机 `shared_preferences` 存储；不写服务端、不写 analytics、不进日志。
- 仅在请求头 `Authorization: Bearer <key>` 使用；URL query 形式仅限无法设置头的场景，不在本工程使用。
- 页面明示：密钥仅保存在本机，清除后即失效。
- 不把本地模板误标为 AI 生成；AI 文案/伴读入口在未配置时整体隐藏。

## 8. 测试清单（`test/ai/**`、`test/features/settings/**`）

- **LLM 客户端**：成功解析；空 Key 不记录密钥；缺 `choices` / 空 content；401 / 500 / 超时；baseUrl 斜杠规范化。
- **未配置语义**：`isAvailable = false`；`generate` 返回 null；**不发请求**（`callCount = 0`）。
- **Pollinations provider**：
  - URL 构造：prompt 编码（空格 / `&` 转义）、`model=flux`、尺寸超 768×768 等比裁剪、`seed` 可空；
  - 402 / 429（带 `Retry-After`）→ 类型化 `rateLimit` 失败，含下次可用时间；500、超时失败；`isAvailable`；
  - 全程注入式/fake http 与 probe，**不发真实网络请求**。
- **自备 OpenAI 生图 provider**：返回 `url` 成功；仅 `b64_json` → `url: null` / fallback；`data` 为空 / 对象空 → parse 失败；401 / 500 / 超时；未配置 `isAvailable=false` 且不发请求；错误信息不含密钥。
- **服务层**：CopyService 未配置 null / 成功 remote / 401 null / 超时 null / 空文案 null；CoverService Pollinations 200 remote、402 fallback、500 fallback；OpenAi 未配置 fallback、成功 remote、b64 fallback、401 fallback、超时 fallback。
- **设置页 widget**：保存写入本地存储；清除回空；LLM 未配置提示隐藏入口；鉴权失败弹原因且 toast 内容不含密钥；测试连接成功；生图来源切换持久化、切回 Pollinations 显示免 Key 提示；未配置态标签与标题。
- 既有测试不删除；测试包名 import 前缀 `package:gituncle/...`。

## 9. 迁移到 BFF（后续路线）

1. **后端代发密钥**：LLM 与生图请求改由自有 BFF 转发，终端不再持有第三方 API Key；本机仅存用户授权态。
2. **会话与限流在服务端**：45 秒/IP 限频、重试退避、配额统计落到 BFF；客户端只消费结构化结果。
3. **图片落盘与缓存**：生图结果由 BFF 落盘/对象存储，终端拿到稳定 CDN URL；b64 直接落盘的分支在本轮不实现。
4. **合规标识**：AI 生成内容在产品侧做明示；本地模板与 AI 结果在 UI、埋点上明确区分。
5. **降级策略**：BFF 不可用时，文本 AI 入口隐藏；封面回退渐变封面（真实非 AI 视觉），不出现伪造的 AI 结果。

## 10. 已知限制

- 本轮生图默认仅单一模型 `flux`；Pollinations 免费档带小水印、公开缓存、面积上限 768×768、按 IP 限频。
- 自备端点仅解析 `url` / `b64_json`；b64 本轮不落盘，走渐变封面。
- 密钥本地存储不加密；如后续要求更强保护，需接入系统级安全存储。
- 端点配置为静态轮询；运行时修改后下次读取生效，不做热更新广播。

## 11. 页面接线（07a 发布页 / 07b 种草工坊 / 05a 源码伴读）

> 接线层只消费第 2 节的服务层 Provider，不改 `lib/core/ai/**`、路由表与 core 组件。

- **07a `publish_screen.dart`**：`ref.watch(aiCopyServiceProvider).isAvailable` 为真才渲染「AI 种草工坊」入口卡片；未配置时入口**完全不渲染**（不是置灰 / disabled）。封面行追加「✨ AI 生成封面」入口（`coverImageServiceProvider.isAvailable` 为真，默认 Pollinations 恒真）；点击用「项目名 + 简介（若已填）」拼 prompt 调 `coverImageServiceProvider.generate(prompt)`：`isRemote && url != null` → `Image.network(url)`（`errorBuilder` 回退渐变）并选中；fallback → toast「封面生成失败，已回退渐变封面」并保持渐变选中态；全程 loading 防重复、`mounted` 检查、不抛异常。
- **07b `publish_ai_screen.dart`**：未配置（`!isAvailable`）整页空态——标题「AI 种草工坊未启用」、引导去 `/settings`，不渲染输入框 / 生成按钮 / 任何本地模板结果；已配置保留表单，`_generate()` 真 await `aiCopyServiceProvider.generate(...)`，返回文本按行拆（首行标题、其余正文）生成候选卡（保留「复制」「用作发布」）；返回 null → 失败 toast 且**不出任何假文案**。本地模板 `_tpl`/`_build` 已删除（用户拍板：未配置 Key 的文本 AI 不存在，不允许假 AI）。
- **05a `code_reader_screen.dart`**：未配置时整个底部 `_AiAskBar`（Key `ai-ask-bar`）不渲染；已配置时 `_askAi()` 调 `generate(repoName: 当前文件 path / 仓库标题, description: '<问题> + 前 N 行代码片段', style: '代码伴读')`，成功显示回答卡，null → 失败 toast；已去掉「演示回答」硬编码。页面上「AI 一句话总结」「✨ 叔帮你看看这段代码」为本地静态解释，非模型生成，保留不动。
- 测试（`test/features/publish/**`、`test/features/repo/code_reader_screen_test.dart`）全部用 override 的 fake 服务，**不发真实网络**。

## 参考

- Pollinations APIDOCS：`https://github.com/pollinations/pollinations/blob/main/APIDOCS.md`
- OpenAI 兼容图片生成：`POST /images/generations`，响应 `data[0].url` / `data[0].b64_json`
- OpenAI 兼容对话：`POST /chat/completions`，响应 `choices[0].message.content`
