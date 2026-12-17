# 27 · 欢迎首屏 ｜ 28 · GitHub 授权登录

> 来源海报：`design/originals/gituncle-2026/15-welcome-auth.webp`（左屏 / 右屏）
> 海报标题：欢迎首屏与 GitHub 授权登录 —— 首屏引导极客启航 · 原生 GitHub 安全授权认证流程

---

## 屏 27 · 欢迎首屏（品牌 + 价值主张 + 登录按钮）

- **屏幕名**：欢迎首屏 · 品牌引导与登录入口
- **Flutter 路由**：`/welcome`
- **页面类**：`WelcomeScreen`（`apps/app/lib/features/welcome/presentation/welcome_screen.dart`）
- **层级**：根路由页面（未登录 / 首次进入展示）。

### 目标用户场景

首次打开 App 的新用户：品牌吉祥物 + 一句话价值主张 + 三个卖点，选择连接 GitHub 登录，或不登录随便逛逛浏览发现流。

### 布局结构（从上到下）

1. **跳过**：右上角「跳过」胶囊。
2. **吉祥物插画**：戴眼镜的黑猫吉祥物 + 代码 / 星星 / 爱心装饰。
3. **品牌名**：小github叔 / GitUncle。
4. **价值主张**：「先看效果，再逛源码」+ 副标题「中国首家小红书形态开源发现社区」。
5. **卖点胶囊**：趣味种草 / 涨星热榜 / 水军鉴定。
6. **主 CTA**：「🔗 连接 GitHub 账号登录」深色大钮；下方「无需登录即可浏览 · 登录后可同步 Star 与发布项目」。
7. **次入口**：「随便逛逛 ›」文字钮。
8. **协议行**：登录即代表同意《用户服务协议》与《隐私政策》。

### 关键组件与状态

- **首屏态**：`AppState.onboardingSeen`；已看过首屏再进入可直达 `/discover`。
- **登录引导**：CTA 未连接时跳 `/auth/github`（屏 28）；已连接直接进主页。
- **协议链接**：《用户服务协议》《隐私政策》为预留页面（`url_launcher` / 站内页）。
- **空态 / 加载态**：无；按钮在登录请求中 `loading`。

### 交互与路由

- 连接 GitHub → `/auth/github`（屏 28）。
- 随便逛逛 / 跳过 → `markOnboardingSeen()` 后 `context.go('/discover')`。

### 种子数据来源

- 状态：`appStateProvider.onboardingSeen / githubConnected`；写操作 `markOnboardingSeen / connectGithub`。
- 品牌文案为静态展示；吉祥物与 logo 为设计稿示意，正式上线前需确认原创可用（见 `design/README.md` 已知限制）。

### 验收要点

- 未登录可浏览；登录入口与「随便逛逛」两条路径都可达发现流。
- 协议行可见；首屏只展示一次（`onboardingSeen` 持久化）。
- 吉祥物 / 品牌色与整体 token 一致，不使用早期「小Git书」品牌资产。

---

## 屏 28 · GitHub 授权登录（极简、原生安全授权）

- **屏幕名**：GitHub 授权 · OAuth 同意页
- **Flutter 路由**：`/auth/github`
- **页面类**：`OAuthConsentScreen`（`apps/app/lib/features/welcome/presentation/oauth_consent_screen.dart`）
- **层级**：根路由页面（OAuth 中转演示）。

### 目标用户场景

登录前的授权确认：向用户透明展示将连接的账号与授权范围，明确不获取私有仓库权限或写操作；确认后完成登录，取消则返回。

### 布局结构（从上到下）

1. **顶栏**：关闭钮（×）+ 标题「GitHub 授权」+ 锁形安全钮。
2. **申请连接卡**：GitHub 头像 ↔ 本产品吉祥物头像 +「小github叔 申请授权连接」+「由 GitHub 官方 OAuth 安全认证」。
3. **账号卡**：「将连接您的 GitHub 账号」+ `@geek_user`。
4. **授权内容清单**（承诺：不越权、不篡改）：
   - ✓ 读取公开个人资料（获取头像、昵称）；
   - ✓ 同步 Star 与收藏（实现一键给原仓库加星）；
   - ✓ 读取您的开源仓库列表（仅用于自愿分享发布）；
   - ✗ 绝不获取任何私有仓库权限或写操作。
5. **安全说明**：采用 GitHub 官方 Standard OAuth 2.0 协议，密码由 GitHub 处理，小github叔无法获取您的密码。
6. **主 CTA**：绿色「✓ 确认授权并登录」；下方「取消」文字钮；底部「GitHub Certified OAuth App」锁标。

### 关键组件与状态

- **授权范围态**：清单勾选为固定最小 scope 演示；私有 / 写操作项以红色 ✗ 明确排除。
- **登录态**：确认 → `connectGithub(login)` 置 `githubConnected = true`、写入 `userLogin / userName` 与 `onboardingSeen`；取消 → 回 `/welcome` 或上一页。
- **错误态**：授权失败（演示态预留）展示错误提示与重试；不保留半授权状态。
- **加载态**：确认钮在请求中 `loading`。

### 交互与路由

- 确认授权 → 演示态直接 `connectGithub`（真实环境由 BFF 中转 OAuth 换 token，Secret 不出服务端）→ `/discover` 或 `/me`。
- 取消 / 关闭 → 不写授权态，返回上一页。

### 种子数据来源

- 状态：`appStateProvider.githubConnected / userLogin / userName`；写操作 `connectGithub / disconnectGithub`。
- 账号 `@geek_user` 为演示登录名；真实 OAuth 流程与边界见 `docs/02-architecture.md` 与 `docs/04-data-and-compliance.md`。

### 验收要点

- 授权清单三条允许范围 + 一条禁止范围完整可见，禁止项红色 ✗。
- 页面不出现任何 Secret / Client Secret 字样输入；密码字段不落地客户端。
- 取消后未连接状态不被写入；确认后主页展示已连接账号。
