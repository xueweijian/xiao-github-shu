# 03 · 垃圾佬 / NAS 专区 ｜ 04 · 傻瓜式下载

> 来源海报：`design/originals/gituncle-2026/03-hardware-download.webp`（左屏 / 右屏）
> 海报标题：垃圾佬硬件库与傻瓜下载 —— 旧手机与 NAS 榨干指南 · 自动识别设备一键极速下载

---

## 屏 03 · 垃圾佬 / NAS 专区（按宿主机硬件筛项目）

- **屏幕名**：垃圾佬 / NAS 专区 · 按硬件场景筛项目
- **Flutter 路由**：`/hardware`
- **页面类**：`HardwareScreen`（`apps/app/lib/features/hardware/presentation/hardware_screen.dart`）
- **层级**：二级页面（根 Navigator，全屏覆盖底栏）。

### 目标用户场景

自托管玩家（NAS、软路由、旧手机改造、树莓派、N100 小主机等）想按自己手里的硬件找能跑、跑得动的开源项目；页面先选硬件场景，再看该场景下实测过的仓库卡片。

### 布局结构（从上到下）

1. **页头**：标题「垃圾佬 / NAS 专区」，右侧铃铛（消息入口，可跳 `/messages`）。
2. **场景搜索框**：占位「搜索硬件、自部署神器…」，空关键词展示全部分场景。
3. **硬件场景胶囊**：N100 小主机 / 群晖·飞牛 NAS / 旧手机改造 / 树莓派 / 1 核 1G 乞丐机 / ＋，对应 `HardwareScene`。
4. **场景项目双列卡片**：每张卡片含封面、Star 角标、标题、绿色 / 橙色实测要点圆点（内存、部署方式等）、作者行、AI 说人话简介、标签、点赞数。

### 关键组件与状态

- **场景选中态**：`Pill(selected: …)`，选中墨色胶囊；「＋」为预留更多场景入口。
- **卡片**：`GlassCard` + `CoverArt` + `AuthorRow` + `TagPill`；实测要点圆点用 `AppColors.success` / `AppColors.amber` 区分。
- **空态**：场景下无匹配项目时 `EmptyState`；搜索无结果同理。
- **加载态**：预留骨架卡片；当前为同步种子数据。

### 交互与路由

- 点卡片 → `/repo/${repo.id}`（屏 04）。
- 点场景胶囊 → 按 `HardwareScene.repos` 过滤列表。
- 铃铛 → `/messages`（屏 23）。

### 种子数据来源

- Provider：`hardwareScenesProvider`（`lib/core/providers/catalog.dart`）。
- 底层数据：`seedHardwareScenes`（`seed_data.dart`，4 个场景：`n100` / `oldphone` / `raspberry` / `nas-docker`），场景内 `repos` 引用 `seedRepos`。

### 验收要点

- 场景胶囊切换后列表与所选场景一致；卡片 Star 数 `formatCount` 格式化。
- 硬件场景名称、emoji 与 `HardwareScene` 字段一致；无外链图片时封面走 `CoverArt` 渐变海报。

---

## 屏 04 · 傻瓜式下载（自动识别设备、一键装到合适设备）

- **屏幕名**：傻瓜式下载 & 架构速览 · 自动匹配最合适架构安装包
- **Flutter 路由**：`/repo/:id/download`
- **页面类**：`DownloadScreen`（`apps/app/lib/features/hardware/presentation/download_screen.dart`）
- **层级**：仓库详情的子路由（`/repo/:id` 下挂 `download`）。

### 目标用户场景

小白用户不想在一堆 Release 文件里猜哪个能装：页面自动识别本机设备（系统 / 架构 / 内存），高亮唯一推荐的安装包，其余文件可展开查看；同时提供分支雷达与 AI 架构速览辅助决策。

### 布局结构（从上到下）

1. **页头**：标题「傻瓜式下载 & 架构速览」，右侧铃铛。
2. **设备识别卡片**：已识别设备（系统 / 架构，如 iOS / Android ARM64 / Mac M 芯片），说明「已为您自动匹配最合适架构的安装包，无需手动筛选」。
3. **主 CTA**：绿色渐变大按钮「⬇ 点这一个下载就对了（版本 · 国内高速镜像）」，下方小字「已智能跳过 18 个复杂 Release 文件 · 极速镜像直连下载」。
4. **可展开文件列表**：「展开全部 18 个原始文件（ARMv8, x86_64, dmg, apk…）」，展开后列出全部 `DownloadAsset`。
5. **魔改接班分支雷达卡**：原版已停更时列出更稳的中文接班 fork（仓库名 + Star + 更新时间 + 适配说明）。
6. **AI 一图看懂架构**：Client App → Worker API → SQLite DB 的流程节点图，配一句话人话解释。

### 关键组件与状态

- **推荐包态**：`DownloadAsset.isPrimary == true` 高亮为主 CTA 对应包；其余为普通行。
- **主按钮**：`PrimaryButton(colors: 绿色系)`；禁用 / 加载时 45% 透明度并展示加载圈。
- **设备档案**：`DeviceProfile`（机型 / 系统 / 架构 / 内存），未识别时展示「暂未识别设备，请手动选择平台」。
- **空态**：该仓库无 Release 资产时 `EmptyState`（无安装包 + 返回详情）。
- **加载态**：下载动作预留进度 / 失败重试；当前为离线演示，不发起真实下载。

### 交互与路由

- 主 CTA → 预留下载动作（`url_launcher` 打开资产链接 / 后续接 BFF 镜像）；当前种子数据不真实拉取。
- 展开 / 收起原始文件列表；点 fork 行 → `/repo/${repo.id}`（屏 04）。
- 返回 → 回到 `/repo/:id`（屏 04）。

### 种子数据来源

- Provider：`downloadsProvider(repoId)`、`deviceProfileProvider`（`lib/core/providers/catalog.dart`）。
- 底层数据：`seedDownloads`（5 个 `DownloadAsset`：macOS arm64 主包 / macOS x64 / Windows / Linux AppImage / Android apk）、`seedDevice`（`MacBook Pro 14" · macOS 15.2 · arm64 · 16 GB`）、`kDownloadRepo`（默认演示仓库 `mochidiffusion`）。
- 分支雷达与架构图在当前种子中为页面内演示结构，真实数据由 BFF 聚合。

### 验收要点

- 主包与设备档案一致；非主包在展开列表内按平台分组展示。
- 每个资产展示平台、文件名、大小、适用对象、校验和（`checksum`）。
- 下载按钮在离线演示态不可触发真实网络请求，需有明确的演示边界说明。
