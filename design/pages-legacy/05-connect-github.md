# 05 · 连接 GitHub

路由：`app/connect-github.tsx`　数据：`api.connectGithub()`（真实环境由 BFF 中转 OAuth）

## 结构

1. 粉彩渐变背景（品牌柔色，四角渐变）
2. 左上圆形返回按钮（白底）
3. 品牌区：原创标识 + 「小github叔」
4. 副标题「连接你的 GitHub 账号」
5. 大号 GitHub 标志（黑色圆形）
6. 说明文案：「关联后，你可以同步你的 GitHub 收藏、定制专属频道，发现更多优质开源项目。」
7. 黑色胶囊按钮「重新发起授权」（GitHub 图标 + 白字加粗）
8. 脚注：「请切回浏览器完成 GitHub 登录，授权后会返回小github叔。」

## 约束

- `client_secret` 绝不入客户端；换 token 必须在服务端（AGENTS.md 第 6 条）
- scope 最小化；用户可随时解绑与删除数据
- Android 通过 Deep Link `xgs://auth/callback` 跳回 App
