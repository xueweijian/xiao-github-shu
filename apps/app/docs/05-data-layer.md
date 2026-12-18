# 05 · 数据层（GitHub API 客户端 + BFF 适配 + 种子兜底）

> 范围：`lib/core/api/**`、`test/api/**`，以及在 `lib/core/providers/catalog.dart` 末尾追加的远端 providers。
> 目标：把已安装但未使用的 dio / retrofit / json_serializable 真正接起来，形成可测试、可注入 fake、离线可兜底的数据层。

## 1. 分层结构

```
页面（features/*）
   │  watch（现有页面仍读种子 provider；新接入点见第 6 节）
   ▼
Provider 层（catalog.dart）
   dioProvider ──▶ githubApiProvider ──▶ repoRemoteSourceProvider ──▶ repoRepositoryProvider
   (Dio 配置)      (retrofit 客户端)      (RepoRemoteSource)              (RepoFeedResult)
                                          ▲ 真实实现 GithubRepoRemoteSource
                                          ▲ 测试可覆盖为 FakeRepoRemoteSource
   ▼
BFF 适配层（bff_mapper.dart）：GithubRepoDto ──纯函数幂等映射──▶ Repo / Author
   ▼
DTO 层（github_dto.dart）：json_serializable 解析 GitHub REST 响应
   ▼
HTTP 层（dio 5.x）：拦截器注入 UA / Accept / 可选 Token，8s 超时
```

- `GithubApi`（retrofit 契约）：只声明路由，不写请求拼装代码。
- `GithubRepoRemoteSource`：把搜索 / 单仓接口翻译成领域调用。
- `RepoRepository`：远端优先，失败 / 超时 / 空结果兜底本地种子，**永不向页面抛异常**。
- `FakeRepoRemoteSource`：可配置固定列表、延迟、异常，供测试与离线演示注入。

## 2. DTO → 领域模型映射规则

映射函数：`repoFromDto(GithubRepoDto)`（`lib/core/api/bff_mapper.dart`），无副作用、幂等。

| 领域字段 | 来源 / 兜底规则 |
| --- | --- |
| `id` | `gh:<full_name>` |
| `owner` / `name` | DTO `owner.login` / `name` |
| `descriptionEn` | `description ?? ''` |
| `titleZh` | 兜底为仓库名；**AI 中文标题由 BFF 侧补齐**，客户端不做翻译 |
| `summaryZh` | 兜底为英文描述；**AI 痛点简介由 BFF 侧补齐** |
| `tags` | `topics`（最多 8 条） |
| `category` | 固定 `RepoCategory.recommend`；**AI 分类由 BFF 侧补齐** |
| `language` | DTO `language`，可空 |
| `license` | `license.spdx_id`；缺失 / 空串 → `'未知'` |
| `stats.stars` / `stats.forks` | `stargazers_count` / `forks_count`；其余聚合指标留 0 |
| `languages` | 有语言 → 单条 `LanguageSlice(language, 100)`；无语言 → 空列表 |
| `coverIndex` | `id.hashCode.abs() % 8`（与 8 组封面渐变对齐；数据层不 import 主题层） |
| `createdAt` / `updatedAt` | ISO 8601 取 `yyyy-MM-dd`；解析失败保留原始串前缀 |
| `snapshots` | 仅一条 `updatedAt 当日` 快照；历史 Star 曲线由 BFF 补齐 |
| `deployLevel` | 固定 `DeployLevel.cli` |
| `health` | 固定 `HealthLevel.thriving` |
| `author` | `authorFromDto(owner)`：`avatarText` 取 login 首字母大写，`colorIndex` 取模 |
| `likes` | 0（点赞是客户端交互态，不入远端模型） |
| `demoUrl` | `html_url` |
| `genuine` | 默认 90；自来水占比由 BFF 结合 Star 快照推算 |

> 约定：真实环境由 BFF 聚合 GitHub 数据 + AI 文案后下发；客户端直连 GitHub API 只是兜底通路，缺文案 / 缺分类的字段一律给保守默认值，不在端上做 AI 推断。

## 3. 兜底策略（RepoRepository）

`RepoFeedResult { repos, source, error }`：

- `source: 'remote'`：远端成功且列表非空，`error` 为 `null`。
- `source: 'seed'`：进入兜底，`error` 记录原因（异常文案 / 空列表 / 未找到），`repos` 为本地种子。

触发兜底的全部情形：

1. 远端抛任何异常（`DioException` 超时 / 5xx / 401 / 限流 / 网络不可达，或其他 `Object`）；
2. 远端返回空列表；
3. `fetch(fullName)` 远端查不到单仓 → 先在种子里按 `fullName` 匹配，匹配不到返回整份种子；
4. `search(query)` 远端失败 / 空列表 → 回退种子里按关键词本地匹配的结果（匹配不到返回空列表）。

仓储层 `try/catch` 包住所有远端调用，页面拿到的永远是一个可渲染的结果对象。

## 4. 如何注入 Fake

```dart
// 测试 / 离线演示：覆盖远端数据源 provider
final fake = FakeRepoRemoteSource(
  repos: sampleRepos,
  error: DioException(requestOptions: reqOpts, type: DioExceptionType.connectionTimeout),
  delay: const Duration(milliseconds: 50),
  byFullName: (name) => /* 单仓覆盖 */,
);

final container = ProviderContainer(
  overrides: [repoRemoteSourceProvider.overrideWithValue(fake)],
);
// container.read(repoRepositoryProvider) 即使用 fake 数据源
```

`FakeRepoRemoteSource` 实现 `RepoRemoteSource` 契约，可替换真实 `GithubRepoRemoteSource`。

## 5. 超时 / Token / 速率限制

- **超时**：`connectTimeout` / `receiveTimeout` 均为 4s（`dioProvider`；测试 / 弱网下快速兜底种子，不挂起页面）。
- **强制请求头**：拦截器对每个请求注入 `Accept: application/vnd.github+json` 与 `User-Agent: gituncle`（GitHub API 强制要求 UA，缺失会被拒）。
- **Token（可选）**：通过 `--dart-define=GITUNCLE_GITHUB_TOKEN=<token>` 传入；非空时拦截器 / 默认头附带 `Authorization: Bearer <token>`。
  - 匿名：REST 搜索接口限流 10 次/分钟，其余接口 60 次/小时；
  - 带 Token：提升到 5000 次/小时；搜索接口额度另计。
- **限流处理**：403 / 429 由仓储层 catch 后走种子兜底，不弹错误页；后续可在拦截器里加 `X-RateLimit-Remaining` 记录与退避重试。

## 6. 页面消费现状与 provider 映射

### 6.1 已接入远端的页面（种子先行 → 远端到达后升级；失败 / 超时 / 空回退本地）

| 页面 | Provider 链路 | 行为与兜底 |
| --- | --- | --- |
| 发现趋势流 | `trendingFeedProvider`（`FutureProvider<RepoFeedResult>`）→ `repoRepositoryProvider.trending()` | 种子先显示；远端成功采用远端列表；失败 / 超时 / 空列表回退本地 `feedProvider`。页面展示来源 chip（`GitHub 实时` / `本地种子兜底`）、失败原因小字与重试（`invalidate` 远端 provider）。 |
| 热榜 | `hotReposProvider` → `trendingFeedProvider` | 远端成功用远端 repos；加载中 / 兜底 / 失败回退本地 `allReposProvider`（行为与既有 `hotProvider` 一致）。 |
| 仓库详情页 | `repoDetailProvider(id)`（聚合态 `RepoDetailState`）→ `repoDetailRemoteProvider(id)`（`FutureProvider<RepoFeedResult>`）→ `repoRepositoryProvider.fetch(fullName)` | 先用 `allReposProvider` 里的种子 / 已发布仓库立即渲染（不阻塞、不空白）；远端成功且字段更全时替换；远端未找到 / 失败 / 超时保持种子。页面展示来源 chip、失败原因小字与重试；`repoSourceScreen` 跟随同一 family provider，不重复发请求。 |
| 全局搜索 | `searchRemoteProvider(query)`（`FutureProvider<RepoFeedResult>`）→ `repoRepositoryProvider.search(query)`；本地匹配仍走既有 `searchProvider(query)` | 空 query 直接返回本地结果且**不发请求**；输入后本地结果立即可见，远端 `searchRepos`（`repoFromDto` 映射）到达后升级；失败 / 空回退本地种子匹配。热搜标签、社区求助广场、合集 / 平替入口、无结果空态保持不变。 |

### 6.2 仍为种子的页面（暂无对应远端契约，保留种子兜底；后续按 6.3 顺序迁移）

| 页面 / 数据 | Provider | 种子来源 |
| --- | --- | --- |
| 许愿池 | `wishesProvider` | `seedWishes`（`appState` 未初始化时回退种子） |
| 组队求贤 | `teamUpsProvider` | `seedTeamUps` |
| 消息通知 | `messagesProvider` | `seedMessages` |
| 博主 / 关注 | `bloggersProvider` | `seedBloggers` |
| 合集 | `collectionsProvider` / `collectionProvider` | `seedCollections` |
| 开源平替 | `alternativesProvider` / `alternativesCatalogProvider` | `seedAlternatives` |
| 硬件场景 | `hardwareScenesProvider` | `seedHardwareScenes` |
| 下载资产 | `downloadsProvider` | `seedDownloads` |
| 代码文件 | `codeFilesProvider` | `seedCodeFiles` |
| 可视化展示 | `visualizationsProvider` | `seedVisualizations` |
| 盲盒 / 原型卡片 / 设备画像 | `blindboxProvider` / `archetypeProvider` / `deviceProfileProvider` | 对应种子常量 |
| 体检报告 | `healthReportProvider` | 由 `repoProvider` 仓库本地推导 |
| 笔记 / 评论 | `notesProvider` / `noteForRepoProvider` / `repoCommentsProvider` | `seedNotes` / `seedComments`（客户端交互态，不入远端模型） |
| 我的 Star / 收藏 / 点赞 | `starredReposProvider` / `savedReposProvider` / `likedReposProvider` | 从 `allReposProvider` 按客户端 id 集选取 |

### 6.3 后续路线

1. BFF 上线后，把 `GithubApi` 的 baseUrl 切到 BFF 域名，DTO 映射与仓储兜底逻辑保持不变；
2. 合集 / 博主 / 愿望 / 组队等社区数据需要 BFF 提供对应接口后，再按本表逐行切换；切换时同样保留种子 fallback；
3. 远端聚合指标（贡献者 / 讨论数 / 假水鉴定 / 中文支持）由 BFF 补齐，端上不做 AI 推断。

## 7. 代码生成命令

```bash
export PATH=/home/user/sdk/flutter/bin:$PATH
dart run build_runner build --delete-conflicting-outputs
```

生成物（保留在 `lib/core/api/`）：

- `github_dto.g.dart`：json_serializable 的 `fromJson` / `toJson`；
- `github_api.g.dart`：retrofit_generator 的 `_GithubApi` 实现。

> 备注：retrofit_generator 10.3.4 不支持返回 `Future<List<dynamic>>`（内部对 `dynamic` 内层类型做空值解引用崩溃），因此可选的 stargazers 列表接口未声明；后续需要星标者列表时，应定义具体 DTO 再返回 `Future<List<GithubUserDto>>`。
> 生成文件头部已自带 `// ignore_for_file: type=lint`，`flutter analyze` 对生成物无告警。

## 8. 依赖清单与用途

| 依赖 | 版本（锁定） | 数据层用途 | 状态 |
| --- | --- | --- | --- |
| `dio` | 5.11.1 | HTTP 客户端：超时、拦截器、自定义 `HttpClientAdapter` 测试注入 | **已实际使用** |
| `retrofit` | 4.10.0 | 声明式 REST 客户端契约（`@RestApi` / `@GET` / `@Path` / `@Query`） | **已实际使用** |
| `retrofit_generator` | 10.3.4（dev） | 生成 `_GithubApi` 实现 | **已实际使用** |
| `json_annotation` | 4.12.0 | DTO 的 `@JsonSerializable` / `@JsonKey` 注解 | **已实际使用** |
| `json_serializable` | 6.15.2（dev） | 生成 DTO 的 `fromJson` / `toJson` | **已实际使用** |
| `freezed` / `freezed_annotation` | 4.0.3 / 3.1.0 | 不可变值对象 + 深拷贝 | **本层未使用**：领域模型按契约手写为不可变值对象；若后续需要 `copyWith` 之外的深拷贝 / 合并能力再启用，否则可建议 Organizer 移除以精简依赖。 |

## 9. 测试覆盖

### 9.1 `test/api/`（29 例全绿）

- DTO：完整字段映射；null / 缺失字段容错；搜索聚合与用户解析。
- retrofit 客户端：自定义适配器断言 `/search/repositories` 路径、`q` / `sort=stars` 等 query、UA / Accept 头；`/repos/owner/repo` 路径；`/users/{login}` 路径。
- 仓储：远端成功 `source=remote`；`DioException` 兜底 `source=seed` 且 `error` 非空、不抛；空列表兜底；单仓未命中种子匹配；单仓命中 remote；搜索远端成功 / 失败 / 空列表兜底。
- Fake：固定列表 / `byFullName` / `bySearch` 覆盖 / 抛指定异常 / 延迟；`trendingCalls` / `repoCalls` / `searchCalls` 调用计数。
- 映射性质：同一 DTO 两次映射字段相等（幂等）；兜底默认值符合约定。
- Provider：`dioProvider` 超时与请求头；api → source → repository 链路类型；fake 可覆盖注入；`hotReposProvider` 远端 / 兜底切换。
- 详情通路：`repoDetailProvider` 种子先行、远端成功升级；远端失败 / 超时保持种子并记录原因；重试 `invalidate` 后调用计数递增。
- 搜索通路：`searchRemoteProvider` 空 query 不发远端请求；远端成功升级远端列表；远端失败 / 空列表回退本地种子匹配。

### 9.2 `test/features/repo/`、`test/features/search/`（widget 测试）

- 详情页：既有种子渲染、Star 切换、空态、避坑宝典、Demo 提示用例保持不变；新增远端成功（chip `GitHub 实时` + 远端仓库）、远端失败（chip `本地种子兜底` + 失败原因 + 重试再次请求）、远端延迟（种子先行，到达后升级）三态。
- 源码页：跟随 `repoDetailProvider` 同一 family provider；既有评论发送 / 排序用例保持不变。
- 搜索页：既有热搜标签、本地匹配、求助广场 toast 用例保持不变；新增空 query 不发请求、远端成功升级远端结果、远端失败回退本地种子三态。
