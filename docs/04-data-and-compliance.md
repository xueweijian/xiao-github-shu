# 04 · 数据现实约束与合规

本文件记录**会直接改变产品可行性**的外部约束。写代码前必须先读。

## 1. GitHub API 限流

| 类型 | 额度 |
|---|---|
| 匿名请求 | 60 次 / 小时 / IP |
| 认证请求（PAT / OAuth / GitHub App） | 5000 次 / 小时（GitHub App 最高 15000） |
| Actions 内 `GITHUB_TOKEN` | 1000 次 / 小时 / 仓库 |
| Search API | 独立限流（匿名 10 次/分，认证 30 次/分） |
| 二级限流 | 并发与点数限制，可随时调整且不可查询 |

参考：<https://docs.github.com/en/rest/rate-limit>、<https://learn.microsoft.com/en-us/microsoft-cloud/dev/dev-proxy/concepts/github-api-rate-limit-exceeded>

**结论**：客户端直连不可行（60 次/小时刷两屏就挂），必须服务端聚合 + 缓存。

## 2. 没有官方 Trending API

GitHub **从未**提供官方 Trending API；`github.com/trending` 只是 HTML 页面，市面上所有「Trending API」要么是抓网页，要么是用 Search API 近似（实测与真实榜单重合度极低）。

参考：<https://www.autonoly.com/blog/scrape-github-trending-repos>、<https://dev.to/ondutylabs/theres-no-github-trending-api-so-we-tested-3-free-alternatives-5402>

**结论**：

- 抓 `github.com/trending` 页面属于网页抓取，受 ToS 约束（仅限研究 / 存档用途，且须遵守隐私声明），**不建议作为生产数据源**。
- 我们的 1/3/7 天涨星榜**必须自建**：自己存每日 Star 快照算增量。这是护城河，也是唯一合规路径。
- 补充数据源可用 GH Archive（公开事件数据集）做交叉验证。

## 3. ⚠️ 2026-06 起 stargazers / watchers 访问收紧

GitHub 于 2026-06-30 宣布：星标者列表（`/repos/{owner}/{repo}/stargazers`）、关注者列表（`/subscribers`）将**仅限仓库管理员与协作者访问**；用户被 watch 的仓库列表接口进入弃用期（返回空）。原因是这些公开列表被滥用于收集用户数据做垃圾信息。

参考：<https://github.blog/changelog/2026-06-30-upcoming-access-restrictions-to-public-api-endpoints-and-ui-views/>

**直接受影响的创意：**

| 创意 | 原方案 | 现状 |
|---|---|---|
| Star 含金量鉴定（水军照妖镜） | 抽样星标用户账号注册时长与活跃度 | ❌ 原料不可得 → 降级为「涨星曲线异常检测」（只用自有每日 Star 总数） |
| 魔改分支寻宝 | 依赖 fork / star 用户数据交叉 | ⚠️ 改为只用 fork 列表与提交时间 |

**启示**：产品设计必须建立在「仓库级公开聚合数据 + 用户主动授权数据 + 自有 UGC」之上，不要依赖用户明细。

## 4. 服务条款与隐私

GitHub ToS 要点（<https://docs.github.com/en/site-policy/github-terms/github-terms-of-service>）：

- 网页抓取仅限研究与存档用途，禁止用于垃圾信息或出售用户个人信息；通过官方 API 收集数据受 API Terms 约束。
- 收集到的用户个人信息只能用于用户授权的用途，需妥善保管并及时响应删除请求。
- OAuth Token 需最小 scope；泄露即等于用户权限泄露。

**我们的合规清单：**

- [ ] OAuth scope 最小化（加星只需公开仓库相关权限，不申请私有仓库读权限）
- [ ] 用户 Token 加密存储，支持随时解绑与删除
- [ ] 用户数据删除请求通道（账号注销、笔记/评论删除）
- [ ] AI 生成的中文简介标注「AI 生成」，提供纠错入口
- [ ] UGC（评论、标签、许愿）需有举报 + 审核机制
- [ ] 不抓取、不存储 GitHub 用户明细（头像 / 昵称仅在用户主动授权或作为仓库属主公开信息时展示）
- [ ] 仓库封面图注意版权：优先使用仓库自带素材，代理缓存设置合理 TTL

## 5. 国内合规与网络

- Cloudflare Pages / Workers 在中国大陆访问不稳定；面向国内用户需评估国内 CDN + ICP 备案（决策 D4）。
- README 效果图多来自 `raw.githubusercontent.com`，国内常裂图 → 必须走自有代理与缓存。
- 若涉及 UGC 社区功能，需关注内容合规与未成年人保护相关要求。

## 6. 其他风险

| 风险 | 说明 | 对策 |
|---|---|---|
| AI 文案幻觉 | 中文简介可能编造功能 | 只喂 README + 元数据；标注来源；用户纠错；抽检 |
| 榜单被刷 | 刷星会污染热榜 | 涨星曲线异常检测 + 人工巡检 + 榜单加权因子 |
| 冷启动空窗 | 初期内容少 | 定时任务每日产出，先做「有东西可刷」 |
| 版权 | 封面图、logo、他人原型 | 原创视觉资产；图片代理仅作缓存 |
