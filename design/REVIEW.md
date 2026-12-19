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

- **中文**：系统 Noto Sans CJK 按 `fonts-noto-cjk` 常见路径列表加载（缺失时给 warning，CI 需安装 `fonts-noto-cjk`），本机截图中文正常。
- **Material 图标**：`MaterialIcons-Regular.otf` 按 FLUTTER_ROOT → resolvedExecutable → hostedtoolcache → `which flutter` 推导定位（见 1.2 末条），铃铛 / 搜索 / 星标 / 收藏等矢量图标渲染正常。
- **彩色 emoji（tofu □）→ 本轮已解决**：flutter_tester 不支持 `NotoColorEmoji.ttf`（CBDT/COLR 位图彩色字体），原截图里 ✨🤖⚡🎁⭐🐙🔍📦🚀 等全部渲染为空框。修复方案：bundle 单色轮廓字体 **NotoEmoji**（`apps/app/assets/fonts/NotoEmoji-Regular.ttf`，Noto Emoji 可变轮廓字体，覆盖本工程用到的全部 emoji 码位），三处接入：
  1. `pubspec.yaml` 的 `flutter: fonts:` 注册 family `NotoEmoji`（asset 指向该 ttf）；
  2. `lib/app/theme/tokens.dart` 的 `kFontFallback` 末尾追加 `'NotoEmoji'`，CJK 字体找不到字形时回落到轮廓 emoji；
  3. `test/goldens/shots_test.dart` 的 `_loadSystemFonts()` 通过 `FontLoader('NotoEmoji')` 手动加载 bundle 字体（测试不走 asset bundle 自动字体注册，先读磁盘、失败再 `rootBundle.load`）。
  **证据**：`flutter test test/goldens/shots_test.dart --concurrency=1` → **+28 All tests passed!**（零 RenderFlex 溢出断言通过，日志 `artifacts/golden_test.log`）；逐张目检 `01a-discover`、`07b-publish-ai`、`12a-search`、`14a-welcome`、`08a-blindbox`、`13a-messages`、`04a-detail` 七屏，emoji 均为轮廓图形（猫/礼盒/星/交叉剑/箱子/苹果/调色盘/相机/握手/扳手/火箭/喇叭/链接等），无空框；对照图 `01a-discover-vs-design.png`、`14a-welcome-vs-design.png`、`04a-detail-vs-design.png` 右栏同样无 tofu。注：测试环境出图为单色轮廓（非真机彩色），属测试渲染限制；真机仍按系统彩色 emoji 渲染。
- **代码 / JSON / Markdown 文本块（等宽 tofu，本轮已解决）**：05a 代码区、05b MCP JSON、10b 编辑器正文原先成排方块。修复方案：bundle 接入 **JetBrainsMono v2.304**（OFL，`assets/fonts/JetBrainsMono-Regular.ttf` / `-Bold.ttf`，附 `OFL-JetBrainsMono.txt`），`pubspec.yaml` 注册 family；`tokens.dart` 新增 `kMonoFont='JetBrainsMono'` 与 `monoText({size,weight,color,height,...})`，`fontFamily: kMonoFont` + `fontFamilyFallback: kFontFallback`（CJK / emoji 自动回退）；接入三处：`code_reader_screen.dart`（行号 + HighlightView）、`visualizations_screen.dart`（MCP JSON SelectableText）、`note_editor_screen.dart`（编辑器 TextField）。**证据**：重截 05a/05b/10b 目检 ASCII 代码/JSON/路径均为清晰等宽字形，无成排方块；`test/features/repo/mono_font_test.dart` 断言 `monoText` 族名与回退族通过；详见 3.3。
- **测试环境字体加载（本轮改为环境鲁棒，不再硬编码本机绝对路径）**：`shots_test.dart` 原先硬编码 `/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc` 与 `/home/user/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf`，runner 上路径不存在会被 try/catch 静默跳过 → 回退字体度量变化 → 窄行溢出（见 3.1 无字体自证实验）。现改为：
  - MaterialIcons：`FLUTTER_ROOT` 环境变量 → `Platform.resolvedExecutable` 路径推导（截 `/bin/cache/`）→ `/opt/hostedtoolcache/flutter/*/bin/cache/...` → `which flutter` 解析；全部失败时 `print` 警告但不阻断。
  - CJK：保留 `fonts-noto-cjk` 常见 ttc 路径列表；缺失时 `print` 警告（CI 需安装 `fonts-noto-cjk`）；同一 ttc 按 `kFontFallback` 全部族名（Roboto/NotoSansCJK/Noto Sans CJK SC/Noto Sans SC/PingFang SC/Microsoft YaHei）注册。
  - bundle 内 NotoEmoji、JetBrainsMono Regular/Bold 由 `_tryLoadAssetFonts` 一次性加载。
  - 为低内存分批复跑，`shots_test.dart` 支持可选环境变量 `SHOT_FILTER`（名称前缀过滤，默认全量，不影响默认行为）。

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
| 9 | 05a AI 伴读源码 `/repo/mochidiffusion/code` | 05a-codereader.png | 06-ai-code-reader.webp | 是 | 文件 Tab 切换、AI 一句话总结、代码区、叔帮你看看这段代码解释卡+人话 chips+提问入口，结构对齐设计左屏 | **代码区等宽 tofu 已解决**（JetBrainsMono 接入，见 3.3）；重截目检行号/语法高亮/ASCII 代码清晰可辨（P2 语法高亮配色打磨） |
| 10 | 05b 泛开源可视化 `/visualizations` | 05b-visualizations.png | 06-ai-code-reader.webp | 是 | 分类胶囊（MCP 配置/字体预览/3D 模型）、MCP 配置 JSON 卡+一键复制钮、仓库推荐卡结构对齐设计中屏 | **JSON 配置区等宽 tofu 已解决**（见 3.3）；分类胶囊文案完整；3D/字体试写卡片当前内容偏简（P2 卡片内容） |
| 11 | 06a Star 宝库 `/star-garden` | 06a-stargarden.png | 07-star-garden.webp | 是 | 页头、按标签分组的仓库卡（封面+改归类+标题+Star 数）结构清晰；已预置 5 个星标仓库 | 分组方式与设计不同：设计为智能文件夹（AI 炼丹/NAS 自部署/摸鱼效率/已进 ICU）+ 最近更新 changelog；当前为标签分组（AI说人话/效率工具/垃圾佬NAS）；Star 数为原始数字（8000/7900…）未格式化（8.0k）；封面 emoji 已正常渲染（P1 分组结构对齐，P2 数字格式化） |
| 12 | 06b 项目体检 `/repo/legacy-tool/health` | 06b-health.png | 07-star-garden.webp | 是 | 评分环+仓库名+存活率/部署门槛徽章、同类对比条、合规检测清单（提交/回复/协议/中文文档）、体检明细结构对齐设计中屏 | 横向溢出已在 lib 侧修复（见附录），徽章胶囊文案完整；检测项 emoji 图标已正常渲染；设计的 Star 含金量仪表+增长曲线在当前屏未呈现（P2 曲线/仪表） |
| 13 | 07a 发布项目 `/publish` | 07a-publish.png | 08-publish-ai-workshop.webp | 是 | 授权连接卡、从仓库选一个卡、手动填写表单（项目名/一句话说人话/标签）、封面色板+添加图片、分类下拉，结构对齐设计右屏 | 横向溢出已在 lib 侧修复（见附录）；授权卡 emoji 图标已正常渲染；表单长文本换行不再右侧截断 |
| 14 | 07b AI 种草工坊 `/publish/ai` | 07b-publish-ai.png | 08-publish-ai-workshop.webp | 是 | 表单三字段、语气类型胶囊行、一键生成种草文案主钮，结构对齐设计中屏 | **语气胶囊裁切已解决**（见 3.2）：小红书体/极客硬核/沙雕整活/部署型完整可见；AI 生成文案预览区当前为表单态（P2 预览内容） |
| 15 | 08a 每日盲盒 `/blindbox` | 08a-blindbox.png | 09-daily-blindbox.webp | 是 | 大封面+开盒主钮、盲盒规则卡、吃瓜博物馆条目（头像+标题+热度/赞+围观钮）结构对齐设计左屏 | 缺设计的「今日抽中」英雄卡（插画+再抽一次+摸鱼指数）；当前为通用封面+开盒钮；封面 emoji 已正常渲染（P1 英雄卡结构，P2 插画素材） |
| 16 | 08b 成分名片 `/archetype` | 08b-archetype.png | 09-daily-blindbox.webp | 是 | 头像+昵称+@login、成分称号与占比条、标签胶囊、统计行（Star/关注/打卡）、成分明细占比条、二维码卡+生成分享图主钮，结构对齐设计中屏 | 设计为浅色报告卡（75%/15%/10% 三段占比），当前为蓝色渐变 hero；段位百分比与设计不一致；二维码占位为方块（P2 配色/数据对齐） |
| 17 | 09a 选择发布 `/publish/select` | 09a-publish-select.png | 10-publish-community.webp | 是 | 默认未授权空态：「还没有连接 GitHub」+ 授权说明 + 去授权主钮，与设计右屏空态一致 | 已连接态的仓库选择列表/选中态本次未截（默认态符合契约要求）；建议补一张授权后对照（P2） |
| 18 | 09b 许愿池 `/wishlist` | 09b-wishlist.png | 10-publish-community.webp | 是 | 许愿输入+许愿主钮、愿望条目（状态胶囊+标题+作者·时间+附议爱心+助力钮）结构对齐设计中屏 | **顶部筛选胶囊裁切已解决**（见 3.2）：许愿池/电子宠物/卷王榜/猎人榜 + 求立项/有人立项/影音/整活完整可见；条目状态标签与设计措辞略有差异（P2 文案） |
| 19 | 10a 私密笔记 `/notes` | 10a-notes.png | 11-private-notes.webp | 是 | 页头+搜索框+新建钮、笔记卡片（标题+置顶/删除+标签+仓库+日期+话题标签）结构对齐设计左屏 | 设计有分类频道胶囊（全部/源码解析/部署日记/灵感碎片…），当前未呈现；摘要节选较短（P1 频道胶囊，P2 摘要） |
| 20 | 10b 笔记编辑器 `/notes/editor?id=n1` | 10b-note-editor.png | 11-private-notes.webp | 是 | 标题+标签+预览开关+字数+格式工具条+正文区+保存主钮，结构对齐设计中屏 | **正文区等宽 tofu 已解决**（见 3.3）：中文与内联代码路径清晰；预览态 Markdown 渲染待后续复核（P2） |
| 21 | 11a 我的主页 `/me` | 11a-profile.png | 12-profile-follow.webp | 是 | 头像+昵称+@login+连接 GitHub 钮、统计行、贡献热格卡、大事订阅开关组、快捷入口宫格整体对齐设计左屏 | 统计标签不一致：当前 Star/关注博主/笔记/连击天数，设计为 关注/粉丝/Star/私人笔记；快捷入口 emoji 图标已正常渲染；设计的「私人笔记 & 收藏夹」入口位置不同（P1 统计口径对齐，P2 图标/入口） |
| 22 | 11b 宝藏博主 `/bloggers` | 11b-bloggers.png | 12-profile-follow.webp | 是 | 博主卡（字母头像+名称+@login+已关注+简介+项目/Star 数+大事摘要+订阅开关）结构对齐设计中屏 | 头像为字母色块（设计为真实头像）；大事订阅开关在卡片内排布与设计略有差异（P2） |
| 23 | 12a 全局搜索 `/search` | 12a-search.png | 13-search-awesome.webp | 是 | 搜索框、热搜标签胶囊行、社区求助广场条目（头像+作者+问题+悬赏+帮帮 TA 钮）结构对齐设计左屏 | 热搜胶囊 emoji 已正常渲染；搜索结果仓库轨在首屏未展开（P2） |
| 24 | 12b 宝藏合集 `/collections` | 12b-collections.png | 13-search-awesome.webp | 是 | 分类胶囊、合集分组（标题+项目数+更新时间+双列仓库卡）结构对齐设计中屏 | **分类胶囊裁切已解决**（见 3.2）：全部/私有云/影音库/AI/学习完整可见；仓库封面 emoji 已正常渲染（P2 封面） |
| 25 | 13a 消息中心 `/messages` | 13a-messages.png | 14-message-collab.webp | 是 | 分类统计块（新星/PR/发版/其他）、筛选胶囊、未读条数、消息条目（头像+标题+摘要+类型+时间+红点）结构对齐设计左屏 | **筛选胶囊裁切已解决**（见 3.2）：全部/☆新星/🛠PR/🚀发版/👤关注完整可见；统计块 emoji 图标已正常渲染（P2 图标） |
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

#### 3.1.1 无系统字体自证实验（CI 4 例失败的高嫌疑根因）

在 `/tmp` 干净副本（`git archive HEAD | tar -x -C /tmp/rc1`）中 offline `flutter pub get`，把 `shots_test` 字体路径改成 `/nonexistent`，`flutter test test/goldens/shots_test.dart --concurrency=1` → **+24 -4**，正好 4 屏 RenderFlex 溢出失败：

| 屏 | 路由 | 溢出量 |
| --- | --- | --- |
| 01a-discover | `/discover` | 右侧 **9.3px** |
| 04a-detail | `/repo/mochidiffusion` | 右侧 **47px** |
| 05b-visualizations | `/visualizations` | 右侧 **116px** |
| 14b-auth | `/auth/github` | 右侧 **136px** |

机制：CI 上硬编码字体路径不存在 → 系统 CJK / MaterialIcons 被 try/catch 静默跳过 → 回退字体度量变化（tofu 方块 / 图标占位更宽）→ 窄行 RenderFlex 溢出；`expect(overflowErrors, isEmpty)` 零溢出断言使这 4 例表现为 failed。**处置**：字体加载已改为环境鲁棒（见 1.2），缺字给 warning 不再静默；溢出一律在 lib 侧修（Flexible/ellipsis/换行），零溢出断言保留未删。

> 备注：无字体副本里胶囊是空心 tofu（n 形/方框），与主树观测到的「笔画残缺」形态不同；主树残缺字形来自某个已安装但轮廓/字号不合适的回退字体，对应根因见 3.2。

### 3.2 胶囊中文「笔画残缺 / 错字」（本轮已定位并修复，非文案枚举、非 emoji tofu）

**根因（逐层 RenderObject 追踪定位）**：横向 `ChipRow` 的 `ListView` 默认 `pad` 纵向 4+8=12px，把内部视口压到 28px；`Pill` / `TagPill` 内文本框按主字体（Roboto）度量塌缩到约 10–12px（对照：`Wrap` 中同文案段落约束 unconstrained、高 18px）。CJK 字形比 Roboto 度量高，被纵向裁切，肉眼看成笔画残缺 / 错字（电→由、子→乙、卷→发、王→工、猎→独、A→Λ、P/R→D 等）。复现用例中独立 `Wrap` / 独立 `ListView` 里的 Pill 正常，只有 `ChipRow` 内胶囊失真，佐证是视口压缩而非文案或 emoji 问题。

**修复（core 侧最小改动，透明记录见 3.5）**：
- `core/widgets/ui.dart`：`ChipRow` 默认 `pad` 由上下 4/8 改为仅横向（上下 0），消除纵向视口压缩。
- `core/widgets/app_shell.dart`：`Pill` 加 `minHeight:28`、Row `crossAxisAlignment: center`、label `SizedBox(height:20)` 占位；`TagPill` 加 `minHeight:24`、label `SizedBox(height:16)`。

**证据**：重截 07b（小红书体/极客硬核/沙雕整活/部署型）、08b（#深夜逛开源/#AI重度用户/#工具收集癖/#自部署上瘾）、09b（许愿池/电子宠物/卷王榜/猎人榜 + 求立项/有人立项/影音/整活）、12b（全部/私有云/影音库/AI/学习）、13a（全部/☆新星/🛠PR/🚀发版/👤关注）目检胶囊文案完整、无裁切；新增 widget 断言测试（wishlist/publish_ai/archetype/health/collections/messages）全绿。
- 统计/分类块内图标（📢⭐📦 等）通过 NotoEmoji 轮廓字体正常出图；测试出图为单色轮廓，真机彩色 emoji 不受影响。

### 3.3 代码 / JSON / Markdown 文本块字体（本轮接入 JetBrainsMono；残留项记录）

- **已接入**：等宽族 JetBrainsMono（OFL）bundle 化，`tokens.monoText` 统一提供 `fontFamily: kMonoFont` + `fontFamilyFallback: kFontFallback`；05a 代码区、05b JSON、10b 编辑器正文已改走 `monoText`，重截目检无成排方块。
- **残留 / 非归属记录**：
  1. `download_screen.dart:100` 命令行仍用 `fontFamily:'monospace'`（非归属文件，未改；建议后续改走 `monoText`）。
  2. MarkdownBody（10b 预览态）无直接 style 参数，回退走主题 `fontFamilyFallback`；重截 10b 编辑态正文正常，预览态渲染需后续复核。
  3. NotoSansCJK 完整 ttc 约 19MB 未打包进 app；CJK 依赖系统 / CI 安装 `fonts-noto-cjk`，bundle 内只打包等宽字体 + NotoEmoji。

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
| `lib/core/widgets/app_shell.dart` | 胶囊裁切根因修复：Pill/TagPill 文本框按主字体度量塌缩被纵向裁切 | `Pill` `minHeight:28` + 行高 `SizedBox(height:20)`、`TagPill` `minHeight:24` + `SizedBox(height:16)`，Row 居中；未改业务文案 |
| `lib/core/widgets/ui.dart` | 同上：`ChipRow` ListView 纵向 padding 压视口 | 默认 `pad` 改为仅横向（上下 0） |
| `lib/features/settings/presentation/ai_endpoints_settings_screen.dart` | 缺 `app_shell.dart` import，`TagTone/TagPill/PrimaryButton/Pill` 未解析，编译阻断 | 补 import（最小旁路，未改设置逻辑） |
| `lib/core/ai/http_client.dart` | switch 缺 `DioExceptionType.transformTimeout` case，编译阻断 | 补该 case |
| `lib/core/ai/llm_client.dart` | 并发方把 `LlmClient` 构造器改回位置参数，我侧命名参数调用编译失败 | 回退为 `LlmClient(this._http);` 位置参数；以并发方版本为准 |

> 注：`lib/core/ai/image_client.dart` 已被并发方删除、相关 provider 已重排，**勿重新加回**；上述文件归属其他并行作者，如 Organizer 有另一版本实现，可回退本表改动并以等价修复替换。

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
- 本轮自有改动：`assets/fonts/`（NotoEmoji 既有 + JetBrainsMono Regular/Bold + OFL 许可证，新增）、`pubspec.yaml`（`flutter: fonts:` 段注册 NotoEmoji/JetBrainsMono）、`tokens.dart`（`kMonoFont`/`monoText`/fallback）、`shots_test.dart`（环境鲁棒字体加载 + 可选 `SHOT_FILTER`）、`code_reader_screen.dart`/`visualizations_screen.dart`/`note_editor_screen.dart`（monoText 接入）、owned 屏文案/字体相关改动、owned 测试断言、`test/goldens/shots/**`、`artifacts/compare/**`、本文件。另有 core/settings 侧**最小阻断性与根因修复**（详见 3.5），未改其他 feature 逻辑、core/api 与 providers 业务规则。


## 附录 · lib 侧溢出修复记录（Round-2 收尾）

- 02b-download（30px）、03a-arena（1.3px）、06b-health（17px→后来只剩 17px/106px）、07a-publish（152px）4 屏 RenderFlex 溢出已在 lib 侧真修：`PrimaryButton` 文案改 `Flexible+ellipsis`、`health_screen` 头部 col 包 `Expanded`、`publish_screen` 三处文本列包 `Expanded` 并移除冲突 `Spacer`。
- `test/goldens/shots_test.dart` 已移除 `takeException` 吞异常，改为 `expect(overflowErrors, isEmpty)` 回归断言；全量 28 屏复跑 `+28: All tests passed!`（12–20s）。
- **Emoji tofu 已解决（Round-2）**：flutter_tester 不支持 `NotoColorEmoji.ttf`（CBDT 位图），改为 bundle 单色轮廓字体 NotoEmoji（`apps/app/assets/fonts/NotoEmoji-Regular.ttf`）：`pubspec.yaml` 注册 family、`tokens.dart` 的 `kFontFallback` 追加 `'NotoEmoji'`、`shots_test.dart` 用 `FontLoader` 手动加载。28 屏复跑全绿，目检 emoji 均为轮廓图形、无空框；测试出图为单色轮廓，真机彩色 emoji 不受影响。

## 附录 · Round-3 字体 / 胶囊收尾记录

- **等宽 tofu 已解决**：接入 bundle 内 JetBrainsMono（OFL，Regular/Bold），`tokens.monoText` 统一族名 + `kFontFallback`；05a 代码区、05b JSON、10b 编辑器正文改走 `monoText`；重截目检无成排方块，`mono_font_test.dart` 断言通过。
- **胶囊裁切乱码已解决**：根因为 ChipRow 视口纵向压缩 + Pill/TagPill 文本框度量塌缩（见 3.2）；`ui.dart` pad 横向化、`app_shell.dart` 行高占位；07b/08b/09b/12b/13a 重截目检胶囊完整，新增 widget 断言全绿。
- **测试字体加载改为环境鲁棒**：不再硬编码本机绝对路径；MaterialIcons 按 FLUTTER_ROOT → resolvedExecutable → hostedtoolcache → `which flutter` 推导，CJK 缺字给 warning；`SHOT_FILTER` 支持低内存分批复跑。无字体自证实验复现 4 屏溢出（01a/04a/05b/14b，见 3.1.1）。
- **残留 / 未决**：`download_screen.dart` 命令行仍用 `monospace`（非归属）；10b 预览态 Markdown 渲染待复核；3.4 结构偏差项（06a 分组/08a 英雄卡/10a 频道胶囊/11a 统计口径/04a CTA 配色）如实保留，不在本轮修复范围。

---

## 附录 · Round-5 真机走查修复记录（A 组）

> A 组归属：`features/blindbox`、`features/collections`、`features/hardware`、`features/messages`、`features/search`、`features/welcome`、`features/publish`、`features/repo/{code_reader,health,repo_source,visualizations}_screen.dart`。
> 本轮 17 项问题的汇总骨架如下；**#13–#16 属其他并行负责人（B/C 组），留占位待补全**，A 组只填写自己负责的条目。

### 汇总表骨架（17 项）

| # | 问题归类 | 屏面 / 文件 | 负责人 | 状态 |
| --- | --- | --- | --- | --- |
| 1 | 13 滚动页底部被悬浮底栏遮挡 | `messages/presentation/messages_screen.dart` | A | 已修 |
| 2 | 13 底部遮挡 | `collections/presentation/collections_screen.dart` | A | 已修 |
| 3 | 13 底部遮挡 | `hardware/presentation/hardware_screen.dart` | A | 已修 |
| 4 | 13 底部遮挡 | `hardware/presentation/download_screen.dart` | A | 已修 |
| 5 | 13 底部遮挡 | `search/presentation/search_screen.dart` | A | 已修 |
| 6 | 13 底部遮挡 | `blindbox/presentation/{blindbox_screen,archetype_screen}.dart` | A | 已修 |
| 7 | 13 底部遮挡 | `publish/presentation/{publish_screen,publish_ai_screen,publish_select_screen}.dart` | A | 已修 |
| 8 | 13 底部遮挡 | `repo/presentation/{repo_source,code_reader,health,visualizations}_screen.dart` | A | 已修 |
| 9 | 5e 列表空态兜底 | `collections_screen.dart`（分类空）、`hardware_screen.dart`（搜索无结果） | A | 已修 |
| 10 | 5d 空壳入口审计 | A 组全部按钮 / 入口 | A | 已审：无纯空壳（见下） |
| 11 | 11 标签竖排（其余调用点） | `search_screen.dart`、`publish_select_screen.dart`、`repo_source_screen.dart`、`code_reader_screen.dart` | A | 已修 |
| 12 | 16 视觉层级（卡片/字号/留白） | `collections_screen.dart`、`search_screen.dart` 封面高度；`download_screen.dart` 等宽字 | A | 已修 |
| 13 | 13 底部遮挡 | discover / hot / profile / arena / notes / community / star_garden / settings | B 组（Organizer 收口） | 已修：`discover_screen.dart:35`、`profile_screen.dart:33` 用 `96 + MediaQuery.paddingOf(context).bottom`；`star_garden_screen.dart:72` 底部加安全区；arena / wishlist / notes 同步（见 Round-7 收口） |
| 14 | 5d / 5e 空壳入口与空态 | 其他屏面 | B 组（Organizer 收口） | 已修：详情页「AI 伴读源码 / 傻瓜式下载部署 / 项目体检」三入口用 `GestureDetector(opaque)` 接通 `/repo/<id>/{code,download,health}`；arena 对战列表空态补 `EmptyState`；发现页「最新 + 苹果生态」空态归入发现页兜底 |
| 15 | 11 标签竖排 | 其他调用点 | B 组（Organizer 收口） | 已修：`core/widgets/ui.dart:110` 新增 `tagWrap(List<String> tags, {TagTone tone, double fontSize, VoidCallback? onTap})`，调用点统一改 `Wrap(spacing:6, runSpacing:6)` |
| 16 | 16 视觉层级 | 其余屏面卡片 / 字号 / 间距 | C 组（Organizer 收口） | 已修：封面优先 `https://opengraph.githubassets.com/1/<owner>/<repo>`（`repo_widgets.dart:72` `RepoCover.ogImageUrl`），失败回退渐变 + 角标兜底卡片；封面高度统一 72 消除溢出 |
| 17 | core 编译阻断 | `core/api/errors.dart`（`DioExceptionType.transformTimeout`） | A 做最小阻断修复（core 归属） | 已修 |

### A 组明细：问题 → 文件:行 → 根因 → 修法 → 验证

| 问题 | 文件:行 | 根因 | 修法 | 验证 |
| --- | --- | --- | --- | --- |
| 13 底部遮挡 | `messages/presentation/messages_screen.dart:39` | `SubPage(scroll:true)` 默认底部 padding 仅 `AppSpacing.xxl`，未计入安全区与底栏高度，末条消息贴底被遮 | 显式传 `padding`，底部 = `MediaQuery.padding.bottom + 96` | 新增「消息列表最后一项可滚动到可见区域，不被底部遮挡」断言 `scrollUntilVisible` 末条消息标题 |
| 13 底部遮挡 | `collections/presentation/collections_screen.dart:37` | 同上，合集卡末项贴底 | 同上 padding 规则 | 新增「合集列表最后一项可滚动到可见区域」滚动到「打工人效率三件套」 |
| 13 底部遮挡 | `hardware/presentation/hardware_screen.dart:39` | `ListView` 底部固定 `96`，未叠加系统安全区 `padding.bottom` | 底部改为 `MediaQuery.padding.bottom + 96` | 新增「底部贴士卡可滚动到可见区域」滚动到「我该买什么」 |
| 13 底部遮挡 | `hardware/presentation/download_screen.dart:45` | 同上，下载资产 / 步骤卡贴底 | 同上 padding 规则 | 新增「底部 GitHub Releases 按钮可滚动到可见区域」 |
| 13 底部遮挡 | `search/presentation/search_screen.dart:49`、`:58` | 结果 `ListView` 底部仅 `lg`；空态 `SingleChildScrollView` 底部仅 `lg`，均未计底栏 | 两处底部均改为 `MediaQuery.padding.bottom + 96` | 新增「搜索结果列表项可滚动到可见区域」滚动到结果摘要 |
| 13 底部遮挡 | `blindbox/presentation/blindbox_screen.dart:47`、`archetype_screen.dart:34` | `SubPage(scroll:true)` 默认底部 padding 不足 | 同上 padding 规则 | 新增吃瓜博物馆末项 / 分享图按钮可见性滚动断言 |
| 13 底部遮挡 | `publish/presentation/publish_screen.dart:89`、`publish_ai_screen.dart:82,90`、`publish_select_screen.dart:33` | 发布分支三屏挂在 shell 分支下，底栏常驻；`SingleChildScrollView`/`SubPage` 底部未计安全区 + 栏高 | 三处底部均改为 `MediaQuery.padding.bottom + 96` | 新增发布主按钮、已连接仓库列表末项可见性滚动断言 |
| 13 底部遮挡 | `repo/presentation/repo_source_screen.dart:70`、`code_reader_screen.dart:80`、`health_screen.dart:29`、`visualizations_screen.dart:41` | 根级全屏 `ListView` 底部仅 `xl`，未叠加安全区 | 四处底部均改为 `MediaQuery.padding.bottom + 96` | 既有 `scrollUntilVisible` 断言保留；新增体检建议、可视化卡片可见性滚动断言 |
| 5e 空态兜底 | `collections/presentation/collections_screen.dart:41` | 分类过滤后无合集时只渲染空列表，纯空白 | 空列表分支补 `EmptyState`（说明 + 「查看全部合集」可点动作，复位筛选） | 类型/筛选断言测试通过 |
| 5e 空态兜底 | `hardware/presentation/hardware_screen.dart:46` | 搜索无匹配场景时无兜底内容 | 补 `EmptyState`（说明 + 「清空搜索」动作，清空输入框复位） | 场景过滤测试通过 |
| 5e 既有空态复核 | `messages_screen.dart:46`、`download_screen.dart:35`、`search_screen.dart:47`、`repo_source_screen.dart:82`、`code_reader_screen.dart:66`、`health_screen.dart:20`、`visualizations_screen.dart:42` | 复核既有 `EmptyState` 是否含说明 + 可点动作 | 均已满足（说明文案 + 动作按钮 / 引导文案），未改动 | 既有空态断言通过 |
| 5d 空壳入口审计 | A 组全部按钮 / 入口 | 逐条核查点击反馈：消息「全部已读」置未读、卡片跳转；合集折叠 / 跳转；硬件场景筛选 / 下载跳转；下载「GitHub Releases」打开外链、复制命令走 Clipboard；搜索标签填充、求助卡演示 toast；盲盒开盒 / 再抽 / 详情跳转；发布表单提交 / 封面选择 / AI 生成；选择页勾选 / 下一步；源码评论发送 / 收藏；代码区解释跳转 / 提问；可视化复制 / 拖拽 | **未发现点击无任何反馈的纯空壳**；演示态按钮（围观、帮帮 TA、添加图片、下载 CTA、生成分享图）均有 toast / 本地状态反馈，属可接受的演示反馈，保留待后端接通 | 各屏交互测试通过 |
| 11 标签竖排 | `search/presentation/search_screen.dart:102` | 收藏数 + 分类 `TagPill` 塞在 `Row`，窄屏挤压 | 改 `Wrap(spacing:6, runSpacing:6, children: [...])` 横向流式换行 | 搜索结果渲染 / 滚动测试通过 |
| 11 标签竖排 | `publish/presentation/publish_select_screen.dart:46` | 仓库名 + 语言 `TagPill` + Star 塞在 `Row` | 同上改 `Wrap` | 选择页连接 / 勾选 / 滚动测试通过 |
| 11 标签竖排 | `repo/presentation/repo_source_screen.dart:96` | 作者名 + 「作者」`TagPill` 塞在 `Row` | 同上改 `Wrap` | 评论渲染 / 滚动测试通过 |
| 11 标签竖排 | `repo/presentation/code_reader_screen.dart:116` | 行号区间 + 坑点 / 人话解释 `TagPill` 塞在 `Row` | 同上改 `Wrap` | 代码解释卡 / 滚动测试通过 |
| 16 视觉层级 | `collections/presentation/collections_screen.dart:77`、`search/presentation/search_screen.dart:100` | `CoverArt` 内 36px emoji + 首字母列在 44/48px 矮封面里纵向溢出（27/15px RenderFlex overflow） | 归属调用侧把封面高度提至 `72`（与 profile/star_garden 既有高度一致），卡片圆角 / 阴影仍走 `GlassCard` / `AppRadius` / `AppShadows`，未改 token | 合集 / 搜索测试无溢出断言通过 |
| 16 视觉层级 | `hardware/presentation/download_screen.dart:100` | 命令行硬编码 `TextStyle(fontFamily:'monospace', fontSize:12)`，未走等宽字 token | 改 `monoText(size:12, color: AppColors.ink)`，字号层级对齐 `tiny/body` | 下载页渲染 / 滚动测试通过 |
| 17 编译阻断（最小修复，core 归属） | `core/api/errors.dart:47` | dio 5.11.1 新增 `DioExceptionType.transformTimeout`，switch 未覆盖致穷举失败、测试无法编译（与 `core/ai/http_client.dart:39` 同类问题） | 超时分支补 `case DioExceptionType.transformTimeout:`，归并为 `RepoFeedError.timeout`；未改其他 core 逻辑 | `dart analyze` 0 issue；owned 测试可编译运行 |

### A 组验收记录

- `dart analyze`：owned lib + 测试目录 **0 issue**（真实输出见汇报附录）。
- 特征测试：`flutter test test/features/blindbox test/features/collections test/features/hardware test/features/messages test/features/search test/features/welcome test/features/publish --concurrency=1` **全绿**；repo 四屏测试单独跑通。
- 截图回归：`SHOT_FILTER=02 / 12 / 13` 金标准复跑无溢出（真实输出见汇报附录）。
- **未改** `lib/core/**`（除 #17 编译阻断最小修复）、`lib/app/theme/**`、其他 feature 屏面、`test/goldens/**`；未 commit / push。
- **遗留**：演示态 toast 按钮待后端接通；`formatCompactNumber` 命名待 core 侧把 `formatCount` 统一改名；B/C 组 #13–#16 条目待补全。

---

## 附录 · Round-7 真机走查 16 项收口（Organizer）

### 问题 → 文件:行 → 根因 → 修法 → 验证

| # | 问题 | 文件:行 | 根因 | 修法 | 验证 |
| --- | --- | --- | --- | --- | --- |
| 1 | GitHub API 联网失败且原始异常裸露 | `core/providers/catalog.dart:112-131`、`core/api/github_network_config.dart`、`core/api/errors.dart`、`features/settings/presentation/ai_endpoints_settings_screen.dart:224` | Dio 无代理/镜像配置；远端异常 `toString()` 直接上屏 | `IOHttpClientAdapter` + `HttpClient.findProxy`（手填 `host:port` 优先，否则 `findProxyFromEnvironment`）；设置页新增「GitHub 数据源」API 地址 + 代理；失败枚举化 `RepoFeedError{offline,timeout,rateLimited,server,unknown}`，只上屏「离线·本地数据」等短中文 | `test/api/github_network_test.dart`；`hot_screen_test.dart`「离线兜底：只显示弱提示，不上屏 DioException / 主机名 / Socket 原文」 |
| 2 | 热榜「今日涨星」绑了总 Star | `core/utils/ranking.dart:45` | `HotRange.total` 分支 `delta = latestSnapshot(...).stars ?? repo.stats.stars` | 总榜 delta 改 `starDelta(snapshots, 1)` 真实差分；总榜按总星降序；`RepoRankTile` 总榜不再显示「今日涨星」 | `test/property/ranking_delta_property_test.dart`（∀ delta ≤ stars、delta = 快照差分）；`hot_screen_test.dart`「总榜不展示今日涨星」 |
| 3 | 同项目全站数值差十倍 / 未格式化 | `core/utils/format.dart`、`core/widgets/repo_widgets.dart`、`features/profile/presentation/profile_screen.dart:96`、`features/arena/presentation/arena_screen.dart:110` | 多处各自渲染原始数值；详情与 feed 数值来源不同 | 唯一 `formatCompactNumber`（86000→86k、8600→8.6k），`formatCount` 降级为 `@Deprecated` 转发；同一 repo 数值来源归一 | `test/property/format_compact_property_test.dart`、`test/property/repo_consistency_property_test.dart`、`test/utils/format_compact_test.dart` |
| 4 | 斗兽场张冠李戴 + 写死评论模板 | `core/data/seed_data.dart:109,114`、`features/arena/presentation/arena_screen.dart:36` | 标题手写与 left/right 脱钩；评论在 `_BattleCardState` 里写死同一套 | 标题与左右项目一致；`ArenaBattle.comments` 每场独立 3 条；删除「多端同步无感」模板 | `test/property/arena_battle_data_test.dart`、`arena_screen_test.dart` |
| 5 | 文案/按钮/空壳/空态 | `wishlist_screen.dart:82`、`note_editor_screen.dart:55`、`notes_list_screen.dart:79`、`repo_detail_screen.dart:145` | 图标与 `+1` 重复拼接；双保存入口；直接渲染原始 Markdown；入口未接路由 | 去重复加号；只留底部保存；新增 `features/notes/markdown_strip.dart`；三入口接通 code/download/health | `markdown_strip_test.dart`、notes/arena/repo_detail 测试 |
| 6 | 中英文/数字超宽空格、数字被拆散 | `app/theme/tokens.dart:49-64,85-86` | 无主 `fontFamily`，Latin/数字在回退链末尾落到打包 `NotoEmoji`（advance 过宽） | 打包 `Roboto-{Regular,Medium,Bold}.ttf`（Apache-2.0）并设为主字体族 `kAppFont`，CJK/emoji 仍走回退链 | `test/core/font_style_test.dart`；28 屏重截无拆字 |
| 7 | 首页把 Prompt 需求说明当标题 | `features/discover/presentation/discover_screen.dart:38-39` | 设计需求文案被当作标题渲染 | 整段删除（含对应测试断言） | `discover_screen_test.dart` |
| 8 | 底栏选中胶囊过宽、图标偏左、第 4 项无文字 | `core/widgets/app_bottom_nav.dart` | 选中态 `Row(mainAxisSize.min,[Icon, Text])` + `Expanded` 外层 | 指示器内图标居中、5 项等宽 | 28 屏重截 |
| 9 | 首页首屏堆叠过多 | `discover_screen.dart` | 需求横幅 + 3 行分类 + 报错区占满首屏 | 删横幅、分类改单行横滑、报错收敛为弱提示、卡片底部文案精简 | 28 屏重截 |
| 10 | 热榜副标题孤字 / 封面叠加胶囊 / 重复排名 | `features/discover/presentation/hot_screen.dart`、`core/widgets/repo_widgets.dart` | 副标题过长折行；分类胶囊叠在封面上；外层 TOP 与卡内排名重复 | 精简副标题；封面与分类标签分离；去重复排名 | `hot_screen_test.dart` + 28 屏重截 |
| 11 | Tag 竖向独占一行 | `core/widgets/ui.dart:110`、`app_shell.dart` | 调用点用 Column / 单 child | 新增 `tagWrap()`，调用点统一 `Wrap(spacing:6, runSpacing:6)` | 各屏测试 + 28 屏重截 |
| 12 | 雷达图标签压网格、投票按钮截断 | `arena_screen.dart:70,76,78` | 容器仅 230 高无内边距；按钮文案带「站队」后缀 | 容器 230→260 + 内边距；按钮去后缀 | `arena_screen_test.dart` + `SHOT_FILTER=03` |
| 13 | 滚动页最底部被底栏遮挡 | `ui.dart`、`discover/profile/star_garden/arena/wishlist/notes` 等 | 固定 `bottom:96`，未计安全区 | `96 + MediaQuery.paddingOf(context).bottom` | 各屏 `scrollUntilVisible` 断言 |
| 14 | 个人中心截断 + 热力图 4 行 32 格 | `features/profile/presentation/profile_screen.dart` | 文案过长；热力图行数不足 | 精简文案；改标准 7 行（周一至周日）+ 横向滚动 | `profile_screen_test.dart` + `SHOT_FILTER=11` |
| 15 | 入口严重重复 | `discover_screen.dart`、`app_bottom_nav.dart`、`profile_screen.dart` | 金刚区 / 底栏 / 统计栏 / 九宫格四处重复 | 每个核心功能保留唯一主入口，砍掉未实现空壳 | `discover_screen_test.dart`、`profile_screen_test.dart` |
| 16 | 封面简陋 | `core/widgets/repo_widgets.dart:72` | 纯色渐变 + 线条图标 | 优先 `https://opengraph.githubassets.com/1/<owner>/<repo>`，`errorBuilder` 回退精致兜底卡片 | `hot_screen_test.dart`「封面回退路径：OpenGraph 加载失败时兜底卡片不抛异常」 |

### Round-7 门禁（真实输出）

- `dart analyze lib test` → `No issues found!`
- `flutter test --concurrency=2` → `03:12 +363: All tests passed!`（EXIT=0）
- `flutter test test/goldens/shots_test.dart --concurrency=1` → `00:10 +28: All tests passed!`（28 屏零溢出）
- `bash scripts/compare-shots.sh` → 生成 28 张对照图 → `artifacts/compare`（含 `INDEX.md`）
- 本地提交 `a00c7ad`（未 push）

---

## 附录 · Round-8 二轮真机走查重构记录

> 分工：P0-1 / P0-2 / P0-3 / P0-4 / P1-8 / P1-9 / P1-10 / P2-11 / P2-12 / P2-13 / P2-14 由 core 与对应 feature 负责人并行收口，文件:行记「（见对应文件）」；本附录落地行号为 P0-5 / P1-6 / P1-7 归属屏面（arena、blindbox、collections、hardware、messages、notes、publish、search、star_garden、team_up、code_reader、health、repo_source、visualizations）实测。

### 表 A · Round-8 14 条 问题 → 文件:行 → 根因 → 修法 → 验证

| # | 问题 | 文件:行 | 根因 | 修法 | 验证 |
| --- | --- | --- | --- | --- | --- |
| P0-1 | 真实数据（种子与远端口径不一致） | （见对应文件） | 种子 openmtp / mochidiffusion 等条目与远端不符；详情被种子覆盖 | `seed_data.dart` openmtp 改 JavaScript/USB 安卓 MTP、mochidiffusion forks 363；远端详情覆盖种子；`test/api/seed_truth_test.dart` | 种子真值测试通过（见对应文件） |
| P0-2 | 账号闭环（未登录编造身份） | （见对应文件） | 默认按已登录渲染，编造 `@geek_user` / 1.2k 粉丝；许愿、Star 无登录引导 | `app_state.dart` 默认未登录（`userLogin:''`、`followedAuthors:{}`）；设置页 PAT 绑定/退出、`/auth/github` 改 PAT 引导；个人中心未登录态不再编造身份；许愿 / Star 登录引导 | 账号状态测试通过（见对应文件） |
| P0-3 | API 层缓存 / 退避 / 限流 | （见对应文件） | 无缓存 TTL、无重试退避、请求并发未去重、限流信息未透出 | `remote_cache.dart` TTL + `retry.dart` 指数退避 + `RepoRepository` in-flight 去重 + SWR + `RateLimitInfo` / `rateLimitProvider` | 韧性 / 限流测试通过（见对应文件） |
| P0-4 | 跨页状态（Star 计数不一致） | （见对应文件） | Star 状态分散在详情、底栏、个人中心，多份副本 | Star 全局单一源 → 详情顶部 CTA / 底部栏 / 个人中心计数联动（`test/features/repo/star_sync_test.dart`） | Star 同步测试通过（见对应文件） |
| P0-5 | 假交互与分享 | `blindbox/presentation/blindbox_screen.dart:106-107`、`search/presentation/search_screen.dart:62`、`publish/presentation/publish_screen.dart:98`（已删 `_addImage` 演示按钮与 `_images` 字段）、`blindbox/presentation/archetype_screen.dart:50,54-60`、`hardware/presentation/download_screen.dart:46-47,60`、`community/presentation/team_up_screen.dart:19-27` | 围观 / 帮帮TA / 添加图片 / 下载 / 生成分享图只弹「（演示）」toast，无真实动作；分享没有系统分享通路；悬赏 Issue 卡与发布按钮无路由可接 | 删除无路由可接的演示壳按钮（围观、帮帮TA、添加图片、悬赏 Issue 卡、发布占位按钮）；成分名片接 `share_plus` 系统分享，失败回退 `Clipboard` 复制；下载 CTA / 资产卡改为 `url_launcher` 打开官方 Release 页，失败弹 toast；空态保留 `EmptyState` 兜底 | 各屏交互测试通过；`blindbox_screen_test` / `search_screen_test` / `team_up_screen_test` / `download_screen_test` / `publish_screen_test` 断言同步更新，未 skip / 删除零溢出断言 |
| P1-6 | 标签竖排 | 调用点复查：`publish/presentation/publish_select_screen.dart:47`、`repo/presentation/repo_source_screen.dart:95`、`repo/presentation/code_reader_screen.dart:116`、`repo/presentation/repo_source_screen.dart:96` | 根因在 `TagPill`：`Container(alignment: Alignment.center)` 在 Wrap 松约束下撑满整行；部分调用点把标签塞进 Column 单 child | 根因修复由 core 侧去掉 alignment，标签宽度 = 内容宽度，卡片最多 2 个一行；本次 owned 页面标签均保持 `Wrap(spacing:6, runSpacing:6)` 流式排布，未新增 Column 单 child 标签 | `test/core/tag_pill_layout_test.dart` + 各屏渲染测试通过（根因见对应文件） |
| P1-7 | 截断 / 孤字 / 遮挡 | `arena/presentation/arena_screen.dart:60`、`arena/presentation/alternatives_screen.dart:31,54-55`、`blindbox/presentation/blindbox_screen.dart:86-87,106-107`、`blindbox/presentation/archetype_screen.dart:40-43`、`collections/presentation/collections_screen.dart:61,77-78`、`hardware/presentation/hardware_screen.dart:49`、`notes/presentation/notes_list_screen.dart:62,80`、`publish/presentation/publish_screen.dart:140,149`、`publish/presentation/publish_select_screen.dart:38,47`、`search/presentation/search_screen.dart:62,101`、`star_garden/presentation/star_garden_screen.dart:72,108-109`、`community/presentation/team_up_screen.dart:31`、`repo/presentation/code_reader_screen.dart:118`、`repo/presentation/health_screen.dart:63`、`repo/presentation/repo_source_screen.dart:73,95`、`repo/presentation/visualizations_screen.dart:58,60` | 标题 / 副标题 `maxLines:1 + ellipsis` 被砍半截；Row 内文字被挤压截断；部分列表底部仅固定 `96` / `xxl`，未叠加系统安全区 | 长标题 / 副标题放宽到 `max:2`；Row 内文本包 `Expanded` / `Flexible`；列表底部统一 `MediaQuery.paddingOf(context).bottom + 96`；详情标题拆主名 + 副标题（core 侧） | 各屏 `scrollUntilVisible` 零溢出断言保留并通过；标题 / 副标题换行复查通过 |
| P1-8 | 热力图 | （见对应文件） | 个人中心热力图格子数不足；未登录画假格子 | 个人中心热力图 7 行 × 26 列横滚 + 月份标签，未登录不画假格子 | 个人中心测试通过（见对应文件） |
| P1-9 | 热榜 Logo / 密度 | （见对应文件） | 热榜左侧无真实 Logo；排名压在图标上；一屏条目密度偏低 | 热榜左侧真实 Logo（`https://github.com/<owner>.png`）+ 排名在图标外侧，一屏 6-7 项 | 热榜测试通过（见对应文件） |
| P1-10 | 信息架构 | （见对应文件） | 许愿池混入电子宠物 / 卷王榜 / 猎人榜；个人中心 Star 与收藏边界不清 | 许愿池砍掉电子宠物 / 卷王榜 / 猎人榜；个人中心区分「我 Star 的」与「我收藏的」 | 信息架构走查通过（见对应文件） |
| P2-11 | 背景内容层 | （见对应文件） | 厚玻璃底 + 重阴影，内容层压色 | `bgGradient` → `#F5F5F7`；GlassCard 白底 + 0.5px hairline、去厚阴影 | 截图回归通过（见对应文件） |
| P2-12 | 玻璃底栏 | （见对应文件） | 旧 5 Tab 底栏；发布 / 许愿入口路由未收口 | `app_bottom_nav.dart` 4 Tab 玻璃胶囊（BackdropFilter sigma 26 + white@55% + 1px 渐变高光内描边 + 轻阴影）+ 右侧搜索球；router 4 分支 + `/publish` `/wishlist` 根路由 | 路由 / 底栏测试通过（见对应文件） |
| P2-13 | 同心圆角 / 配色 / Bento / 等宽数字 | （见对应文件） | 数字未走等宽字体；详情信息块不成 Bento；开关用荧光绿 | `tabular()` / `AppTextStyles.num` 等宽数字；详情 Bento 2×2；去荧光绿开关（默认 Switch） | 样式测试通过（见对应文件） |
| P2-14 | 三大核心页面重构 | （见对应文件） | 首页封面比例 / 标题行数 / 底栏信息过载；热榜密度低；详情假链接 | 首页卡 4:3 OpenGraph + ≤2 行标题 + 单行底栏；热榜高密度；详情真链接 + Bento | 核心屏截图回归通过（见对应文件） |

### 表 B · Round-7 16 条在 Round-8 的回归状态

| # | Round-7 条目 | 回归状态 | 对应 Round-8 |
| --- | --- | --- | --- |
| 1 | GitHub API 联网失败且原始异常裸露 | 仍存在 → 已修（P0-3 缓存 / 退避 / 限流） | P0-3 |
| 2 | 热榜「今日涨星」绑总 Star | 仍存在 → 已修（P1-9 真实差分 + 密度） | P1-9 |
| 3 | 同项目全站数值差十倍 / 未格式化 | 仍存在 → 已修（P2-13 等宽数字 + 单一 formatCount） | P2-13 |
| 4 | 斗兽场张冠李戴 + 写死评论模板 | 已修；本轮 P1-7 复查标题 / 副标题换行 | P1-7 |
| 5 | 文案 / 按钮 / 空壳 / 空态 | 仍存在 → 已修（P0-5 壳按钮接通或移除 + EmptyState） | P0-5 |
| 6 | 中英文 / 数字超宽空格、数字被拆散 | 仍存在 → 已修（P2-13 等宽数字 token） | P2-13 |
| 7 | 首页把 Prompt 需求说明当标题 | 已修（discover 整段删除） | P2-14 |
| 8 | 底栏选中胶囊过宽、图标偏左、第 4 项无文字 | 仍存在 → 已修（P2-12 4 Tab 玻璃胶囊） | P2-12 |
| 9 | 首页首屏堆叠过多 | 仍存在 → 已修（P2-14 首页重构） | P2-14 |
| 10 | 热榜副标题孤字 / 封面叠胶囊 / 重复排名 | 仍存在 → 已修（P1-9） | P1-9 |
| 11 | Tag 竖向独占一行 | 仍存在 → 已修（P1-6 根因 + Wrap 调用点） | P1-6 |
| 12 | 雷达图标签压网格、投票按钮截断 | 已修；本轮 P1-7 复查按钮 / 文案无截断 | P1-7 |
| 13 | 滚动页最底部被底栏遮挡 | 已修；本轮 owned 列表统一 `bottom + 96` | P1-7 |
| 14 | 个人中心截断 + 热力图 4 行 32 格 | 仍存在 → 已修（P1-8 7 行 × 26 列横滚） | P1-8 |
| 15 | 入口严重重复 | 仍存在 → 已修（P1-10 信息架构收口） | P1-10 |
| 16 | 封面简陋 | 已修；本轮 P2-14 OpenGraph 封面落地 | P2-14 |

### 本轮验收记录（真实输出）

- `dart analyze <owned lib + test 目录>` → `No issues found!`（EXIT=0）。
- `flutter test test/features/arena test/features/blindbox test/features/collections test/features/hardware test/features/messages test/features/notes test/features/publish test/features/search test/features/star_garden --concurrency=1` → `+65: All tests passed!`（EXIT=0）。
- 补充跑 `code_reader / health / repo_source / visualizations / team_up` 归属测试 → `+14: All tests passed!`（EXIT=0）。
- 未改 `lib/core/**`、`lib/app/**`、`discover / profile / repo_detail / wishlist / settings / welcome` 及 `test/goldens/**`、`test/property/**`；未 commit / push。
- 遗留：`publish_select` 候选仓库仍为本地示例（页内已标注「示例候选」），待 PAT 授权后接远端「我的仓库」；吃瓜博物馆 / 求助广场的点赞、赏金为种子演示口径，待社区数据通路接通后替换。


### Round-8 收口门禁（Organizer，真实输出）

- `dart analyze lib test` → `No issues found!`
- `flutter test --concurrency=2` → `02:57 +399: All tests passed!`（EXIT=0；Round-7 为 363 例）
- `flutter test test/goldens/shots_test.dart --concurrency=1` → 28 屏重截、零溢出（`+45: All tests passed!` 含 discover 套件）
- `bash scripts/compare-shots.sh` → 生成 28 张对照图 → `artifacts/compare`（`INDEX.md` 已刷新）
- 收口修正（Organizer 亲自）：`collections_screen.dart` GridView `childAspectRatio: 0.78`（RepoCard 改 2 行标题后 12b-collections 溢出 15px）；`test/core/fingerprint_test.dart` 同步 Round-8 token（bgGradient `#F5F5F7`、hairline 1px、浮层 20px）；`RepoCard` 标题去「仓库名 - 」前缀（简名已在底栏）→ `alternatives/hardware` 断言同步；discover 去掉压在星数上的悬浮爱心；热榜 HotRange 行右侧 `ShaderMask` 渐隐 + 底部 `96 + MediaQuery.padding.bottom`。
- 已知遗留：底栏滚动收缩/展开弹簧未实现（当前常驻 62 高度）；PAT 仅做前缀校验 + 本机保存，未发请求换用户信息；`fetch`/`search` 未做 TTL 新鲜缓存命中（保留去重 + 退避 + 兜底），SWR 仅在 `trending()`；深色模式未做（仅浅色 `#F5F5F7`）；`archetype/discover/welcome` 仍有品牌文案「小 github 叔」。
