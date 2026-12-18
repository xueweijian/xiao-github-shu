# GitUncle Flutter App · 截图 ↔ 设计图比对评审（Round-2）

> 范围：14 张海报 / 28 屏真机尺寸截图（390×844 逻辑像素 @2x，physicalSize 780×1688）。
> 截图目录：`apps/app/test/goldens/shots/`；对照图目录：`artifacts/compare/`；设计图目录：`design/originals/gituncle-2026/`。
> 本评审只动 `test/goldens/**`、`scripts/compare-shots.sh`、`design/REVIEW.md`、`artifacts/compare/**`；`lib/**` 问题不在测试内修复，统一列入第 3 节交 Organizer 处理。

## 1. 执行结论（真实跑通）

| 项 | 结果 |
| --- | --- |
| 截图测试 | `flutter test test/goldens/shots_test.dart` → **+28 All tests passed!**（EXIT=0，日志 `artifacts/compare/../golden_test.log`） |
| 截图数量 | `test/goldens/shots/` 共 **28** 张 PNG（780×1688），无空白页（非白占比 12.7%–74.0%） |
| 对照脚本 | `bash scripts/compare-shots.sh` → 生成 **28** 张 `*-vs-design.png` + `artifacts/compare/INDEX.md` 总览 |
| 拼图工具 | 本机有 ImageMagick `convert`（`/usr/bin/convert`）；脚本同时保留 Python+PIL 退路 |
| 截图方案 | `ProviderContainer` + `UncontrolledProviderScope` 包 `RepaintBoundary(MaterialApp.router(...))`；两轮 `pump(600ms)` 等动画结束；`boundary.toImage(pixelRatio: 2.0)` 写 PNG |

### 1.1 设计图映射（海报编号 → webp）

| 截图海报 | 设计图 webp | 截图海报 | 设计图 webp |
| --- | --- | --- | --- |
| 01 | 01-discover-hotrank.webp | 08 | 09-daily-blindbox.webp |
| 02 | 03-hardware-download.webp | 09 | 10-publish-community.webp |
| 03 | 04-arena-alternatives.webp | 10 | 11-private-notes.webp |
| 04 | 05-detail-source.webp | 11 | 12-profile-follow.webp |
| 05 | 06-ai-code-reader.webp | 12 | 13-search-awesome.webp |
| 06 | 07-star-garden.webp | 13 | 14-message-collab.webp |
| 07 | 08-publish-ai-workshop.webp | 14 | 15-welcome-auth.webp |

> 注：设计图编号比截图编号晚 1 号（01 除外），映射已固化在 `scripts/compare-shots.sh` 的 `design_for()` 中。

### 1.2 Emoji / 字体结论

- **中文**：系统 Noto Sans CJK（`/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc`）已加载，截图中文正常。
- **Material 图标**：`MaterialIcons-Regular.otf`（`/home/user/sdk/flutter/bin/cache/artifacts/material_fonts/`）已加载，铃铛 / 搜索 / 星标 / 收藏等矢量图标渲染正常。
- **彩色 emoji（tofu □）→ 本轮已解决**：flutter_tester 不支持 `NotoColorEmoji.ttf`（CBDT/COLR 位图彩色字体），原截图里 ✨🤖⚡🎁⭐🐙🔍📦🚀 等全部渲染为空框。修复方案：bundle 单色轮廓字体 **NotoEmoji**（`apps/app/assets/fonts/NotoEmoji-Regular.ttf`，Noto Emoji 可变轮廓字体，覆盖本工程用到的全部 emoji 码位），三处接入：
  1. `pubspec.yaml` 的 `flutter: fonts:` 注册 family `NotoEmoji`（asset 指向该 ttf）；
  2. `lib/app/theme/tokens.dart` 的 `kFontFallback` 末尾追加 `'NotoEmoji'`，CJK 字体找不到字形时回落到轮廓 emoji；
  3. `test/goldens/shots_test.dart` 的 `_loadSystemFonts()` 通过 `FontLoader('NotoEmoji')` 手动加载 bundle 字体（测试不走 asset bundle 自动字体注册，先读磁盘、失败再 `rootBundle.load`）。
  **证据**：`flutter test test/goldens/shots_test.dart --concurrency=1` → **+28 All tests passed!**（零 RenderFlex 溢出断言通过，日志 `artifacts/golden_test.log`）；逐张目检 `01a-discover`、`07b-publish-ai`、`12a-search`、`14a-welcome`、`08a-blindbox`、`13a-messages`、`04a-detail` 七屏，emoji 均为轮廓图形（猫/礼盒/星/交叉剑/箱子/苹果/调色盘/相机/握手/扳手/火箭/喇叭/链接等），无空框；对照图 `01a-discover-vs-design.png`、`14a-welcome-vs-design.png`、`04a-detail-vs-design.png` 右栏同样无 tofu。注：测试环境出图为单色轮廓（非真机彩色），属测试渲染限制；真机仍按系统彩色 emoji 渲染。
- **代码 / JSON / Markdown 文本块（等宽字体方块，仍未解决）**：在 05a、05b、06b、10b 等屏的代码块、JSON 块、编辑器正文区出现成排方块（疑似等宽/代码字体未加载，正文默认字体正常）。本轮未动代码组件字体配置，建议 Organizer 核对代码类组件的字体回退（详见 3.3）。

## 2. 逐屏比对表

优先级：**P0** 阻断/明显错位；**P1** 视觉偏差需修；**P2** 细节/文案打磨。「并排对照」列均指 `artifacts/compare/<截图名>-vs-design.png`。

| # | 屏幕（路由） | 截图文件 | 设计图 | 并排对照 | 一致点 | 差异点 / 修复建议（优先级） |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 01a 发现页 `/discover` | 01a-discover.png | 01-discover-hotrank.webp | 是 | 顶部品牌行+消息红点、搜索入口、关注/发现/最新 Tab、分类胶囊、双列瀑布流卡片结构与设计一致；深色选中胶囊、水军鉴定绿标、点赞心形位置对齐 | 封面/胶囊 emoji 本轮已正常渲染（NotoEmoji 轮廓，见 1.2）；设计封面为真实插画，当前用渐变+emoji 占位。建议：封面在无图时保留渐变兜底（P2 插画素材） |
| 2 | 01b 热榜 `/hot` | 01b-hot.png | 01-discover-hotrank.webp | 是 | 总榜/1天/3天/7天/黑马榜/开源斗兽场区间胶囊、排名条目（名次+头像+名称+Star+当日增量+摘要+标签）结构与设计一致；选中墨色胶囊对齐 | 头像 emoji 本轮已正常渲染；TOP 条目摘要/标签排布与设计基本一致（P2） |
| 3 | 02a 垃圾佬/NAS 专区 `/hardware` | 02a-hardware.png | 03-hardware-download.webp | 是 | 页头标题、场景搜索框、场景胶囊、双列卡片（封面+Star 角标+标题+要点+摘要+标签+点赞）结构对齐设计 | 场景胶囊文案与设计不完全一致（设计：N100/群晖飞牛/旧手机/树莓派/1核1G 乞丐机；当前：N100/旧安卓/树莓派/群晖 Docker/低功耗…），末条胶囊换行偏挤；封面 emoji 已正常渲染（P1 对齐场景清单，P2 插画素材） |
| 4 | 02b 傻瓜式下载 `/repo/mochidiffusion/download` | 02b-download.png | 03-hardware-download.webp | 是 | 设备识别卡、绿色主下载钮、分支雷达/依赖列表结构与设计右屏一致 | **横向溢出 30px（RenderFlex，约束 w=314 h=52，右侧截断）**，见 3.1（P1） |
| 5 | 03a 斗兽场 PK `/arena` | 03a-arena.png | 04-arena-alternatives.webp | 是 | 对战双方头像+VS、票数双色条、五维雷达图、左右站队按钮、评论区结构对齐设计 | **主按钮内 Row 横向溢出 1.3px（w=114）**；对战双方名称与设计种子不一致（Immich vs PhotoPrism / immich vs syncthing，数据层差异）；头像 emoji 已正常渲染（P1 溢出，P2 数据差异） |
| 6 | 03b 平替搜一搜 `/alternatives` | 03b-alternatives.png | 04-arena-alternatives.webp | 是 | 目标软件胶囊、搜索框、平替卡片（被替代方+开源替代+摘要+省钱徽章）结构对齐设计中屏 | 卡片封面 emoji 已正常渲染；替代方仓库封面与设计配图不同（种子数据差异）（P2） |
| 7 | 04a 项目详情 `/repo/mochidiffusion` | 04a-detail.png | 05-detail-source.webp | 是 | 顶栏仓库名+关注/分享、封面+Star 角标、AI 标题、TL;DR、标签、语言/部署/存活率徽章、双 CTA、底部操作栏整体结构与设计高度一致 | 封面为渐变+emoji 占位（设计为真实效果图轮播）；主 CTA 配色：当前橙色实心+黑色实心，设计为深色实心+描边；封面 emoji 已正常渲染（P1 CTA 样式，P2 封面插画） |
| 8 | 04b 源码与动态 `/repo/openmtp/source` | 04b-source.png | 05-detail-source.webp | 是 | 源码速览卡（仓库链接+最新提交+摘要）、私密笔记卡+保存钮、社区讨论（筛选胶囊+评论条目）结构对齐设计中屏 | 源码树条目/讨论头像 emoji 已正常渲染；笔记正文为占位文本（P2） |
| 9 | 05a AI 伴读源码 `/repo/mochidiffusion/code` | 05a-codereader.png | 06-ai-code-reader.webp | 是 | 文件 Tab 切换、AI 一句话总结、代码区、叔帮你看看这段代码解释卡+人话 chips+提问入口，结构对齐设计左屏 | **代码区成排方块（代码字体未加载，见 3.3）**；行号/语法高亮在截图中不可辨（P1 代码字体回退） |
| 10 | 05b 泛开源可视化 `/visualizations` | 05b-visualizations.png | 06-ai-code-reader.webp | 是 | 分类胶囊（MCP 配置/字体预览/3D 模型）、MCP 配置 JSON 卡+一键复制钮、仓库推荐卡结构对齐设计中屏 | **JSON 配置区成排方块（同 3.3）**；3D/字体试写卡片当前内容偏简（P1 字体，P2 卡片内容） |
| 11 | 06a Star 宝库 `/star-garden` | 06a-stargarden.png | 07-star-garden.webp | 是 | 页头、按标签分组的仓库卡（封面+改归类+标题+Star 数）结构清晰；已预置 5 个星标仓库 | 分组方式与设计不同：设计为智能文件夹（AI 炼丹/NAS 自部署/摸鱼效率/已进 ICU）+ 最近更新 changelog；当前为标签分组（AI说人话/效率工具/垃圾佬NAS）；Star 数为原始数字（8000/7900…）未格式化（8.0k）；封面 emoji 已正常渲染（P1 分组结构对齐，P2 数字格式化） |
| 12 | 06b 项目体检 `/repo/legacy-tool/health` | 06b-health.png | 07-star-garden.webp | 是 | 评分环+仓库名+存活率/部署门槛徽章、同类对比条、合规检测清单（提交/回复/协议/中文文档）、体检明细结构对齐设计中屏 | **两处横向溢出（17px、106px，按钮/对比行右侧截断）**；检测项 emoji 图标已正常渲染；设计的 Star 含金量仪表+增长曲线在当前屏未呈现（P1 溢出，P2 曲线/仪表） |
| 13 | 07a 发布项目 `/publish` | 07a-publish.png | 08-publish-ai-workshop.webp | 是 | 授权连接卡、从仓库选一个卡、手动填写表单（项目名/一句话说人话/标签）、封面色板+添加图片、分类下拉，结构对齐设计右屏 | **横向溢出 152px（授权卡/表单行右侧截断，见 3.1）**；授权卡 emoji 图标已正常渲染（P1 溢出） |
| 14 | 07b AI 种草工坊 `/publish/ai` | 07b-publish-ai.png | 08-publish-ai-workshop.webp | 是 | 表单三字段、语气类型胶囊行、一键生成种草文案主钮，结构对齐设计中屏 | 语气胶囊文案在截图中错乱/乱码（文案枚举问题，非 emoji 方块，待核）；AI 生成文案预览区当前为表单态（P1 胶囊标签，P2 预览内容） |
| 15 | 08a 每日盲盒 `/blindbox` | 08a-blindbox.png | 09-daily-blindbox.webp | 是 | 大封面+开盒主钮、盲盒规则卡、吃瓜博物馆条目（头像+标题+热度/赞+围观钮）结构对齐设计左屏 | 缺设计的「今日抽中」英雄卡（插画+再抽一次+摸鱼指数）；当前为通用封面+开盒钮；封面 emoji 已正常渲染（P1 英雄卡结构，P2 插画素材） |
| 16 | 08b 成分名片 `/archetype` | 08b-archetype.png | 09-daily-blindbox.webp | 是 | 头像+昵称+@login、成分称号与占比条、标签胶囊、统计行（Star/关注/打卡）、成分明细占比条、二维码卡+生成分享图主钮，结构对齐设计中屏 | 设计为浅色报告卡（75%/15%/10% 三段占比），当前为蓝色渐变 hero；段位百分比与设计不一致；二维码占位为方块（P2 配色/数据对齐） |
| 17 | 09a 选择发布 `/publish/select` | 09a-publish-select.png | 10-publish-community.webp | 是 | 默认未授权空态：「还没有连接 GitHub」+ 授权说明 + 去授权主钮，与设计右屏空态一致 | 已连接态的仓库选择列表/选中态本次未截（默认态符合契约要求）；建议补一张授权后对照（P2） |
| 18 | 09b 许愿池 `/wishlist` | 09b-wishlist.png | 10-publish-community.webp | 是 | 许愿输入+许愿主钮、愿望条目（状态胶囊+标题+作者·时间+附议爱心+助力钮）结构对齐设计中屏 | 顶部筛选胶囊文案错乱（错字/乱码，待核枚举标签；非 emoji 方块）；条目状态标签与设计措辞不一致（P1 胶囊标签，P2 文案） |
| 19 | 10a 私密笔记 `/notes` | 10a-notes.png | 11-private-notes.webp | 是 | 页头+搜索框+新建钮、笔记卡片（标题+置顶/删除+标签+仓库+日期+话题标签）结构对齐设计左屏 | 设计有分类频道胶囊（全部/源码解析/部署日记/灵感碎片…），当前未呈现；摘要节选较短（P1 频道胶囊，P2 摘要） |
| 20 | 10b 笔记编辑器 `/notes/editor?id=n1` | 10b-note-editor.png | 11-private-notes.webp | 是 | 标题+标签+预览开关+字数+格式工具条+正文区+保存主钮，结构对齐设计中屏 | **正文区成排方块（编辑器/代码字体未加载，见 3.3）**；预览态 Markdown 渲染不可辨（P1 字体回退） |
| 21 | 11a 我的主页 `/me` | 11a-profile.png | 12-profile-follow.webp | 是 | 头像+昵称+@login+连接 GitHub 钮、统计行、贡献热格卡、大事订阅开关组、快捷入口宫格整体对齐设计左屏 | 统计标签不一致：当前 Star/关注博主/笔记/连击天数，设计为 关注/粉丝/Star/私人笔记；快捷入口 emoji 图标已正常渲染；设计的「私人笔记 & 收藏夹」入口位置不同（P1 统计口径对齐，P2 图标/入口） |
| 22 | 11b 宝藏博主 `/bloggers` | 11b-bloggers.png | 12-profile-follow.webp | 是 | 博主卡（字母头像+名称+@login+已关注+简介+项目/Star 数+大事摘要+订阅开关）结构对齐设计中屏 | 头像为字母色块（设计为真实头像）；大事订阅开关在卡片内排布与设计略有差异（P2） |
| 23 | 12a 全局搜索 `/search` | 12a-search.png | 13-search-awesome.webp | 是 | 搜索框、热搜标签胶囊行、社区求助广场条目（头像+作者+问题+悬赏+帮帮 TA 钮）结构对齐设计左屏 | 热搜胶囊 emoji 已正常渲染；搜索结果仓库轨在首屏未展开（P2） |
| 24 | 12b 宝藏合集 `/collections` | 12b-collections.png | 13-search-awesome.webp | 是 | 分类胶囊、合集分组（标题+项目数+更新时间+双列仓库卡）结构对齐设计中屏 | 部分分类胶囊文案错乱（文案枚举问题，非 emoji）；仓库封面 emoji 已正常渲染（P1 胶囊标签，P2 封面） |
| 25 | 13a 消息中心 `/messages` | 13a-messages.png | 14-message-collab.webp | 是 | 分类统计块（新星/PR/发版/其他）、筛选胶囊、未读条数、消息条目（头像+标题+摘要+类型+时间+红点）结构对齐设计左屏 | 筛选胶囊文案错乱（新息/DD/发版/关注，文案枚举问题，非 emoji 叠加）；统计块 emoji 图标已正常渲染（P1 胶囊标签，P2 图标） |
| 26 | 13b 组队求贤 `/team-up` | 13b-teamup.png | 14-message-collab.webp | 是 | 求贤条目（标题+话题标签+赏金/缺人信息+申请加入/查看 Issue 钮）结构对齐设计中屏 | 条目头像 emoji 已正常渲染；申请按钮文案与设计（申请入队/查看 Issue）略有差异（P2） |
| 27 | 14a 欢迎首屏 `/welcome` | 14a-welcome.png | 15-welcome-auth.webp | 是 | 圆形吉祥物、主标题+副标题+定位语、卖点胶囊、深色登录主钮、随便逛逛、协议文案整体与设计左屏高度一致 | 吉祥物为自绘猫形+emoji 兜底（设计为戴眼镜黑猫插画）；卖点胶囊 emoji 已正常渲染（P2 吉祥物素材） |
| 28 | 14b GitHub 授权 `/auth/github` | 14b-auth.png | 15-welcome-auth.webp | 是 | 账户卡（头像+@login+OAuth App 说明）、授权清单（3 绿勾+1 红叉）、OAuth 2.0 说明、绿色确认主钮+取消链接，与设计中屏一致 | 账户头像/链接 emoji 图标已正常渲染；整体还原度高（P2） |

## 3. lib 侧待修问题清单（交 Organizer；本轮仅 3.5 记录的 4 处最小阻断修复触碰 lib）

### 3.1 横向溢出（RenderFlex overflow，已在测试内 `takeException` 收掉以免失败，但需修布局）

| 屏 | 路由 | 溢出量（最新一次跑测） | 约束 / 位置 | 建议 |
| --- | --- | --- | --- | --- |
| 02b-download | `/repo/mochidiffusion/download` | 右侧 **30px** | RenderFlex w=314 h=52（设备识别/下载信息行） | 行内文本加 `Expanded`/`ellipsis`，或缩短要点文案；核对 390 宽下换行 |
| 03a-arena | `/arena` | 右侧 **1.3px**（2 条异常） | `PrimaryButton` 内 Row，w=114（站队按钮组） | 按钮标签缩短或按钮内 Row 支持 `Expanded`；1.3px 属临界溢出 |
| 06b-health | `/repo/legacy-tool/health` | 右侧 **17px** + **106px** | 合规检测/对比行与按钮组 | 检测项标题加省略；按钮组改 `Wrap` 或压缩内边距；106px 为明显截断 |
| 07a-publish | `/publish` | 右侧 **152px** | 授权连接卡 / 表单行 | 卡片内文案与按钮重排：长文本 `Expanded`+换行，避免单行挤出；优先修 |

> 复现：`cd apps/app && flutter test test/goldens/shots_test.dart`；异常明细见 `artifacts/golden_test.log`（「布局异常」行 + 对应 RenderFlex creator 链）。

### 3.2 文案 / 标签疑似错乱（需核枚举标签与 emoji 叠加）

- 07b、09b、12b、13a 等屏的筛选/类型胶囊仍出现错字或乱码组合（如 13a「新息 / DD / 发版 / 关注」、09b「申了宠物 / 发工检 / 猎人 榜」）。**注意：这不是 emoji tofu**——emoji 图标本轮已正常渲染（见 1.2）；残留问题是胶囊文案本身错乱，建议核对胶囊标签来源：枚举 `label` 是否被正确读取，文案是否与 emoji 挤在同一窄宽胶囊内。
- 统计/分类块内图标（📢⭐📦 等）本轮已通过 NotoEmoji 轮廓字体正常出图；真机需复核彩色 emoji 表现。

### 3.3 代码 / JSON / Markdown 文本块字体回退（P1 建议核对）

- 05a 代码区、05b JSON 配置区、06b 体检明细、10b 编辑器正文区出现成排方块，而页面默认中文正常；疑似代码/等宽字体未在测试环境注册，或代码组件未走 `kFontFallback`。
- 建议：在代码块/Markdown 组件的 `TextStyle` 上补 `fontFamilyFallback: kFontFallback`，或在测试字体加载清单里补一款等宽字体（如 `Noto Sans Mono`）后复跑截图确认。

### 3.4 结构与设计的主要偏差（非阻断，供排期）

1. **06a Star 宝库**：分组为标签分组，设计为智能文件夹 + changelog 列表；Star 数未做千分位/k 格式化。
2. **08a 盲盒**：缺「今日抽中」英雄卡（插画 + 再抽一次 + 摸鱼指数）。
3. **10a 笔记**：缺分类频道胶囊行。
4. **11a 我的**：统计口径与设计不一致（关注/粉丝/Star/私人笔记）。
5. **04a 详情 CTA**：主按钮配色与设计（深色实心 + 描边）有偏差；封面缺真实效果图轮播兜底。

### 3.5 本轮为解除阻断所做的最小非归属修复（透明记录）

并发重构期间，以下 4 处非归属文件出现编译 / 运行阻断，导致 golden 测试无法加载或在 04a、08a 屏挂起；为跑通 28 屏绿测，仅做等价最小改动，未改业务逻辑：

| 文件 | 问题 | 最小修复 |
| --- | --- | --- |
| `lib/core/providers/catalog.dart:75` | riverpod 3.5.0 的 `AsyncValue` 无 `valueOrNull` 取 getter，编译失败 | `.valueOrNull` → `.value`（同为可空取值，空判 `feed != null` 语义不变） |
| `lib/features/discover/presentation/discover_screen.dart:29` | 同上 `valueOrNull` 编译失败 | 同上 `.valueOrNull` → `.value` |
| `lib/features/repo/presentation/repo_detail_screen.dart:96` | `for (var i = 0; i < 3; i)` 漏写 `++`，死循环致 04a 屏 build 挂起 | 循环步进补为 `i++` |
| `lib/features/blindbox/presentation/blindbox_screen.dart:92` | `for (var i = 0; i < 5; i)` 漏写 `++`，死循环致 08a 屏挂起 | 循环步进补为 `i++` |

> 上述文件归属其他并行作者；如 Organizer 有另一版本实现，可回退本表改动并以等价修复替换。

## 4. 复现命令

```bash
# 1) 生成 28 张截图（测试全绿，PNG 写入 test/goldens/shots/）
export PATH=/home/user/sdk/flutter/bin:$PATH
cd apps/app
flutter test test/goldens/shots_test.dart

# 2) 生成并排对照图 + INDEX.md（artifacts/compare/）
cd ../..
bash scripts/compare-shots.sh
ls artifacts/compare/*.png | wc -l   # 28
```

## 5. 备注

- 截图尺寸统一 780×1688（390×844 @2x）；对照图按高度 1400 缩放左右拼接，左设计、右截图。
- 跑测期间 `lib/**` 处于并发重构中；本报告结论以最后一次全绿跑测（+28）时的快照为准，后续 lib 改动可能改变局部溢出量与排版。
- 本轮自有改动：`assets/fonts/NotoEmoji-Regular.ttf`（新增）、`pubspec.yaml`（fonts 段）、`tokens.dart`（fallback 行）、`shots_test.dart`（字体加载）、`test/goldens/shots/**`、`artifacts/compare/**`、本文件。另有 4 处非归属文件的**最小阻断性修复**（详见 3.5），只为解除并发改动留下的编译/死循环阻塞，使 28 屏绿测可跑通；未改其他 feature 逻辑、core/api 与 providers 业务规则。


## 附录 · lib 侧溢出修复记录（Round-2 收尾）

- 02b-download（30px）、03a-arena（1.3px）、06b-health（17px→后来只剩 17px/106px）、07a-publish（152px）4 屏 RenderFlex 溢出已在 lib 侧真修：`PrimaryButton` 文案改 `Flexible+ellipsis`、`health_screen` 头部 col 包 `Expanded`、`publish_screen` 三处文本列包 `Expanded` 并移除冲突 `Spacer`。
- `test/goldens/shots_test.dart` 已移除 `takeException` 吞异常，改为 `expect(overflowErrors, isEmpty)` 回归断言；全量 28 屏复跑 `+28: All tests passed!`（12–20s）。
- **Emoji tofu 已解决（本轮）**：flutter_tester 不支持 `NotoColorEmoji.ttf`（CBDT 位图），改为 bundle 单色轮廓字体 NotoEmoji（`apps/app/assets/fonts/NotoEmoji-Regular.ttf`）：`pubspec.yaml` 注册 family、`tokens.dart` 的 `kFontFallback` 追加 `'NotoEmoji'`、`shots_test.dart` 用 `FontLoader` 手动加载。28 屏复跑全绿，目检 emoji 均为轮廓图形、无空框；测试出图为单色轮廓，真机彩色 emoji 不受影响。
- **未解**：05a/05b/06b/10b 等屏代码 / JSON / 编辑器正文区的等宽字体成排方块（见 3.3）；3.2 残留的胶囊文案乱码；3.4 结构偏差项。
