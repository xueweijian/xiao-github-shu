# 设计 Token（Flutter 口径）

**唯一实现**：`apps/app/lib/app/theme/tokens.dart`。页面里的颜色 / 间距 / 圆角 / 字号只能从本文件对应的 token 取，**禁止在页面代码里硬编码裸色值或裸字号**；局部渐变可复用 `AppColors.covers`。

> 数值由 `design/originals/gituncle-2026/`（iOS 2026 视觉规范）海报目测归纳：柔和粉彩渐变背景 + 白色大圆角卡片 + 墨色胶囊选中态 + 橙红品牌强调色。海报为位图，精确色值 / 字号为近似值，后续有 Figma 源文件后再校准。

## 1. 颜色 `AppColors`

### 品牌色

| Token | 色值 | 用途 |
|---|---|---|
| `brand` | `#FF5A36` | 品牌主色：主 CTA 强调、涨星角标、选中点缀 |
| `brandSoft` | `#FFF1EC` | 品牌浅衬底（标签 / 浅底卡片） |
| `brandDeep` | `#E0441F` | 品牌按下 / 深色文字 |
| `flame` | `#FF7A1A` | 火焰 / 热榜强调 |
| `amber` | `#F5A524` | 警示琥珀、Star 图标 |
| `success` | `#22C55E` | 成功 / 存活 / 通过态 |
| `successSoft` | `#E8F8EE` | 成功浅底 |
| `danger` | `#EF4444` | 危险 / 禁止 / 错误态 |
| `info` | `#3B82F6` | 信息蓝、链接 |
| `infoSoft` | `#EAF2FF` | 信息浅底 |
| `purple` | `#7C5CFF` | 紫调标签 / 图表 |
| `purpleSoft` | `#F0ECFF` | 紫色浅底 |

### 墨色（文字）

| Token | 色值 | 用途 |
|---|---|---|
| `ink` | `#14161A` | 主文字、墨色实底按钮 |
| `inkSecondary` | `#5B616E` | 次要文字 |
| `inkTertiary` | `#9AA1AD` | 三级文字、未选中图标、语言色兜底 |
| `inkInverse` | `#FFFFFF` | 反白文字 |

### 表面与描边

| Token | 色值 | 用途 |
|---|---|---|
| `surface` | `#FFFFFF` | 卡片、底栏、输入框底 |
| `surfaceMuted` | `#F4F5F7` | 浅灰标签底、次级表面 |
| `surfaceSunken` | `#ECEEF2` | 凹陷表面 |
| `line` | `#ECEEF2` | 分割线、弱描边 |
| `lineStrong` | `#DDE1E7` | 强描边 |
| `overlay` | `#8C14161A` | 封面 Star 胶囊深色蒙层 |
| `scrim` | `#6614161A` | 弹层遮罩 |

### 渐变背景

| Token | 颜色序列 | 用途 |
|---|---|---|
| `bgGradient` | `#FFF6F1 → #FFF0F5 → #EAF3FF` | 普通页面底色渐变 |
| `welcomeGradient` | `#FFE9E4 → #FFF3EC → #E9F2FF` | 欢迎首屏底色 |
| `authGradient` | `#EFF7FF → #F3F0FF → #FFF1F3` | GitHub 授权页底色 |
| `covers` | 8 组双色渐变 | 无图项目的封面海报（按 `Repo.coverIndex` 取模） |

### 语言色

- `languageColors`：GitHub Linguist 语言色子集（TypeScript / JavaScript / Python / Rust / Go / Swift / Kotlin / Java / C++ / C# / Dart / Shell / HTML / CSS / Ruby / Vue / Zig / Lua）。
- `AppColors.languageColor(language)`：取色入口；未收录语言回落 `inkTertiary`。

## 2. 间距 `AppSpacing`（4pt 栅格）

| Token | 值（dp） | 用途 |
|---|---|---|
| `xs` | 4 | 极小间隙 |
| `sm` | 8 | 紧凑间隙 |
| `md` | 12 | 卡片内常规间隙 |
| `lg` | 16 | 标准间距 / 页面左右边距 |
| `xl` | 20 | 区块间距 |
| `xxl` | 24 | 大区块间距 |
| `xxxl` | 32 | 页面级留白 |
| `page` | 16 | 页面左右安全边距 |

## 3. 圆角 `AppRadius`

| Token | 值（dp） | 用途 |
|---|---|---|
| `sm` | 10 | 小控件 |
| `md` | 14 | 中卡片 |
| `lg` | 18 | 封面 / 大卡片 |
| `xl` | 22 | 仓库卡片 |
| `xxl` | 28 | 超大卡片 |
| `pill` | 999 | 胶囊按钮 / 标签 / 底栏 |
| `card` | `BorderRadius.all(22)` | 卡片预设圆角 |
| `chip` | `BorderRadius.all(999)` | 标签预设圆角 |
| `input` | `BorderRadius.all(16)` | 输入框预设圆角 |

## 4. 阴影 `AppShadows`

| Token | 说明 |
|---|---|
| `card` | 卡片轻阴影（`blur 18, offset y 6`，低透明度墨色） |
| `soft` | 按钮 / 圆形图标按钮轻阴影 |
| `floating` | 悬浮底栏 / 主按钮深阴影 |
| `brandGlow` | 品牌色发光阴影（中间发布钮） |

## 5. 文字样式 `AppTextStyles`

字体兜底：`kFontFallback = ['PingFang SC', 'Noto Sans CJK SC', 'Noto Sans SC', 'Microsoft YaHei']`；构造函数 `appText({size, weight, color, height, letterSpacing, decoration})`。

| Token | 字号 / 字重 / 行高 | 用途 |
|---|---|---|
| `hero` | 30 / w800 / 1.2 | 首屏大标题 |
| `h1` | 24 / w800 / 1.25 | 页面大标题 |
| `h2` | 20 / w700 / 1.3 | 区块大标题 |
| `h3` | 17 / w700 / 1.35 | 卡片标题 / 顶栏标题 |
| `title` | 15 / w700 / 1.4 | 仓库卡片标题 |
| `body` | 14 / w400 / 1.5 | 正文 |
| `bodyStrong` | 14 / w600 / 1.45 | 强调正文 |
| `small` | 12 / w400 / 1.4（`inkSecondary`） | 卡片辅助说明 |
| `tiny` | 11 / w500 / 1.3（`inkTertiary`） | 作者行 / 小统计 |
| `micro` | 10 / w600 / 1.2（`inkTertiary`） | 极小角标 |
| `label` | 13 / w600 / 1.3 | 标签 / 按钮行 |
| `button` | 15 / w700 / 1.2 | 按钮文字 |

## 6. 主题出口

- `buildAppTheme()`：Material 3 `ThemeData`，`seedColor = brand`，亮色；`AppBar` 透明无 elevation；正文 / 标题色走墨色体系。
- 文字缩放上限：`app.dart` 内 `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`，避免大字号下布局溢出。

## 7. 验收口径

- 视觉比对视口：移动端 390×844；Web 端响应式收拢到同口径栅格。
- 任何页面新增颜色 / 字号，必须先在 `tokens.dart` 登记为语义 token，不允许页面内 `Color(0x…)` 直写。
- 深色模式、Android / H5 适配取值为待补项（见 `design/originals/MANIFEST.md` 待补清单）。
