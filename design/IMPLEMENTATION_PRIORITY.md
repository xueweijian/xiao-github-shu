# 28 屏实现优先级与里程碑

排序原则：**先让主链路（刷 → 看 → 授权 → 我的）跑通并可验收，再补齐账号 / 内容闭环，最后上增强玩法。** 优先级对应 `design/pages/` 逐页说明与 `lib/features/` 下的页面类。

## P0 —— 主链路（必须与设计图逐页截图比对）

目标：新用户从进入到看完一个仓库、完成授权、查看自己档案的闭环。

| 屏 | 路由 | 页面类 | 验收要点 |
|---|---|---|---|
| 01 发现页 | `/discover` | `DiscoverScreen` | 双列瀑布流 + 频道 / Tab 过滤，空态与骨架齐全；卡片可进详情。 |
| 07 项目详情 | `/repo/:id` | `RepoDetailScreen` | 效果图 / 中文简介 / 标签 / 徽章 / 双 CTA / 底部操作栏；点赞 Star 收藏写入状态。 |
| 08 源码 · 笔记 · 讨论 | `/repo/:id/source` | `RepoSourceScreen` | 分段切换；评论增赞 / 发表；关联笔记入口。 |
| 27 欢迎首屏 | `/welcome` | `WelcomeScreen` | 品牌主张 + 登录 / 随便逛逛两条路径；`onboardingSeen` 持久化。 |
| 28 GitHub 授权 | `/auth/github` | `OAuthConsentScreen` | 最小 scope 清单 + 禁止项明示；确认 / 取消状态正确，不落地 Secret。 |
| 21 我的主页 | `/me` | `ProfileScreen` | 统计、收藏 / 笔记入口、订阅开关；未登录空态引导。 |

底座一并落地：`tokens.dart` 语义 token、`app_shell.dart` / `repo_widgets.dart` / `app_bottom_nav.dart` 基础组件、`appStateProvider` / `catalog.dart` 状态与派生数据、榜单 / 格式化纯函数单测。

## P1 —— 账号与内容闭环

目标：热榜、搜索、发布、笔记、宝库、许愿、博主追更形成可回访的工具闭环。

| 屏 | 路由 | 页面类 | 说明 |
|---|---|---|---|
| 02 热榜页 | `/hot` | `HotScreen` | 总榜 / 1 / 3 / 7 天 / 黑马榜；区间涨星排序单测覆盖。 |
| 23 全局智能搜索 | `/search` | `SearchScreen` | 说人话关键词匹配；空结果空态。 |
| 13 发布开源笔记 | `/publish` | `PublishScreen` | 表单 + 关联仓库 + 标签 + 可见性；发布进入信息流。 |
| 17 发布项目（选仓库） | `/publish/select` | `PublishSelectScreen` | 授权态 + 链接 / 仓库选择 + AI 预览。 |
| 14 AI 种草工坊 | `/publish/ai` | `PublishAiScreen` | 语气类型 + 成稿回填 + 采用发布。 |
| 19 私密笔记列表 | `/notes` | `NotesListScreen` | 搜索 / 分类 / 置顶 / 删除。 |
| 20 灵感编辑器 | `/notes/editor` | `NoteEditorScreen` | Markdown 编辑 + 关联项目 + 私密可见。 |
| 11 Star 宝库 | `/star-garden` | `StarGardenScreen` | 已 Star 归类 + Changelog 快报。 |
| 12 项目体检 | `/repo/:id/health` | `HealthScreen` | 含金量 / 增长曲线 / 协议红绿灯 / 结论。 |
| 18 许愿池 | `/wishlist` | `WishlistScreen` | 愿望附议 + 状态标签；电子宠物 / 榜单为演示结构。 |
| 22 宝藏博主 | `/bloggers` | `BloggersScreen` | 关注态 + 动态分段流。 |

## P2 —— 增强玩法

目标：横向对比、硬件适配、非代码可视化、趣味裂变与协作广场。

| 屏 | 路由 | 页面类 | 说明 |
|---|---|---|---|
| 05 开源斗兽场 PK | `/arena` | `ArenaScreen` | 雷达图 + 站队投票；投票态写入 `votedBattle`。 |
| 06 开源平替搜一搜 | `/alternatives` | `AlternativesScreen` | 收费软件 → 开源映射；`?q=` 深链。 |
| 03 垃圾佬 / NAS 专区 | `/hardware` | `HardwareScreen` | 硬件场景过滤项目卡片。 |
| 04 傻瓜式下载 | `/repo/:id/download` | `DownloadScreen` | 设备识别 + 主包高亮 + 资产列表。 |
| 09 AI 伴读源码 | `/repo/:id/code` | `CodeReaderScreen` | 分段解释 + 坑点标记 + 片段复制。 |
| 10 泛开源可视化 | `/visualizations` | `VisualizationsScreen` | MCP 配置 / 字体试写 / 3D 模型占位预览。 |
| 15 每日盲盒 | `/blindbox` | `BlindboxScreen` | 日期确定性抽签 + 吃瓜博物馆演示流。 |
| 16 极客成分名片 | `/archetype` | `ArchetypeScreen` | 成分条形 + 分享 / 长图导出预留。 |
| 26 组队求贤广场 | `/team-up` | `TeamUpScreen` | 组队申请 + 悬赏 Issue 演示。 |
| 25 消息中心 | `/messages` | `MessagesScreen` | 分类未读 + 已读消除；深链到仓库。 |
| 24 Awesome 宝藏合集 | `/collections` | `CollectionsScreen` | 合集概览 + 仓库双列卡。 |

## 里程碑

- **M1（P0）**：发现 → 详情 → 授权 → 我的主链路可用；`flutter analyze` + `flutter test` 全绿；关键页面截图比对通过。
- **M2（P1）**：热榜 / 搜索 / 发布 / 笔记 / 宝库 / 许愿 / 博主闭环；本地持久化（`shared_preferences`）生效；widget 测试覆盖主要交互。
- **M3（P2）**：斗兽场 / 平替 / 硬件 / 下载 / 伴读 / 可视化 / 盲盒 / 名片 / 组队 / 消息 / 合集补齐；按 BFF 接口替换种子数据。

## 明确不做（V1）

- 抓取星标 / 关注用户明细的任何玩法（GitHub 已限制，见 `docs/04-data-and-compliance.md`）。
- 客户端直连 GitHub API；OAuth Secret 不出服务端。
- 付费构建服务（Android 用 GitHub Actions + Flutter 构建出 APK）。
- 真实 3D 模型旋转 / 在线渲染等重资产能力（V3 评估）。
