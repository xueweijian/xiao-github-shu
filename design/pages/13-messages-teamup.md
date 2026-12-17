# 25 · 消息中心 ｜ 26 · 组队求贤广场

> 来源海报：`design/originals/gituncle-2026/14-message-collab.webp`（左屏 / 右屏）
> 海报标题：消息与极客协作 —— PR 吹哨与赞藏互动 · 组队求贤与独立开发者私信讨论

---

## 屏 25 · 消息中心（PR 协助 / 新星速递）

- **屏幕名**：消息 · 极客社交收件箱
- **Flutter 路由**：`/messages`
- **页面类**：`MessagesScreen`（`apps/app/lib/features/messages/presentation/messages_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

集中查看与自己相关的互动：赞和收藏、新增关注、评论和 @、PR 吹哨人，以及官方播报、组队群聊、博主合并通知、私信与接单公告。

### 布局结构（从上到下）

1. **页头**：标题「消息」+ 搜索钮。
2. **分段 Tab**：全部消息 / 组队求贤 / 通知与 PR。
3. **分类快捷入口**：赞和收藏（+24）/ 新增关注（+6）/ 评论和 @（+12）/ PR 吹哨人（+3），图标 + 未读角标。
4. **消息列表**：头像 / 群头像 + 标题 + 摘要 + 相对时间；未读消息带红点；类型含 PR、新星速递、Release、关注、系统通知。

### 关键组件与状态

- **未读态**：`AppState.readMessageIds` 未包含的消息 `unread = true`；进入 / 点击消息 → `markMessageRead(id)` 清除红点与角标。
- **消息类型**：`MessageKind.pr / star / release / follow / system`，图标与颜色按类型区分。
- **空态**：无消息时 `EmptyState`（暂无新消息）。
- **加载态**：预留列表骨架。

### 交互与路由

- 点消息 → 按 `repoFullName` 跳 `/repo/:id`（屏 04）；群聊 / 私信为预留会话页。
- 分类入口 → 按类型过滤消息列表。
- 搜索钮 → 预留消息搜索。

### 种子数据来源

- Provider：`messagesProvider`、`unreadMessageCountProvider`（`catalog.dart`）。
- 底层数据：`seedMessages`（`seed_data.dart`：`m1` PR 协助 immich、`m2` 新星速递 browser-use、`m3` Release ruff、`m4` 博主更新、`m5` 许愿认领系统通知）；已读态 `AppState.readMessageIds`。

### 验收要点

- 未读数与 `unreadMessageCountProvider` 一致；点开后红点消除。
- 消息标题 / 摘要 / 时间与 `ActivityMessage` 字段一致；时间走 `formatRelativeTime`。
- 不展示可被抓取的用户隐私明细，作者用化名 / 系统头像。

---

## 屏 26 · 组队求贤广场（独立开发者互助）

- **屏幕名**：组队求贤广场 · 找合伙人 / 悬赏 Issue / 兼职接单
- **Flutter 路由**：`/team-up`
- **页面类**：`TeamUpScreen`（`apps/app/lib/features/community/presentation/team_up_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

独立开发者找搭档接项目：浏览组队帖（缺角色、描述、标签、进度）申请入队；浏览悬赏 Issue 接单；晒坑组队寻找同好。

### 布局结构（从上到下）

1. **页头**：标题「组队求贤广场」+ 筛选钮。
2. **分段胶囊**：找合伙人 / 求前端·设计 / 悬赏 Issue / 兼职接单。
3. **组队帖卡片**：标题 + 「🔥 12 人已加入」；标签行；发起人 / 缺角色 / 项目进度；底部「申请入队 →」主钮。
4. **悬赏 Issue 卡**：标题（修复 FFmpeg 跨平台打包乱码）+ 标签 + 悬赏奖金 / 难点 + 申请接单人数；「查看 Issue →」钮。
5. **晒坑组队卡**：标题 + 标签 + 发起人 / 缺角色 + 申请入队钮。

### 关键组件与状态

- **已加入态**：`AppState.joinedTeamUpIds` 含帖子 id 时按钮为已加入态，申请人数 +1；重复点击不叠加。
- **分段过滤**：按招募类型 / 悬赏类型过滤 `teamUpsProvider`。
- **空态**：某分类无帖子时 `EmptyState`（发布第一个组队帖）。
- **加载态**：预留卡片骨架。

### 交互与路由

- 申请入队 → `AppController.joinTeamUp(id)`；查看 Issue → 预留外部链接（`url_launcher`）。
- 点发起人 / 关联仓库 → 预留博主主页 / `/repo/:id`。

### 种子数据来源

- Provider：`teamUpsProvider`（`catalog.dart`）。
- 底层数据：`seedTeamUps`（`seed_data.dart`：`t1` 菜谱收藏夹缺前端、`t2` Markdown 周报生成器缺设计、`t3` 旧手机家庭监控缺测试、`t4` 终端电子宠物摇人）；加入态 `AppState.joinedTeamUpIds`。

### 验收要点

- 申请入队后按钮态与人数即时更新；同一帖子不可重复加入。
- 帖子标题、角色、描述、标签、时间与 `TeamUpPost` 字段一致。
- 悬赏金额 / 人数为演示数据，不承诺真实接单撮合。
