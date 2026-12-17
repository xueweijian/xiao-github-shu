# design/ —— 设计资产归档（Flutter · 28 屏口径）

## 来源与边界

- **当前主套**：`originals/gituncle-2026/`，14 张移动端海报，每张含 2 个手机屏，共 **28 屏**。海报标注「Designed for Apple Devices / iOS 2026 视觉规范」，Web / Android 适配取值以 `tokens.dart` 现有语义 token 为准。
- **品牌**：中文「小github叔」，英文 **GitUncle**。海报中的 logo 与吉祥物为设计稿示意，**正式实现前需确认是否原创可用**；早期另一套品牌「小Git书」的素材不可复用。
- **早期参考原型**：`originals/poster-01~03-*.webp` + `pages-legacy/`（6 屏），仅布局与信息架构可参考，品牌元素一律不复用；旧说明保留在 `pages-legacy/`，不删除。
- 精确色值 / 字号 / 间距为位图目测近似；设计源文件（Figma）待补，见 `originals/MANIFEST.md` 待补清单。

## 目录

```
design/
├── README.md                     # 本文件
├── originals/
│   ├── MANIFEST.md                # 海报 → 屏幕映射清单（视觉事实来源）
│   ├── gituncle-2026/             # 14 张主套海报（28 屏）
│   ├── poster-01~03-*.webp        # 早期「小Git书」原型（仅参考）
│   └── screens/                   # 早期 6 屏裁剪图（如存在）
├── pages/                         # 28 屏逐页说明（14 个文件 × 2 屏）
├── components.md                  # 组件清单与规格（对应 lib/core/widgets）
├── tokens.md                      # 设计 token 说明（对应 lib/app/theme/tokens.dart）
├── IMPLEMENTATION_PRIORITY.md     # 28 屏实现优先级与里程碑
└── pages-legacy/                  # 旧 6 屏说明（保留，已过时，勿引用）
```

## 28 屏清单（海报 → 文件 → 路由 → 页面类）

| # | 屏幕 | 来源海报 | 页面说明 | 路由 | 页面类 |
|---|---|---|---|---|---|
| 01 | 发现页（双列瀑布流） | `01-discover-hotrank.webp` 左 | [pages/01](pages/01-discover-hotrank.md) | `/discover` | `DiscoverScreen` |
| 02 | 热榜页（1/3/7 天涨星） | `01-discover-hotrank.webp` 右 | [pages/01](pages/01-discover-hotrank.md) | `/hot` | `HotScreen` |
| 03 | 垃圾佬 / NAS 专区 | `03-hardware-download.webp` 左 | [pages/02](pages/02-hardware-download.md) | `/hardware` | `HardwareScreen` |
| 04 | 傻瓜式下载 | `03-hardware-download.webp` 右 | [pages/02](pages/02-hardware-download.md) | `/repo/:id/download` | `DownloadScreen` |
| 05 | 开源斗兽场 PK | `04-arena-alternatives.webp` 左 | [pages/03](pages/03-arena-alternatives.md) | `/arena` | `ArenaScreen` |
| 06 | 开源平替搜一搜 | `04-arena-alternatives.webp` 右 | [pages/03](pages/03-arena-alternatives.md) | `/alternatives` | `AlternativesScreen` |
| 07 | 项目详情 · AI 说人话 | `05-detail-source.webp` 左 | [pages/04](pages/04-detail-source.md) | `/repo/:id` | `RepoDetailScreen` |
| 08 | 源码 · 笔记 · 讨论 | `05-detail-source.webp` 右 | [pages/04](pages/04-detail-source.md) | `/repo/:id/source` | `RepoSourceScreen` |
| 09 | AI 伴读源码 | `06-ai-code-reader.webp` 左 | [pages/05](pages/05-code-reader-visual.md) | `/repo/:id/code` | `CodeReaderScreen` |
| 10 | 泛开源可视化 | `06-ai-code-reader.webp` 右 | [pages/05](pages/05-code-reader-visual.md) | `/visualizations` | `VisualizationsScreen` |
| 11 | 我的 Star 宝库 | `07-star-garden.webp` 左 | [pages/06](pages/06-star-garden-health.md) | `/star-garden` | `StarGardenScreen` |
| 12 | 项目体检 · 照妖镜 | `07-star-garden.webp` 右 | [pages/06](pages/06-star-garden-health.md) | `/repo/:id/health` | `HealthScreen` |
| 13 | 发布开源笔记 | `08-publish-ai-workshop.webp` 左 | [pages/07](pages/07-publish-ai.md) | `/publish` | `PublishScreen` |
| 14 | AI 种草工坊 | `08-publish-ai-workshop.webp` 右 | [pages/07](pages/07-publish-ai.md) | `/publish/ai` | `PublishAiScreen` |
| 15 | 每日盲盒 | `09-daily-blindbox.webp` 左 | [pages/08](pages/08-blindbox-archetype.md) | `/blindbox` | `BlindboxScreen` |
| 16 | 极客成分名片 | `09-daily-blindbox.webp` 右 | [pages/08](pages/08-blindbox-archetype.md) | `/archetype` | `ArchetypeScreen` |
| 17 | 发布项目（授权选仓库） | `10-publish-community.webp` 左 | [pages/09](pages/09-publish-select-wishlist.md) | `/publish/select` | `PublishSelectScreen` |
| 18 | 极客社区玩法（许愿池） | `10-publish-community.webp` 右 | [pages/09](pages/09-publish-select-wishlist.md) | `/wishlist` | `WishlistScreen` |
| 19 | 私密笔记列表 | `11-private-notes.webp` 左 | [pages/10](pages/10-notes.md) | `/notes` | `NotesListScreen` |
| 20 | 灵感编辑器（Markdown） | `11-private-notes.webp` 右 | [pages/10](pages/10-notes.md) | `/notes/editor` | `NoteEditorScreen` |
| 21 | 我的主页 | `12-profile-follow.webp` 左 | [pages/11](pages/11-profile-bloggers.md) | `/me` | `ProfileScreen` |
| 22 | 宝藏博主追更 | `12-profile-follow.webp` 右 | [pages/11](pages/11-profile-bloggers.md) | `/bloggers` | `BloggersScreen` |
| 23 | 全局智能搜索 | `13-search-awesome.webp` 左 | [pages/12](pages/12-search-collections.md) | `/search` | `SearchScreen` |
| 24 | Awesome 宝藏合集 | `13-search-awesome.webp` 右 | [pages/12](pages/12-search-collections.md) | `/collections` | `CollectionsScreen` |
| 25 | 消息中心 | `14-message-collab.webp` 左 | [pages/13](pages/13-messages-teamup.md) | `/messages` | `MessagesScreen` |
| 26 | 组队求贤广场 | `14-message-collab.webp` 右 | [pages/13](pages/13-messages-teamup.md) | `/team-up` | `TeamUpScreen` |
| 27 | 欢迎首屏 | `15-welcome-auth.webp` 左 | [pages/14](pages/14-welcome-auth.md) | `/welcome` | `WelcomeScreen` |
| 28 | GitHub 授权登录 | `15-welcome-auth.webp` 右 | [pages/14](pages/14-welcome-auth.md) | `/auth/github` | `OAuthConsentScreen` |

## 视觉验收方式

1. `flutter pub get` 后 `flutter run` / `flutter build web --wasm` 起本地站点。
2. 移动端视口 **390×844** 逐页截图，与 `originals/gituncle-2026/*.webp` 并排比对；Web 端按响应式收拢到同口径栅格。
3. 比对结论写入 PR 描述：一致 / 差异项 / 差异原因；有意差异（新增徽章、文案微调）必须写明。
4. 未截图比对的页面不算完成；关键逻辑（排序、涨星、格式化）需有单测覆盖。

## 与设计图的已知差异（有意为之）

| 项 | 设计图 | 本项目实现 | 原因 |
|---|---|---|---|
| 封面图 | 真实产品截图 | 渐变海报 + emoji（`CoverArt`） | 客户端不直连 GitHub，截图由 BFF 代理；无图项目离线可复现 |
| 详情徽章 | 部分未标注 | 新增「部署门槛 / 存活率」徽章 | V1 杀手锏，只用仓库级公开数据可判定 |
| 涨星角标 | 无 | 热榜卡片新增 `+1.2k` | 热榜核心信息，1/3/7 天榜单需看出增量 |
| 品牌素材 | 海报 logo / 吉祥物示意 | 上线前需确认原创可用 | 避免使用未授权品牌资产 |

## 已知限制

- **GitHub 推送凭据缺失**：当前为离线演示数据，OAuth 换 token、加星同步、私有仓库读取均未接真实服务端。
- **二进制设计图未入远端**：海报为会话上传位图，源链接临时可能过期；入库后以仓库文件为准。
- **无 Figma 源文件**：色值 / 字号 / 间距为目测近似，待设计源文件补齐后校准。
- **SEO 局限**：Flutter Web 为 SPA 渲染，首屏 SEO 弱；缓解方式为静态壳 + 热门仓库由 BFF 生成静态页（见 `docs/02-architecture.md`）。
- **种子数据为离线演示**：`seed_data.dart` 仅供开发 / 测试 / 截图验收；真实数据由 BFF 聚合 GitHub + AI 文案后下发。
