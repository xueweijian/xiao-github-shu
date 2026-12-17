# AGENTS.md — 协作与工程铁律

本文件是本仓库所有人类与 AI 协作者的**长期约束**，优先级高于任何单次任务说明。

## 0. 项目事实

- 仓库：<https://github.com/xueweijian/xiao-github-shu>（公开）
- 形态：把 GitHub 做成小红书形态——先看效果，再逛源码；一套代码双端（H5 + Android）
- 方案文档：`docs/01–05`；设计资产：`design/`（原图 + 页面说明 + 组件 + token + 还原优先级）

## 1. 默认技术栈（可逆，变更需在 PR 中说明理由）

**App 性能优先：Expo / React Native 一套代码双端。**

- 框架：Expo SDK（最新版）+ Expo Router（文件路由，Web 端自动映射 URL）+ react-native-web 输出 H5
- 渲染：Android 端为 React Native 原生控件渲染（**不是 WebView**，不使用 Capacitor）
- 语言与样式：TypeScript；NativeWind（Tailwind）或 Tamagui，保证同一套样式跨端
- 性能：长列表用 @shopify/flash-list，图片用 expo-image；注意 H5 首屏体积
- 包管理：pnpm；Node 22
- 仓库名暂不改（`xiao-github-shu`）

> 历史记录：曾评估 Web-first + Capacitor（WebView），因 App 性能要求改为 RN；如需回退需在 PR 中给出数据。

## 2. CI/CD 必须用 GitHub Actions

- 公开仓库标准 runner 免费且不限分钟数，所有构建 / 测试 / 发布都在 Actions 完成
- 流水线：`ci.yml`（PR 门禁）、`deploy-web.yml`（H5 发布）、`release-android.yml`（tag 出 APK/AAB）、`sync-repos.yml`（定时数据任务）
- Android 构建走 `npx expo prebuild --platform android` + `./gradlew assembleRelease`，**不使用付费 EAS Build**；Keystore 只放 Secrets
- H5 走 `npx expo export -p web`（static）部署
- 密钥只放 GitHub Secrets，绝不入库
- 构建产物缺失必须失败（`if-no-files-found: error`），不允许静默通过

## 3. 测试是硬要求

- 单元 / 组件测试：jest-expo + @testing-library/react-native
- 端到端：Playwright（Web 端关键路径：发现流 → 详情 → 登录 → 发布）；Android 端可用 Maestro（可选）
- PR 门禁：typecheck + lint + 测试 + 构建冒烟全部通过才可合并
- 关键逻辑（排序、涨星计算、格式化）必须有测试覆盖

## 4. 视觉验收必须截图比对

- 设计图是唯一视觉事实来源：`design/originals/`
- 每个页面完成后，在移动端视口（如 390×844）截图，**逐页与设计图并排比对**
- 比对结果写入 PR 描述：一致 / 差异项 / 差异原因
- 未截图比对的页面不算完成

## 5. 禁止重复造轮子

- 动手前先检索是否已有成熟开源方案（路由、状态、请求、虚拟列表、动效、表单、图标、测试、截图对比等）
- 优先选用维护活跃、类型完善、文档齐全的库；避免自己实现通用基础设施
- 参考顶级开源项目的做法（目录结构、配置、测试策略、CI 写法），在本项目语境下做适配
- 目标不是「能跑」，而是**可维护、性能好、体验优于同类**，写出远超常规水准的代码

## 6. 外部平台硬约束（不得违反）

- GitHub **没有**官方 Trending API；热榜必须自建每日 Star 快照（见 `docs/04`）
- 2026-06 起 `stargazers` / `subscribers` 列表访问受限，**禁止**任何抓取用户明细的方案
- 匿名 API 限额 60 次/小时/IP；客户端不得直连 GitHub API
- OAuth 换 token 必须在服务端；scope 最小化；用户可随时解绑与删除数据

## 7. 协作方式

- **单写者**：只有编排者向 `main` 推送；并行工作在独立分支 / PR
- 子任务按**文件所有权**切分，避免同文件并发修改
- 每个 PR 必须写清：改了什么、为什么、怎么验证（含截图）
- 破坏性操作（删库、改公开设置、force push）必须先确认

## 8. 完成定义（DoD）

一个功能只有同时满足以下条件才算完成：

1. 代码通过 typecheck / lint / 测试
2. Actions 流水线全绿
3. 有截图与设计图比对结论
4. 文档同步更新（`docs/` 或 `design/`）
