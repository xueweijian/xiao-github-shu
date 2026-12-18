# 10 · TDD 证据台账（Test-First Evidence）

> 范围：汇总 Round-2 / Round-3 各 subagent 落地功能对应的测试用例与实现文件，按「新逻辑 / 缺口 → 先写的测试用例名 → 实现文件」建立可核对的台账。
> 所有权：本文档与 `apps/app/test/property/**`；不修改 `lib/**`、其他 `docs/`、`design/**`、`pubspec`。

## 0. 证据口径与诚实声明（务必先读）

1. **无法从 git 历史逐 commit 还原红阶段**。仓库当前只有终态提交：
   - `f60a5b2`：Flutter 重写（28 屏 / 58 tests / analyze 0 issue）；
   - `e34768c`：Round-2 收尾（数据层接通 + 28 屏截图评审 + 设计差距补齐 + lib 减半 + glados 属性测试 62 + 全量 195 通过）。
   中间没有保留「先写失败测试（红）→ 实现转绿（绿）」的逐次提交，因此**本文不声称逐 commit 复现了 TDD 红—绿循环**。
2. **本文证据形态**：测试文件存在 + 用例名 + 实现文件三者对应；对应关系由用例命名、被测方法 / 组件名与实现文件路径推导。这是「测试与实现成对存在」的证据，不等同于「提交顺序上测试先于实现」的历史证明。
3. 各 subagent 任务口径为**先写失败测试再实现**；落地后测试随实现一起进入终态。若后续需要严格的红—绿历史，应在新功能上保留独立的红 / 绿提交。
4. 用例名以 `test/` 下当前源码为准；fuzz 用例每个 glados 生成器默认跑 100 次随机输入（种子 42，确定性可复现）。

## 1. 纯函数核心：`lib/core/utils/`

### 1.1 热榜 / 涨星 / 发现流 / 搜索 / 平替 —— `lib/core/utils/ranking.dart`

| 新逻辑 / 缺口 | 测试用例名 | 测试文件 | 实现文件 |
| --- | --- | --- | --- |
| 19 个种子仓库且 id 唯一 | `19 个种子仓库且 id 唯一` | `test/core/ranking_test.dart` | `lib/core/data/seed_data.dart` |
| 每仓快照末条 = 当前 Star、日期升序 | `每仓快照最后一条 = 当前 Star，且日期升序` | `test/core/ranking_test.dart` | `lib/core/data/seed_data.dart` / `lib/core/utils/ranking.dart` |
| 评论 / 笔记 / 战斗辅助种子非空 | `评论、笔记、战斗等辅助种子非空` | `test/core/ranking_test.dart` | `lib/core/data/seed_data.dart` |
| 健康报告工厂按仓库状态产出 | `健康报告工厂按仓库状态产出` | `test/core/ranking_test.dart` | `lib/core/data/seed_data.dart`（`healthReportFor`） |
| 总榜按 Star 降序 | `总榜按 Star 数降序` | `test/core/ranking_test.dart` | `ranking.dart` `buildRanking` |
| 1 天榜按近 1 天涨星降序、delta 非负 | `1 天榜按近 1 天涨星降序且 delta 非负` | `test/core/ranking_test.dart` | `ranking.dart` `starDelta` / `buildRanking` |
| 黑马榜只收 5 万星以下 | `黑马榜只收 5 万星以下仓库` | `test/core/ranking_test.dart` | `ranking.dart` `buildRanking` |
| limit 生效 | `limit 生效` | `test/core/ranking_test.dart` | `ranking.dart` `buildRanking` |
| 关注流只含已关注作者 | `关注流只包含已关注作者` | `test/core/ranking_test.dart` | `ranking.dart` `filterFeed` |
| 分类筛选生效 | `分类筛选生效` | `test/core/ranking_test.dart` | `ranking.dart` `filterFeed` |
| 最新流按更新时间降序 | `最新流按更新时间降序` | `test/core/ranking_test.dart` | `ranking.dart` `filterFeed` |
| 搜索命中名称、空关键词返回空 | `搜索命中名称、空关键词返回空` | `test/core/ranking_test.dart` | `ranking.dart` `searchRepos` |
| 平替查询命中映射 | `平替查询命中映射` | `test/core/ranking_test.dart` | `ranking.dart` `alternativesFor` |
| 每个枚举值被 `buildRanking` 接受且非空 | `每个枚举值都被 buildRanking 接受且返回非空榜单` | `test/property/ranking_property_test.dart` | `ranking.dart` `buildRanking`（HotRange 全覆盖） |
| rank 从 1 连续递增 | `rank 从 1 连续递增` | `test/property/ranking_property_test.dart` | `ranking.dart` `buildRanking` |
| total 按 stars 非增、delta 非负 | `total 按 stars 非增；delta 非负` | `test/property/ranking_property_test.dart` | `ranking.dart` |
| 各区间按 delta 非增、同 delta 按 stars 非增 | `$range 按 delta 非增，同 delta 按 stars 非增`（day1/day3/day7/arena 各一） | `test/property/ranking_property_test.dart` | `ranking.dart` |
| 黑马全量 stars<50000 且按比值非增 | `darkHorse 全量 stars<50000 且按 delta/stars 非增` | `test/property/ranking_property_test.dart` | `ranking.dart` |
| 榜单长度 = min(limit, 候选数) | `榜单长度 = min(limit, 候选数)` | `test/property/ranking_property_test.dart` | `ranking.dart` |
| 空快照 / days≤0 返回 0 | `空快照 / days<=0 返回 0` | `test/property/ranking_property_test.dart` | `ranking.dart` `starDelta` |
| 相同快照涨星为 0（fuzz 100） | `相同快照涨星为 0` | `test/property/ranking_property_test.dart` | `ranking.dart` `starDelta` |
| 单调增快照窗口越长 delta 不更小（fuzz 100） | `单调增快照：窗口越长 delta 不更小` | `test/property/ranking_property_test.dart` | `ranking.dart` `starDelta` |
| 速度 = delta / days（fuzz 100） | `starVelocity == delta / days` | `test/property/ranking_property_test.dart` | `ranking.dart` `starVelocity` |
| discover 无分类结果包含全部仓库 | `discover + 无分类：结果包含全部仓库` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `filterFeed` |
| follow 结果 ⊆ 全部且作者在关注集 | `follow 结果 ⊆ 全部仓库且作者都在关注集合内` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `filterFeed` |
| category 过滤后全部属于该分类 | `category 过滤后全部属于该分类（recommend 为全量频道）` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `filterFeed` |
| latest 按 updatedAt 非增 | `latest 按 updatedAt 非增` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `filterFeed` |
| 空 / 空白查询返回 [] | `空 / 空白查询返回 []` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `searchRepos` |
| 命中项 haystack 必含关键词（fuzz 100） | `命中项的 haystack 必含关键词（大小写不敏感）` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `searchRepos` |
| fullName 自命中 | `用仓库 fullName 搜索必命中自己` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `searchRepos` |
| 大小写不敏感 | `大小写不敏感：大写关键词同样命中` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `searchRepos` |
| 平替空查询返回 [] | `空查询返回 []` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `alternativesFor` |
| paidName 查询含映射内全部仓库 | `按 paidName 查询结果包含该映射的全部仓库` | `test/property/feed_search_alternatives_test.dart` | `ranking.dart` `alternativesFor` |

### 1.2 展示格式化 —— `lib/core/utils/format.dart`

| 新逻辑 / 缺口 | 测试用例名 | 测试文件 | 实现文件 |
| --- | --- | --- | --- |
| 计数千分位 / 万 / 千 | `formatCount 千分位 / 万 / 千` | `test/core/format_test.dart` | `format.dart` `formatCount` |
| 只显示正增量 | `formatDelta 只显示正增量` | `test/core/format_test.dart` | `format.dart` `formatDelta` |
| 标签补 # | `formatTag 补 #` | `test/core/format_test.dart` | `format.dart` `formatTag` |
| 相对时间 | `formatRelativeTime 相对时间` | `test/core/format_test.dart` | `format.dart` `formatRelativeTime` |
| 百分比 / 票数 | `formatPercent / formatVotes` | `test/core/format_test.dart` | `format.dart` `formatPercent` / `formatVotes` |
| 中间截断保留首尾 | `truncateMiddle 保留首尾` | `test/core/format_test.dart` | `format.dart` `truncateMiddle` |
| formatCount 非空紧凑、反解误差 ≤5%（fuzz 100） | `x>=0 输出非空、紧凑，反解误差 <=5%` | `test/property/format_property_test.dart` | `format.dart` `formatCount` |
| ≥1000 以 k/M 结尾、<1000 纯整数串（fuzz 100） | `>=1000 以 k / M 结尾；<1000 为纯整数串` | `test/property/format_property_test.dart` | `format.dart` `formatCount` |
| delta≤0 返回 0 | `delta<=0 返回 0` | `test/property/format_property_test.dart` | `format.dart` `formatDelta` |
| 正 delta 带 + 前缀且非空（fuzz 100） | `正 delta 带 + 前缀且非空` | `test/property/format_property_test.dart` | `format.dart` `formatDelta` |
| formatTag 幂等（fuzz 100） | `幂等：两次调用结果相同` | `test/property/format_property_test.dart` | `format.dart` `formatTag` |
| truncateMiddle 长度 ≤ max、未超长原样（fuzz 100） | `结果长度 <= max；未超长时原样返回` | `test/property/format_property_test.dart` | `format.dart` `truncateMiddle` |
| formatPercent 输出 0%~100%（fuzz 100） | `输出 0%~100%；ratio∈[0,1] 解析值在 [0,100]` | `test/property/format_property_test.dart` | `format.dart` `formatPercent` |
| now → 「刚刚」 | `now 本身 → 「刚刚」` | `test/property/relative_time_property_test.dart` | `format.dart` `formatRelativeTime` |
| 未来时间不崩溃、归入「刚刚」 | `未来时间不崩溃且归入「刚刚」` | `test/property/relative_time_property_test.dart` | `format.dart` `formatRelativeTime` |
| fuzz 时间点输出属于已知集合（100） | `fuzz 时间点输出属于已知相对时间集合` | `test/property/relative_time_property_test.dart` | `format.dart` `formatRelativeTime` |

## 2. 种子、模型与指纹守护 —— `lib/core/data/seed_data.dart`、`lib/core/models/models.dart`

| 新逻辑 / 缺口 | 测试用例名 | 测试文件 | 实现文件 |
| --- | --- | --- | --- |
| 种子指纹与 golden 逐值一致（C4 守护） | `种子数据指纹与 golden 一致` | `test/core/fingerprint_test.dart` | `seed_data.dart` |
| 设计 token 数值不变 | `设计 token 数值不变` | `test/core/fingerprint_test.dart` | `lib/app/theme/tokens.dart` |
| seedRepos 非空、id / fullName 唯一 | `seedRepos 非空且 id / fullName 唯一` | `test/property/seed_invariants_test.dart` | `seed_data.dart` |
| 取值域约束（stars/likes/genuine/coverIndex/语言占比） | `每个仓库满足取值域约束` | `test/property/seed_invariants_test.dart` | `seed_data.dart` / `models.dart` |
| 镜像快照非降且 last−first == Σgrowth（fuzz 100） | `fuzz：镜像快照非降且 last−first == sum(growth)` | `test/property/seed_invariants_test.dart` | `seed_data.dart` `_snaps`（镜像见 `test/property/support/gen.dart`） |
| 快照末条闭合当前 stars（Bug #1） | `每个仓库 snapshots.last.stars == stats.stars` | `test/property/seed_invariants_test.dart` | `seed_data.dart` `_snaps` |
| 日期严格递增、当日至多一条（Bug #2） | `日期严格递增且当日日期最多一条` | `test/property/seed_invariants_test.dart` | `seed_data.dart` `_snaps` |
| 合集 items 非空（Bug #4） | `每个合集 items 非空；repoCount 与 items 数量关系记录在案` | `test/property/seed_invariants_test.dart` | `seed_data.dart` `seedCollections` |
| 合集 repoCount == items.length、条目均来自种子（C2 补强） | `每个合集 items 非空、repoCount == items.length、条目均来自 seedRepos` | `test/property/structural_invariants_test.dart` | `seed_data.dart` `seedCollections` |
| 健康报告结构非空、比率区间合法 | `每个种子仓库的报告：checks 非空、ramMb>0、verdict 非空` | `test/property/health_report_property_test.dart` | `seed_data.dart` `healthReportFor` |
| legacy-tool 评级非 thriving | `legacy-tool（ICU 仓库）健康评级不是 thriving` | `test/property/health_report_property_test.dart` | `seed_data.dart` `healthReportFor` |

## 3. 数据层 API —— `lib/core/api/`、`lib/core/providers/catalog.dart`

| 新逻辑 / 缺口 | 测试用例名 | 测试文件 | 实现文件 |
| --- | --- | --- | --- |
| GET `/search/repositories` 路径 / query / 头正确并映射结果 | `GET /search/repositories：路径 / query / 头 正确，返回映射后结果` | `test/api/github_api_test.dart` | `lib/core/api/github_api.dart` |
| GET `/repos/{owner}/{repo}` 路径 | `GET /repos/{owner}/{repo}：repoByFullName 路径为 /repos/owner/repo` | `test/api/github_api_test.dart` | `github_api.dart` |
| GET `/users/{login}` 字段解析 | `GET /users/{login}：路径与用户字段解析` | `test/api/github_api_test.dart` | `github_api.dart` |
| 完整字段正确映射 | `完整字段正确映射` | `test/api/github_dto_test.dart` | `lib/core/api/github_dto.dart` |
| null / 缺失字段容错走默认值 | `null / 缺失字段容错：不抛异常且走默认值` | `test/api/github_dto_test.dart` | `github_dto.dart` |
| 搜索结果聚合字段 | `搜索结果聚合字段` | `test/api/github_dto_test.dart` | `github_dto.dart` |
| 用户字段 | `用户字段` | `test/api/github_dto_test.dart` | `github_dto.dart` |
| dioProvider：8s 超时 + UA / Accept 头 | `dioProvider：8s 超时 + UA / Accept 头注入` | `test/api/providers_test.dart` | `catalog.dart` dio 相关 provider |
| provider 链路：api → remoteSource → repository 类型正确 | `provider 链路：api → remoteSource → repository 类型正确` | `test/api/providers_test.dart` | `catalog.dart` |
| remoteSource 可被 FakeRepoRemoteSource 覆盖注入 | `repoRemoteSourceProvider 可被 FakeRepoRemoteSource 覆盖注入` | `test/api/providers_test.dart` | `catalog.dart` / `lib/core/api/fake_remote.dart` |
| trending 调搜索接口并映射为 Repo 列表 | `trending() 调用搜索接口并映射为 Repo 列表` | `test/api/repo_repository_test.dart` | `lib/core/api/repo_repository.dart` |
| 远端成功 → source=remote | `远端成功 → source=remote` | `test/api/repo_repository_test.dart` | `repo_repository.dart` |
| 远端异常（超时/500）→ 兜底种子、source=seed、不抛 | `远端抛 DioException（超时/500）→ 兜底种子，source=seed 且 error 非空，不抛异常` | `test/api/repo_repository_test.dart` | `repo_repository.dart` |
| 远端空列表 → 兜底种子 | `远端返回空列表 → 兜底种子` | `test/api/repo_repository_test.dart` | `repo_repository.dart` |
| fetch 远端查不到 → 全名匹配兜底 | `fetch(fullName) 远端查不到 → 种子按全名匹配兜底` | `test/api/repo_repository_test.dart` | `repo_repository.dart` |
| fetch 远端命中 → source=remote | `fetch(fullName) 远端命中 → source=remote` | `test/api/repo_repository_test.dart` | `repo_repository.dart` |
| 固定列表返回；byFullName 覆盖单仓 | `按固定列表返回；byFullName 覆盖单仓查询` | `test/api/repo_repository_test.dart` | `fake_remote.dart` |
| 配置 error 时所有调用抛出该异常 | `配置 error 时所有调用抛出该异常` | `test/api/repo_repository_test.dart` | `fake_remote.dart` |
| 配置 delay 时按延迟返回 | `配置 delay 时按延迟返回` | `test/api/repo_repository_test.dart` | `fake_remote.dart` |
| 同一 DTO 映射两次关键字段完全相等（幂等 / 字段守恒） | `同一 DTO 映射两次，关键字段完全相等` | `test/api/repo_repository_test.dart` | `lib/core/api/bff_mapper.dart` `repoFromDto` |
| 兜底默认值符合约定 | `兜底默认值符合约定：category=recommend / license 未知 / deploy=cli / health=thriving / genuine=90` | `test/api/repo_repository_test.dart` | `bff_mapper.dart` |
| 仓储兜底永不抛 + 兜底长度恒定（异常 / 空列表） | `远端抛异常时 trending/fetch 兜底种子，长度恒定且不向调用方抛异常`；`远端返回空列表时 trending 同样兜底种子` | `test/property/structural_invariants_test.dart` | `repo_repository.dart` |
| 枚举全覆盖：每个 HotRange / RepoCategory / FeedTab 被接受 | `每个 HotRange 枚举都被 buildRanking 接受并返回非空榜单`；`每个 RepoCategory / FeedTab 枚举都被 filterFeed 接受且不抛异常` | `test/property/structural_invariants_test.dart` | `ranking.dart` |

## 4. 状态机写操作 —— `lib/core/providers/app_state.dart`

| 新逻辑 / 缺口 | 测试用例名 | 测试文件 | 实现方法 |
| --- | --- | --- | --- |
| 点赞连点两次恢复原状（fuzz 100） | `toggleLike 连点两次恢复原状` | `test/property/state_machine_property_test.dart` | `toggleLike` |
| 收藏连点两次恢复原状（fuzz 100） | `toggleSave 连点两次恢复原状` | `state_machine_property_test.dart` | `toggleSave` |
| Star 连点两次恢复原状（fuzz 100） | `toggleStar 连点两次恢复原状` | `state_machine_property_test.dart` | `toggleStar` |
| 关注作者连点两次恢复原状（fuzz 100） | `toggleFollowAuthor 连点两次恢复原状` | `state_machine_property_test.dart` | `toggleFollowAuthor` |
| toggleStar 返回值 == 集合包含（fuzz 100） | `toggleStar 返回值 == 调用后集合是否包含该 id` | `state_machine_property_test.dart` | `toggleStar` |
| 非空文本顶层评论 +1；空 / 空白不改变 | `非空文本使顶层评论 +1；空 / 空白不改变状态` | `state_machine_property_test.dart` | `addComment` |
| 回复不改顶层条数、目标 replies +1 | `回复不改变顶层条数，目标评论 replies +1` | `state_machine_property_test.dart` | `addComment(replyToId:)` |
| 评论点赞只 +1 | `toggleCommentLike 只 +1` | `state_machine_property_test.dart` | `toggleCommentLike` |
| 许愿同 id 连点两次 supporters 只 +1 | `supportWish 同一 wishId 连点两次 supporters 只 +1` | `state_machine_property_test.dart` | `supportWish` |
| 组队同 id 连点两次 applicants 只 +1 | `joinTeamUp 同一 id 连点两次 applicants 只 +1` | `state_machine_property_test.dart` | `joinTeamUp` |
| 重复投同侧只记一票（覆盖不累加） | `voteBattle 重复投同侧只记一票（覆盖不累加）` | `state_machine_property_test.dart` | `voteBattle` |
| 新建笔记 +1；同 id 再存不增；删除后不存在 | `saveNote 新建使条数 +1；同 id 再存不增加；deleteNote 后不存在` | `state_machine_property_test.dart` | `saveNote` / `deleteNote` |
| 愿望空白不生效 | `addWish 空白不生效` | `state_machine_property_test.dart` | `addWish` |
| 同名不重复入库；fullName == owner/name | `publishRepo 同名不重复入库；fullName == owner/name` | `state_machine_property_test.dart` | `publishRepo` |

## 5. 页面 widget 测试 —— `lib/features/<模块>/presentation/` ↔ `test/features/<模块>/`

> 28 屏与 `lib/features/**/presentation/*_screen.dart` 一一对应；下表按模块列出测试文件、被测屏与用例要点。用例名以 `test/features/` 当前源码为准。

| 模块 | 测试文件 | 被测页面（实现文件同目录 `presentation/`） | 用例要点 |
| --- | --- | --- | --- |
| 发现 | `test/features/discover/discover_screen_test.dart` | `DiscoverScreen` | 渲染 RepoCard 与分类胶囊；切 FeedTab 仍渲染卡片；顶部横幅含 slogan 与规范小字 |
| 热榜 | `test/features/discover/hot_screen_test.dart` | `HotScreen` | 默认渲染热榜；切 1 天榜刷新；搜索入口与前三名奖牌 |
| 硬件专区 | `test/features/hardware/hardware_screen_test.dart` | `HardwareScreen` | 场景 / slogan / 推荐卡；切场景胶囊；搜索框过滤胶囊 |
| 下载 | `test/features/hardware/download_screen_test.dart` | `DownloadScreen` | 识别设备、安装包、演示 SnackBar；主 CTA 版本号与下载提示 |
| 斗兽场 | `test/features/arena/arena_screen_test.dart` | `ArenaScreen` | 对战标题与 VS、投票后已站队；评论发送追加本地列表 |
| 平替 | `test/features/arena/alternatives_screen_test.dart` | `AlternativesScreen` | 渲染全部映射、关键词过滤；热门标签点击填入并过滤 |
| 详情 | `test/features/repo/repo_detail_screen_test.dart` | `RepoDetailScreen` | 标题与 Star 切换；不存在 id 空态；避坑宝典卡；一键体验 Demo 提示 |
| 源码 | `test/features/repo/repo_source_screen_test.dart` | `RepoSourceScreen` | 发送评论入列；最新 / 最热排序切换 |
| 伴读 | `test/features/repo/code_reader_screen_test.dart` | `CodeReaderScreen` | 逐段解释文本；AI 一句话总结卡 |
| 可视化 | `test/features/repo/visualizations_screen_test.dart` | `VisualizationsScreen` | 默认 MCP 配置、切字体预览有内容；3D 卡拖拽旋转显示角度 |
| 体检 | `test/features/repo/health_screen_test.dart` | `HealthScreen` | 总分 / 存活率 / 部署门槛徽章；同类对比区块 |
| Star 宝库 | `test/features/star_garden/star_garden_screen_test.dart` | `StarGardenScreen` | 分组展示已 Star；空态去发现入口；示例归类标注「示例」 |
| 发布 | `test/features/publish/publish_screen_test.dart` | `PublishScreen` | 未连 GitHub 显示授权按钮；封面色块可选、加图演示 toast |
| AI 工坊 | `test/features/publish/publish_ai_screen_test.dart` | `PublishAiScreen` | 输入项目名出候选文案；切部署型突出三步与门槛 |
| 选仓库 | `test/features/publish/publish_select_screen_test.dart` | `PublishSelectScreen` | 未连接展示去授权引导 |
| 盲盒 | `test/features/blindbox/blindbox_screen_test.dart` | `BlindboxScreen` | 开盒揭晓仓库名与入口；吃瓜博物馆 3 条 + 围观 toast |
| 成分 | `test/features/blindbox/archetype_screen_test.dart` | `ArchetypeScreen` | 主称号；三条占比和为 100 + 伪二维码 |
| 合集 | `test/features/collections/collections_screen_test.dart` | `CollectionsScreen` | 渲染全部合集标题；展开见内部仓库行；二级 chips 过滤 |
| 组队 | `test/features/community/team_up_screen_test.dart` | `TeamUpScreen` | 申请加入 → 已申请；悬赏 Issue 卡赏金 + toast |
| 许愿池 | `test/features/community/wishlist_screen_test.dart` | `WishlistScreen` | 喂食 / 助力文案切换；卷王榜 / 猎人榜各 3 条 |
| 消息 | `test/features/messages/messages_screen_test.dart` | `MessagesScreen` | 点击未读减少；分类 Tab 过滤 + 未读统计 |
| 笔记列表 | `test/features/notes/notes_list_screen_test.dart` | `NotesListScreen` | 渲染种子笔记标题；按标题 / 标签过滤 |
| 笔记编辑 | `test/features/notes/note_editor_screen_test.dart` | `NoteEditorScreen` | 保存后笔记 +1；粗体插入 `**粗体**` 标记 |
| 我的 | `test/features/profile/profile_screen_test.dart` | `ProfileScreen` | 用户名与快捷入口；三个订阅开关本地切换 |
| 博主 | `test/features/profile/bloggers_screen_test.dart` | `BloggersScreen` | 关注 → 已关注；大事订阅开关本地切换 |
| 搜索 | `test/features/search/search_screen_test.dart` | `SearchScreen` | 空输入热搜标签与入口；关键词匹配结果；社区求助广场 + toast |
| 欢迎 | `test/features/welcome/welcome_screen_test.dart` | `WelcomeScreen` | slogan 与登录按钮；CustomPaint 几何插画 + emoji 兜底 |
| 授权 | `test/features/welcome/oauth_consent_screen_test.dart` | `OAuthConsentScreen` | 确认授权写入 githubConnected；头像 / 图标 / @login 并列 |

## 6. 属性 / 不变量 / 截图回归

| 类别 | 测试文件 | 覆盖点 |
| --- | --- | --- |
| glados 冒烟 | `test/property/min_smoke_test.dart` | 生成器可编译运行；`abs(x) ≥ 0`；`formatTag` 幂等 |
| 种子 / 快照 / 合集 | `test/property/seed_invariants_test.dart` | 见 §2 |
| 热榜 / 涨星 | `test/property/ranking_property_test.dart` | 见 §1.1 |
| 发现 / 搜索 / 平替 | `test/property/feed_search_alternatives_test.dart` | 见 §1.1 |
| 格式化 | `test/property/format_property_test.dart`、`relative_time_property_test.dart` | 见 §1.2 |
| 健康报告 | `test/property/health_report_property_test.dart` | 见 §2 |
| 路由全覆盖 | `test/property/router_coverage_property_test.dart` | `router.dart` 引用全部 28 个页面类；每个 import 对应文件存在 |
| 窄卡布局 | `test/property/repo_card_layout_property_test.dart` | 19 仓库 × 6 宽度（88/100/110/120/132/160）无溢出异常 |
| workflow YAML | `test/property/workflow_yaml_property_test.dart` | 结构键齐全；4 条 workflow 均可 `yaml.safe_load` |
| 状态机 | `test/property/state_machine_property_test.dart` | 见 §4 |
| 结构化不变量 | `test/property/structural_invariants_test.dart` | 合集自洽、枚举全覆盖、仓储兜底长度恒定（确定性枚举，非 fuzz） |
| 截图回归 | `test/goldens/shots_test.dart` | 28 屏 390×844@2x；`overflowErrors` 必须为空（C5 溢出回归断言） |

## 7. 覆盖矩阵小结

- **纯函数**：ranking / format 的公开分支均有对应单测或 fuzz 用例；边界（空、≤0、越界、NaN/Infinity）部分覆盖，未覆盖项见 `docs/09-invariants.md` 末尾「仅由测试支撑」表。
- **数据层**：DTO 映射、provider 链路、远端成功 / 异常 / 空 / 未找到 / 兜底长度与不抛，均有用例；跨会话持久化（`LocalStore`）不在属性测试范围。
- **状态机**：点赞 / 收藏 / Star / 关注 / 评论 / 回复 / 评论点赞 / 许愿 / 组队 / 投票 / 笔记 / 愿望 / 发布，写操作对合与幂等均有用例。
- **页面**：28 屏均有 widget 测试；深链参数解析、端到端路由跳转可达性未在本套件覆盖。

## 8. Round-3 续（占位）

> Round-3 各 subagent 后续落地的新测试用例（文档补全、属性 / 不变量补强、性能基准、emoji 字体修复等）由对应落地者补充到本节；台账口径同上：测试文件 + 用例名 + 实现文件。
>
> - 待补：Round-3 新增 widget / 单元用例清单（各 agent 落地后回填）。
> - 已验：emoji 字体方案（NotoEmoji 打包 + `fontFamilyFallback` + `FontLoader` + 重截验证）转绿——`+28 All tests passed!`（46s），`design/REVIEW.md` 已标记解决。
