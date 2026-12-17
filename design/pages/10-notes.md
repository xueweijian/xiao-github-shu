# 19 · 私密笔记列表 ｜ 20 · 极客灵感编辑器（Markdown）

> 来源海报：`design/originals/gituncle-2026/11-private-notes.webp`（左屏 / 右屏）
> 海报标题：私密笔记与极客灵感编辑器 —— 按项目归档私密源码笔记 · 极客 Markdown 灵感代码本

---

## 屏 19 · 私密笔记列表

- **屏幕名**：私密笔记 · 按项目归档的源码 / 部署 / 灵感片段
- **Flutter 路由**：`/notes`
- **页面类**：`NotesListScreen`（`apps/app/lib/features/notes/presentation/notes_list_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

把踩坑记录、部署命令、代码片段按项目记成私密笔记；列表按更新时间排列，支持搜索与分类筛选，点开进入编辑器。

### 布局结构（从上到下）

1. **页头**：菜单钮 + 标题「私密笔记」+ 新建（＋）钮。
2. **搜索框**：占位「搜索我的私密笔记、代码片段…」。
3. **分类胶囊**：全部笔记 / 源码解析 / 部署日记 / 灵感碎片 / 代码片段（预留分类）。
4. **笔记卡片列表**：emoji + 标题 + 关联仓库行（仓库名 / 路径）+ 摘要两行 + 底部「私密 · 更新时间 · 字数」。

### 关键组件与状态

- **置顶态**：`PrivateNote.isPinned` 的卡片排在前并带置顶标记。
- **搜索 / 分类**：本地过滤标题、摘要、标签、关联仓库。
- **空态**：无笔记时 `EmptyState`（写第一篇灵感）+ 新建钮；搜索无结果同理。
- **加载态**：预留卡片骨架。

### 交互与路由

- 点卡片 → `/notes/editor?repo=:repoId`（屏 20）。
- 新建（＋）→ `/notes/editor`（无 `id`，新建模式）。
- 长按 / 卡片操作钮 → 置顶 / 删除（`togglePinNote` / `deleteNote`，预留菜单）。

### 种子数据来源

- Provider：`notesProvider`、`noteForRepoProvider(repoId)`（`catalog.dart`）。
- 底层数据：`seedNotes`（`seed_data.dart`：`n1` MochiDiffusion 本地出图笔记（置顶）、`n2` NAS 相册、`n3` 旧安卓倒照片）；写操作 `AppController.saveNote / deleteNote / togglePinNote`。

### 验收要点

- 列表按 `updatedAt` 倒序，置顶项优先；摘要两行截断。
- 笔记标记「私密」，不进入社区评论 / 公开流。
- 字数与 `content` 长度一致；关联仓库名与 `repoId` 对应。

---

## 屏 20 · 极客灵感编辑器（Markdown）

- **屏幕名**：编辑笔记 · Markdown 富文本 + 关联项目 + 私密可见
- **Flutter 路由**：`/notes/editor`（查询参数 `?id=` 笔记 ID、`?repo=` 关联仓库）
- **页面类**：`NoteEditorScreen`（`apps/app/lib/features/notes/presentation/note_editor_screen.dart`）
- **层级**：笔记子页面。

### 目标用户场景

在编辑器里写 / 改笔记：标题、关联项目、私密标记、Markdown 正文（含代码块），底部富文本工具条；保存后回到列表。

### 布局结构（从上到下）

1. **顶栏**：返回钮 + 标题「编辑笔记」+「保存」钮。
2. **标题输入**：大字标题（如 MochiDiffusion 核心架构与模型加载分析）。
3. **关联项目行**：链接图标 + 仓库名 / 路径；锁形图标 +「仅自己可见（私密）」。
4. **正文编辑区**：Markdown 源文，含三级标题、列表、代码块（typescript 配置）、加粗、警示要点编号列表。
5. **富文本工具条**：加粗 B / 斜体 I / 链接 / 图片 / 代码块 `</>` / 待办 / 更多 ✨。

### 关键组件与状态

- **编辑态**：`id` 存在时加载对应 `PrivateNote` 回填；无 `id` 为新建，标题空默认「未命名灵感」。
- **关联仓库**：`repoId` 可从路由带入；可更换关联仓库（预留选择器）。
- **保存校验**：标题 / 正文全空时保存钮置灰；保存走 `saveNote(id?, repoId, title, content, tags, isPinned?)`。
- **预览态**：预留 Markdown 预览切换（`flutter_markdown_plus` 渲染）。
- **删除态**：编辑已有笔记时预留删除入口 → `deleteNote(id)`。

### 交互与路由

- 保存 → 写入 `notesProvider`，返回 `/notes`。
- 工具条钮 → 在光标处插入 Markdown 语法（加粗 / 链接 / 代码块等）。
- 关联仓库行 → 可跳 `/repo/:id` 查看项目（预留）。

### 种子数据来源

- Provider：`notesProvider`；写操作 `AppController.saveNote / deleteNote / togglePinNote`。
- 底层数据：`seedNotes`（回填已有笔记）；Markdown 渲染依赖 `flutter_markdown_plus`，代码高亮复用 `flutter_highlight`。

### 验收要点

- 新建与编辑两种模式回填正确；保存后列表出现 / 更新对应笔记。
- 代码块保留语言标记与缩进；私密标记不可关闭为公开。
- 工具条插入的语法在正文区可见，不破坏既有光标内容。
