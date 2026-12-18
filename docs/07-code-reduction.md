# 07 · 代码减半（Round-2 复核 / Round-3 等价性核对）

> 复核口径：基线 `f60a5b2`（Flutter 重写终态）→ Round-2 终态 `e34768c`。所有行数为 `wc -l` 物理行，不含 `*.g.dart` 生成产物；逐文件数字由 `git show f60a5b2:<file>` 与当前工作区比对得到。
> 结论先行：**行数下降来自等价压缩与删除未调用代码，未发现为凑行数而删功能；28 屏、路由表、公开模型与核心纯函数全部保留。** 存疑处与风格权衡见 §5。

## 1. 总览（git 复核）

| 口径 | 基线 `f60a5b2` | Round-2 终态 | 比例 | 目标 |
|---|---:|---:|---:|---|
| `lib/**/*.dart` 手写行（不含 `*.g.dart`） | **10,239** | **3,897** | **38.1% 保留（删除 61.9%）** | ≤50% ✅ |
| `lib/**/*.dart` 含生成代码 | 10,239 | 4,147 | 40.5% | — |
| `*.g.dart`（build_runner 生成，不计手写） | 0 | 250 | — | — |
| 手写 `.dart` 文件数 | 42 | 48 | +6（净新增 api 层 5 文件 + `ui.dart` 1 文件） | — |

> 说明：旧版本文档写「−63.2%」。严格按 `wc -l` 复核，删除比例为 (10,239−3,897)/10,239 = **61.9%**；38.1% 为保留比例。`docs/06-optimization.md` 沿用了 −63.2% 的工作估计，该数字以 §1 复核口径为准。

## 2. 逐文件对照（git 复核，base → current）

### 2.1 核心数据 / 模型 / 主题 / 工具

| 文件 | 基线 | 终态 | 变化 |
|---|---:|---:|---|
| `core/data/seed_data.dart` | 1190 | 190 | −84.0%（`_repo/_a/_c/_snaps` 构造器折叠 + 紧凑装配） |
| `core/models/models.dart` | 624 | 241 | −61.4%（多行构造折叠；删除未调用的 `Repo.copyWith` / `RepoStats.copyWith`） |
| `app/theme/tokens.dart` | 184 | 76 | −58.7%（颜色 / 间距 / 字号 token 收敛） |
| `core/utils/format.dart` | 59 | 44 | −25.4%（单行表达式折叠） |
| `core/utils/ranking.dart` | 150 | 103 | −31.3%（纯函数紧凑化，行为不变） |

### 2.2 核心组件 / 状态 / 派生

| 文件 | 基线 | 终态 | 变化 |
|---|---:|---:|---|
| `core/widgets/app_shell.dart` | 482 | 174 | −63.9%（`Pill/TagPill/PrimaryButton/SectionHeader` 等收敛，外层壳复用） |
| `core/widgets/repo_widgets.dart` | 350 | 126 | −64.0%（重复卡片条目抽私有小组件） |
| `core/widgets/app_bottom_nav.dart` | 107 | 34 | −68.2%（导航项数据驱动） |
| `core/providers/app_state.dart` | 413 | 196 | −52.5%（状态迁移折叠，写操作方法保留） |
| `core/providers/catalog.dart` | 176 | 78 | −55.7%（派生 provider 收敛） |

### 2.3 API 层（Round-2 净新增，非压缩）

| 文件 | 基线 | 终态 | 备注 |
|---|---:|---:|---|
| `core/api/github_dto.dart` | 0（不存在） | 61 | Round-2 新增 DTO |
| `core/api/bff_mapper.dart` | 0（不存在） | 33 | Round-2 新增纯函数兜底映射 |
| `core/api/repo_repository.dart` | 0（不存在） | 69 | Round-2 新增远端优先 / 种子兜底仓储 |
| `core/api/fake_remote.dart` | 0（不存在） | 36 | Round-2 新增可注入假远端 |
| `core/api/github_api.dart` | 0（不存在） | 15 | Round-2 新增 retrofit 接口 |

> 存疑：旧文档 §2 曾写「API 层紧凑化 github_dto 151→66、bff_mapper 101→36 …」。复核 `f60a5b2` 树中**不存在 `core/api/` 目录**，这 5 个文件是 Round-2 新写实现，不存在「从旧版压缩」的基线；其行数反映新实现规模，等价压缩结论不适用于该层。

## 3. 被删 / 被压缩的内容分类（均为等价变换）

1. **冗余注释与空行**：删除解释显而易见语法的注释、连续空行；未删除承载业务口径 / 合规约束的说明。
2. **多行构造折叠**：模型 / 种子 / 组件构造器从「参数逐行展开」折叠为单行或少行调用；字段、默认值、必填约束不变。
3. **重复样式收敛到 `core/widgets/ui.dart`**：`vgap/hgap/col/row/fill/et/t/card/SubPage/TabPage/ChipRow/hint/stateTag/emojiTile/toast` 等共享工具与小组件上提，页面只保留业务差异；`ui.dart` 为终态新增文件（基线 `core/widgets/` 仅 3 文件）。
4. **续行合并**：对 48 个手写 lib 文件做「行长 ≤200 的续行合并」，只合并非语句边界续行；三引号字符串区域经指纹测试逐值核对（C4 即由指纹测试拦下一处误合并并恢复）。
5. **删除未调用的 `copyWith`**：基线 `models.dart` 中 `Repo.copyWith({RepoStats?, int? likes})` 与 `RepoStats.copyWith({int? stars, int? forks})` 无任何调用方（复核基线 `.copyWith(` 调用均为 `AppState.copyWith` / `TextStyle.copyWith` / `Comment.copyWith` / `PrivateNote.copyWith`，后两者保留），故删除；`Comment.copyWith`、`PrivateNote.copyWith` 仍被 `app_state.dart` 使用，保留。
6. **页面组并行减半**：P1/P2/P3/P4 四组页面在目录结构与用例数不变的前提下压缩样板；28 个 `*_screen.dart` 文件基线与终态一一对应（见 §4.2）。

## 4. 等价性核对（功能点未丢失）

### 4.1 公开模型 / 枚举保留

终态 `models.dart` 保留：枚举 `RepoCategory / FeedTab / HotRange / DeployLevel / HealthLevel`；值对象 `Author / RepoStats / LanguageSlice / StarSnapshot / Repo / Comment / PrivateNote / FollowedBlogger / AwesomeCollection / AlternativeMapping / ArenaBattle / WishItem / TeamUpPost / ActivityMessage / HardwareScene / HealthReport / RankedRepo`。删除项仅限 §3.5 两个未调用 `copyWith`。

### 4.2 页面与路由

- **28 屏全部保留**：`comm` 比对基线与终态 `lib/features/**/presentation/*_screen.dart`，无删除、无新增（28 ↔ 28）。
- **路由表**：`lib/app/router.dart` 文本引用全部 **28 个页面类**（`router_coverage_property_test.dart` 穷举校验）；声明 18 个 `GoRoute`（含 `StatefulShellBranch` 与嵌套子路由：repo 下 source/code/health/download、publish 下 ai/select、notes 下 editor 等），覆盖 28 屏。
- **widget 测试**：`test/features/**` 每页均有对应 widget 测试；`test/goldens/shots_test.dart` 28 屏截图 + `overflowErrors` 为空回归断言。

### 4.3 行为守护证据

- **种子 / 主题指纹**：`test/core/fingerprint_test.dart` 把全部种子数据 + token 序列化为确定性 JSON，与 `seed_fingerprint.golden.json` 逐值比对通过（C2 修复后重生成一次）。
- **属性测试**：`test/property/**` **67 例**（19 个 glados fuzz ×100 次，seed 42）覆盖 ranking / format / snapshots / collection / RepoCard 布局 / workflow YAML / 状态机 / 枚举全覆盖 / 仓储兜底，全部通过。
- **数据层单测**：`test/api/**` 覆盖 DTO 映射、provider 链路、远端成功 / 异常 / 空 / 未找到 / 兜底长度与不抛；`test/core/**` 覆盖纯函数与种子指纹。
- **静态检查**：`dart analyze lib test` 0 issue；`flutter analyze test/property` 0 issue。

### 4.4 未做的等价性证明

- 未做「逐函数语义等价」的形式化证明（无属性 / 定理证明覆盖任意输入）；等价性由指纹守护 + 纯函数属性测试 + widget / 截图回归共同支撑。
- API 层为新写代码，其正确性由 `test/api/**` 单测与仓储兜底属性测试支撑，不参与「基线压缩等价」论证。

## 5. 存疑处与风格权衡

1. **长行风格**：终态有 **108 行物理长度 >200 字符**（`wc -L` 口径，不含 `*.g.dart`）。这是为压行数采取的统一风格：单行多参数构造、单行链式调用；未做混淆式压缩（无改语义、未改可读标识符）。代价是部分文件 diff 可读性下降；若团队偏好 ≤120 字符行宽，可在不改变行为的前提下重新折行，会回升部分物理行数。
2. **未做单文件 50% 强制**：部分文件（如 `app_shell` 174 行、`app_state` 196 行）按总量达标，未逐文件卡 50% 红线。
3. **旧文档中间数字与终态 wc 不符**：§2 表为 git 复核终值；旧版 §2 引用的中间估值（如 catalog 236→72、app_bottom_nav 107→58、app_state 413→208、tokens 184→89、ranking 150→109、repo_widgets 350→168、app_shell 482→276/~200）为过程估计，与终态 `wc -l` 存在出入，以本表为准。
4. **API 层口径**：见 §2.3 存疑——该层是净新增，不计入压缩等价收益。
5. **行数指标局限**：`wc -l` 只计物理行，不衡量圈复杂度 / 注释密度 / 可维护性；行数下降是目标之一，不单独作为质量结论。

## 6. 复跑核对

```bash
cd /home/user/Doubao/chats/38461028241221122/repo/apps/app
export PATH=/home/user/sdk/flutter/bin:$PATH
find lib -name '*.dart' ! -name '*.g.dart' | xargs wc -l | tail -1   # 期望 3,897
flutter test test/property --concurrency=1                          # 期望 67 passed
flutter analyze test/property                                        # 期望 No issues found
```


## 5. Round-3 行数复核

- Round-2 终态 `e34768c`：`lib/` 手写 3,897 行（38.1%）。
- Round-3 新增功能（数据层接页面 + 来源 chip/重试、P2 补齐、emoji 字体 fallback 常量）后：`lib/` 手写 **4,169 行 = 基线的 40.7%**（仍 ≤50%）；若仅计 Round-2 等价压缩则为 38.1%。
