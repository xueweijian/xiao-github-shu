# Round-2 契约（Flutter 收尾 / TDD / 性能 / 减半 / 属性测试 / 不变量）

工程：`/home/user/Doubao/chats/38461028241221122/repo/apps/app`。每次 Bash 先 `export PATH=/home/user/sdk/flutter/bin:$PATH`。
import 规范：业务/测试一律 `package:material_ui/material_ui.dart`（`Clipboard/FontLoader` 等用 `package:flutter/services.dart`）。不得新增依赖（`glados ^1.1.7` 已由 Organizer 加到 dev_dependencies，仅属性测试可用）。
**Organizer 正在对 lib/ 做结构精简（去重/合并组件/压缩种子数据），公共 API 契约保持不变**：`AppColors/AppSpacing/AppRadius/AppShadows/AppTextStyles/appText/buildAppTheme`、`models.dart` 所有类与字段、`seed_data.dart` 所有 `seed*` 常量与 `healthReportFor/kDownloadRepo`、`app_state.dart` 的 `AppState/AppController/appStateProvider`、`catalog.dart` 所有 provider 名、`app_shell.dart/repo_widgets.dart/app_bottom_nav.dart` 所有组件名与命名参数、`router.dart` 的所有路径。你写的东西依赖这些名字即可，不要假设文件内部实现不变。

## 分工（单写者）
- Organizer：lib/**（features & core 全部）、pubspec.yaml、docs/06、docs/07、README/AGENTS 局部。
- W1 截图与评审：`test/goldens/**`、`scripts/compare-shots.sh`、`design/REVIEW.md`、`artifacts/compare/**`。
- W2 数据层：`lib/core/api/**`（新目录）、`test/api/**`、`docs/05-data-layer.md`；允许在 `lib/core/providers/catalog.dart` 末尾追加 provider（不要改已有 provider），不得改其他已有文件。
- W4 属性测试与不变量：`test/property/**`、`docs/08-bug-regression-properties.md`、`docs/09-invariants.md`；发现的真 bug 写进报告，不要改 lib。
