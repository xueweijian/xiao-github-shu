# 09 · AI 伴读源码 ｜ 10 · 泛开源可视化

> 来源海报：`design/originals/gituncle-2026/06-ai-code-reader.webp`（左屏 / 右屏）
> 海报标题：AI 伴读源码与泛开源可视化 —— 地铁上轻松逛源码 · MCP / 字体 / 3D 模型专属交互卡片

---

## 屏 09 · AI 伴读源码（源码文件 + AI 逐段解释）

- **屏幕名**：AI 伴读源码 · 分段人话解释代码
- **Flutter 路由**：`/repo/:id/code`
- **页面类**：`CodeReaderScreen`（`apps/app/lib/features/repo/presentation/code_reader_screen.dart`）
- **层级**：详情页子路由。

### 目标用户场景

在手机上不方便翻仓库：选中一个源码文件，阅读带行号的高亮代码，AI 按代码段给出人话解释、潜在坑点与可复制片段，降低移动端读源码门槛。

### 布局结构（从上到下）

1. **顶栏**：返回钮 + 面包屑路径（`src / core / engine.ts`）+ 分享钮。
2. **代码阅读器**：行号 + 语法高亮代码块（`flutter_highlight`）；当前解释段整行背景高亮。
3. **AI 解释卡**：「✨ 叔帮你看看这段代码」——核心作用段落；标注坑点（`isPitfall` 段以警示色区分）。
4. **段操作胶囊**：看调用关系 / 找出潜在坑点 / 复制核心片段。
5. **文件切换**：底部或侧边可在 `CodeFile` 列表间切换（当前种子 2 个文件）。

### 关键组件与状态

- **代码段解释**：`CodeFile.explanations`（`CodeExplanation.startLine / endLine / plainText / isPitfall`）；点段落高亮对应行区间并刷新解释卡。
- **复制片段**：复制当前段 / 整段代码（`Clipboard`，预留）。
- **空态**：仓库无源码文件时 `EmptyState`；文件加载失败展示重试。
- **加载态**：预留代码骨架行。

### 交互与路由

- 文件切换 → 刷新 `codeFilesProvider(repoId)` 对应内容。
- 分享钮 → `share_plus` 分享代码段 + 解释（预留）。
- 返回 → `/repo/:id/source` 或 `/repo/:id`。

### 种子数据来源

- Provider：`codeFilesProvider(repoId)`（`catalog.dart`）。
- 底层数据：`seedCodeFiles`（`seed_data.dart`：`src/index.ts`、`src/pipeline.ts`，含解释段与坑点标记）。
- 语法高亮：`flutter_highlight`；代码语言取 `CodeFile.language`。

### 验收要点

- 行号连续，解释段行区间与 `explanations` 一致；坑点段有视觉区分。
- 代码块可横向滚动，长行不撑破卡片；中文解释不溢出。
- 当前为离线演示，不发起真实源码拉取。

---

## 屏 10 · 泛开源可视化（MCP 配置 / 字体预览 / 3D 模型预览）

- **屏幕名**：泛开源可视化 · 非代码资产的专属交互卡片
- **Flutter 路由**：`/visualizations`（支持查询参数 `?kind=` 定位类型）
- **页面类**：`VisualizationsScreen`（`apps/app/lib/features/repo/presentation/visualizations_screen.dart`）
- **层级**：二级页面（根 Navigator）。

### 目标用户场景

面向非代码仓库 / 配置类资产：MCP 配置一键复制、字体实时试写、3D 模型 360° 预览，把「看不懂的文件」变成可交互卡片。

### 布局结构（从上到下）

1. **页头**：标题「泛开源可视化」+ 搜索钮。
2. **类型分段胶囊**：MCP 插件 / 开源字体 / 3D 打印模型 / 工作流（对应 `VisualizationKind.mcpConfig / fontPreview / model3d`，工作流为预留）。
3. **MCP 配置卡**：标题 + 一句话说明 + JSON 代码块 + 「一键复制 JSON 配置」蓝色主钮。
4. **字体预览卡**：字体名 + 授权说明 + 输入框（示例文字「小github叔真好用」）实时展示字形；底部字数 / 字库说明。
5. **3D 模型卡**：模型渲染图（占位插画）+「360° 拖动预览」角标 + 模型名 / 规格说明。

### 关键组件与状态

- **类型选中态**：`Pill(selected: …)`；`initialKind` 来自路由 `?kind=`。
- **复制态**：复制 JSON 后按钮短暂展示「已复制」反馈；重复点击可再次复制。
- **字体输入**：输入文本实时替换预览示例；空文本回退默认示例句。
- **空态**：某类型无展示项时 `EmptyState`。
- **加载态**：预留卡片骨架；3D 渲染为占位图，真实模型预览属 V3 能力。

### 交互与路由

- 点卡片关联仓库 → `/repo/${repo.id}`（`VisualizationShowcase.repo`，屏 04）。
- 类型胶囊 → 过滤 `visualizationsProvider` 列表。
- 复制钮 → `Clipboard` 写 JSON / 字体名。

### 种子数据来源

- Provider：`visualizationsProvider`（`catalog.dart`）。
- 底层数据：`seedVisualizations`（`seed_data.dart`：MCP 配置 `browser-use`、字体预览 `awesome`、3D 模型 `tauri`）；类型枚举 `VisualizationKind`。

### 验收要点

- 三种卡片类型与 `VisualizationKind` 一一对应；JSON 块走代码样式，不做普通文本折行。
- 预览文本、模型名、规格与 `payload` 字段一致；不展示未实现的 3D 旋转交互。
