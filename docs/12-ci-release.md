# 12 · CI / Deploy / Release 链路与远端失败盘点

> 范围：`.github/workflows/**`、Android 签名配置、`scripts/verify-workflows.sh`、workflow 属性测试。
> 测试失败根因（`lib/` / 全量 `test/`）由其他任务处理，本文件不改业务代码。
> 本机环境：2 vCPU / 4GB，**无 Android SDK**（`ANDROID_HOME` 未设）；Flutter 3.50.3 / Dart 3.14.3。
> Action 版本核实日期：**2026-12-18**（来源：各 action 仓库 `tags.atom` + `action.yml` 的 `runs.using`）。

## 1. Workflow 清单

| 文件 | 触发 | Job / 步骤 | 职责 |
|---|---|---|---|
| `ci.yml` | push / PR 到 `main`、手动 | `analyze-and-test`：Pub get → Analyze（零问题门禁）→ Test（coverage + `--concurrency=2` + expanded reporter）→ 失败摘要 → 日志/覆盖率归档；`build-web`：wasm 优先，失败回退 canvaskit；`build-android`：APK 冒烟构建 | 门禁 + 产物冒烟 |
| `deploy-web.yml` | push 到 `main`（路径 `apps/app/**`、本 workflow）、手动 | `build`：Pub get → wasm → 回退 canvaskit → 404 兜底 → 产物校验 → configure-pages → upload-pages-artifact；`deploy`：deploy-pages | 部署 GitHub Pages |
| `release-android.yml` | tag `v*`、手动 | `release`：checkout → JDK 17 → keystore 解码（有/无 secrets 两分支）→ Pub get → Analyze gate → Test gate → 构建 release APK → 整理产物 + `dist/SIGNING.txt` → 发 GitHub Release → 归档 workflow 产物 | 签名打包并发 Release |
| `sync-repos.yml` | 每周一 09:00（UTC+8）、手动 | `sync`：checkout → `dart run tool/sync_repos.dart` → 开 PR（分支 `bot/sync-repos`） | 每周 Star 快照 |

## 2. 远端失败点盘点（公开 Annotations，未登录可见）

仓库：`github.com/xueweijian/xiao-github-shu`。日志正文需登录，以下为 run 页面 Annotations 面板可见文本。

### 2.1 CI（`ci.yml`）

| Run | Commit | 时长 | 结论 |
|---|---|---|---|
| [#9](https://github.com/xueweijian/xiao-github-shu/actions/runs/50211465533) | `9cd4618` | 3m 5s | **FAILURE** |
| [#8](https://github.com/xueweijian/xiao-github-shu/actions/runs/50211413783) | — | 28s | CANCELLED（并发取消） |
| [#7](https://github.com/xueweijian/xiao-github-shu/actions/runs/50211081933) | bootstrap 提交 | 2m 54s | CANCELLED（并发取消） |
| [#6](https://github.com/xueweijian/xiao-github-shu/actions/runs/50180097594) | YAML 修复提交 | 8m 7s | SUCCESS |
| #5 / #4 / #3 / #2 / #1 | bootstrap 期间 | 9–26s | CANCELLED（并发取消，非真实失败） |

**Run #9，Job `Analyze + Test` 的可见 annotation：**

1. `Process completed with exit code 1.`
2. `214 tests passed, 4 failed.`
3. Node 20 弃用告警：
   > `Node.js 20 is deprecated. The following actions target Node.js 20 but are being forced to run on Node.js 24: actions/checkout@v4, actions/upload-artifact@v4. For more information see: https://github.blog/changelog/2025-09-19-deprecation-of-node-20-on-github-actions-runners/`

- `Build Web` / `Build Android` 两个 job 因 `needs: analyze-and-test` 未通过而 **skipped**，无独立失败 annotation。
- 4 个失败用例的根因归属业务测试 / 实现，不在本任务范围内；本任务只补失败可观测性（摘要 + 日志归档），**没有删测试、没有加 skip**。

### 2.2 Deploy Web（`deploy-web.yml`）

| Run | 时长 | 结论 |
|---|---|---|
| [#1](https://github.com/xueweijian/xiao-github-shu/actions/runs/50179653317) | 1m 51s | **FAILURE** |

**Job `build` 的可见 annotation：**

1. `HttpError: Not Found - https://docs.github.com/rest/pages/pages#get-a-apiname-pages-site`
2. `Get Pages site failed. Please verify that the repository has Pages enabled and configured to build using GitHub Actions, or consider exploring the enablement parameter for this action. Error: Not Found - https://docs.github.com/rest/pages/pages#get-a-apiname-pages-site`
3. Node 20 弃用告警：`actions/checkout@v4, actions/configure-pages@v5` 被强制切到 Node 24。

- 判定：**唯一阻塞点是仓库 Pages Source 未设为 GitHub Actions**（Settings → Pages）；`deploy` job 未到达。除该配置项外，build 步骤本身无其他可见失败。
- 该设置只能在仓库网页端手动开启，Actions 无法替仓库修改。

### 2.3 Release Android（`release-android.yml`）

| Run | 结论 | Annotation |
|---|---|---|
| [#1](https://github.com/xueweijian/xiao-github-shu/actions/runs/50179678944) | **FAILURE** | `Invalid workflow file: .github/workflows/release-android.yml#L31` / `You have an error in your yaml syntax on line 31` |
| [#2](https://github.com/xueweijian/xiao-github-shu/actions/runs/50179706536) | **FAILURE** | 同上（L31 YAML 语法错误） |
| [#3](https://github.com/xueweijian/xiao-github-shu/actions/runs/50179728603) | **FAILURE** | 同上（L31 YAML 语法错误） |

- 历史根因：步骤 `name` 里含未加引号的冒号串（`secrets: ...`），PyYAML 报 `mapping values are not allowed here`。Round-2（缺陷 C1）已把步骤名整体加双引号；当前 HEAD 文件可正常 `yaml.safe_load`。
- 三次失败均发生在 **workflow 解析阶段**，未进入构建；签名链路在本机按两条分支做了 shell 逻辑演练（见 §4），真实 APK 打包未在本机验证（无 Android SDK）。

### 2.4 Sync Repos（`sync-repos.yml`）

- 历史运行 **0 次**（定时任务，尚未到触发周期）。
- 已核对：仍引用存在的 `apps/app/tool/sync_repos.dart` 与产物 `apps/app/assets/data/trending.json`；未引用已删除的 bootstrap-import workflow 或旧分支。

## 3. 稳健化改动逐条

### 3.1 `ci.yml`

| # | 改动 | 状态 |
|---|---|---|
| 1 | `actions/checkout@v4 → v7`、`actions/upload-artifact@v4 → v7`、`actions/setup-java@v4 → v6`（均 node24） | 已修；action 存在性与运行时已核实（§6） |
| 2 | 测试步骤显式 `--concurrency=2` + `timeout-minutes: 20`，适配标准 2 vCPU runner | 已修；runner 上并发表现未验证 |
| 3 | 测试输出 `--reporter expanded 2>&1 \| tee /tmp/flutter-test.log`；runner 默认 `bash -eo pipefail`，管道失败码透传 | 已修；日志文件在 CI 落盘，本机仅静态校验命令存在 |
| 4 | 新增 `if: failure()` 摘要步骤：从日志抽取 `Failing tests:` 段与 `[E]` 行，写入 `$GITHUB_STEP_SUMMARY`（公开可见）；analyze 失败同理写摘要 | 已修；摘要排版在真实失败时的展示未验证 |
| 5 | 新增 `if: always()` 上传 `flutter-test-log`（retention 7 天）；覆盖率产物归档 | 已修 |
| 6 | analyze/test job 安装 `fonts-noto-cjk` + `fonts-noto-color-emoji`，避免 CJK / emoji 在 golden 截图里静默退化 tofu；代码侧字体路径修复由后续任务负责 | 已修；runner 字体效果未验证 |
| 7 | 顶层 `permissions: contents: read`（最小权限）；Flutter 锁定 `3.50.3` stable，注释标明本地参考 revision `493b58a7f9` | 已修 |
| 8 | 保留 zero-issue analyze 门禁；**未删除任何测试、未加 skip** | 已修 |

### 3.2 `deploy-web.yml`

| # | 改动 | 状态 |
|---|---|---|
| 1 | base href 与产物目录提为显式变量：`BASE_HREF: /xiao-github-shu/`、`WEB_DIST: build/web` | 已修 |
| 2 | 保留 wasm → canvaskit 回退；保留 SPA 404 兜底（`cp index.html 404.html`） | 已修 |
| 3 | 新增产物校验步骤：`test -f index.html` + `grep -q "base href" index.html` + `test -f 404.html`，任一缺失即失败 | 已修；本机因 `lib/` 编译失败未跑到产物（§4.2） |
| 4 | `configure-pages@v5 → v6`（node24）、`deploy-pages@v4 → v5`（node24）、`checkout@v7`；`upload-pages-artifact@v3` 为 composite action，无 node 运行时，保持 | 已修；版本已核实 |
| 5 | workflow 顶部注释写明：首次启用须在 Settings → Pages 把 Source 选为 GitHub Actions；Actions 不能替仓库改该设置 | 已修 |

### 3.3 `release-android.yml`

| # | 历史可疑点 | 处理 | 状态 |
|---|---|---|---|
| 1 | YAML 引号（L31 冒号串） | 步骤名整体双引号；当前文件通过 `yaml.safe_load` | 已修（Round-2 C1，本次复核） |
| 2 | Node 20 弃用 action | `checkout@v7`、`setup-java@v6`、`upload-artifact@v7`、`softprops/action-gh-release@v3`（均 node24） | 已修；版本已核实 |
| 3 | 缺 keystore 时 gradle 找不到 `key.properties` | 无 secrets 分支**不写** `key.properties`；`android/app/build.gradle.kts` 检测到文件缺失时自动回退 debug 签名；`storeFile=upload-keystore.jks` 与 app 模块目录解析对齐 | 已修；本机无 Android SDK，**APK 打包未验证** |
| 4 | 签名方式不可见 | 新增 `signing_mode` job 输出；整理产物步骤生成 `dist/SIGNING.txt`：release 分支写 `release-signed`，debug 分支写 `debug-signed, NOT for store distribution (smoke build only)`；Release notes 按分支标注 | 已修；Release 文案在真实 tag 发布时未验证 |
| 5 | 门禁步骤可读性 | 拆为 `Analyze gate`（timeout 10min）与 `Test gate`（timeout 20min，`--concurrency=2`） | 已修 |
| 6 | Release 发布权限 | `permissions: contents: write` 保留；Release 附带 APK + `SIGNING.txt` | 已修；发版流程未在本机验证 |

### 3.4 `sync-repos.yml`

- 仅检查：未引用已删 workflow / 旧分支；`checkout@v4 → v7`；`create-pull-request@v7` 保持（node24）。
- 未改动同步脚本逻辑。

## 4. 本机验证结果

### 4.1 已通过（真实输出）

**YAML 解析：**

```text
$ python3 -c "import yaml,glob;[yaml.safe_load(open(f)) for f in glob.glob('.github/workflows/*.yml')]"
（无异常，exit 0）
```

**`bash scripts/verify-workflows.sh`：**

```text
✅ 4 条 workflow 文件齐全
✅ YAML 解析与结构断言全部通过
✅ 分支 A（有 secrets）：jks + key.properties 生成，release 签名链路就绪
✅ 分支 B（无 secrets）：回退 debug 签名，SIGNING.txt 写明不可上架
🎉 verify-workflows.sh 全部通过（exit 0）
```

**`flutter test test/property/workflow_yaml_property_test.dart --concurrency=1`：**

```text
00:00 +0: 工作流文件齐全且含 name: / on: / jobs: 结构键
00:00 +1: 每个工作流 YAML 都可被 yaml.safe_load 解析（含 release-android.yml）
00:00 +2: 4 条 workflow 清单与必需 job/step/签名兜底断言齐全
00:00 +3: workflow 不残留 Node 20 时代的 checkout/upload-artifact v4
00:01 +4: All tests passed!
```

**`dart analyze test/property/workflow_yaml_property_test.dart`：**

```text
No issues found!
```

### 4.2 Web 构建（本机未完成，阻塞于 `lib/` 编译错误）

命令（并发 1）：

```bash
cd apps/app
flutter build web --release --wasm --base-href /xiao-github-shu/
```

真实结果：**EXIT=1，墙钟 25s**，未产出 `index.html` / `404.html`。编译器报错（归属 `lib/`，不在本任务修改范围）：

```text
lib/core/ai/providers.dart:110:31: Error: Too few positional arguments: 1 required, 0 given.
lib/core/ai/openai_image_provider.dart:52:50: Error: The getter 'AiResultSource' isn't defined for the type 'OpenAiImageProvider'.
lib/core/ai/pollinations_provider.dart:57:47: Error: The getter 'AiResultSource' isn't defined for the type 'PollinationsImageProvider'.
Target dart2wasm failed: Error: Failed to compile application for the Web.
Target dart2js failed: Error: Failed to compile application for the Web.
```

- 完整日志归档：`artifacts/ci-release/web-build-local.log`。
- **未在本机验证**：`index.html` 的 base href 值、`404.html` 生成、产物体积。workflow 内的产物校验步骤已就位（§3.2 #3），待 `lib/` 编译问题修复后在 CI / 本机复跑。
- 回退路径：wasm 失败会自动退到 canvaskit（`flutter build web --release`）；本次 dart2js 同样因上述源码错误失败，非渲染器问题。

### 4.3 APK（本机无 Android SDK，未验证）

- 本机 `ANDROID_HOME` 未设、无 Android SDK，**未执行 `flutter build apk`**，也未在本机产出 APK。
- CI 产出的 APK 在对应 Actions run 的 **Artifacts** 里（`app-release-apk` / `gituncle-release-apk`）；匿名下载通常不可行，需登录 GitHub 账号后在 run 页面下载。
- 无 keystore secrets 时，release-android 产出 **debug 签名** APK，`dist/SIGNING.txt` 明确标注 `debug-signed, NOT for store distribution`，Release notes 同步标注；**不可上架应用商店**。
- 本地补装 SDK 备选步骤（供后续在本机验证）：
  1. 安装 JDK 17 与 Android cmdline-tools，设置 `ANDROID_HOME` 与 `PATH`；
  2. `flutter doctor --android-licenses` 接受许可；
  3. 无密钥时直接 `flutter build apk --release`（回退 debug 签名）；有密钥时按 `android/key.properties` 模板配置；
  4. 产物路径：`apps/app/build/app/outputs/flutter-apk/app-release.apk`。

## 5. 需要用户 / 发布流程手动完成的事

1. **Pages Source**：仓库 Settings → Pages → Source 选 **GitHub Actions**（否则 `deploy-web.yml` 仍报 §2.2 的 Not Found）。
2. **Android 签名 Secrets**（仅正式上架需要；不配则出 debug 签名冒烟包）：
   - `ANDROID_KEYSTORE_BASE64`（upload keystore 的 base64）
   - `ANDROID_KEY_ALIAS`
   - `ANDROID_KEY_PASSWORD`
   - `ANDROID_STORE_PASSWORD`
3. **发版**：打 `v*` tag 触发 `release-android.yml`；Release 自动生成 notes 并附 APK + `SIGNING.txt`。
4. **数据快照**：`sync-repos.yml` 每周一自动跑；也可手动 `workflow_dispatch`。

## 6. Action 版本核实表（2026-12-18）

| Action | 旧版本（Node 20 告警） | 现版本 | 现版本运行时 | 核实说明 |
|---|---|---|---|---|
| `actions/checkout` | v4 | **v7** | node24 | tags.atom 存在 v3–v7；v7 `action.yml` = node24 |
| `actions/upload-artifact` | v4 | **v7** | node24 | v5 仍为 node20；v6/v7 为 node24，取最新 v7 |
| `actions/setup-java` | v4 | **v6** | node24 | **v5 标签不存在**；可用 major 为 v3 / v4 / v6，取 v6 |
| `actions/configure-pages` | v5 | **v6** | node24 | v3–v6；v6 `action.yml` = node24 |
| `actions/deploy-pages` | v4 | **v5** | node24 | v3–v5；v5 `action.yml` = node24 |
| `actions/upload-pages-artifact` | v3 | v3（保持） | composite | composite action 无独立 node 运行时，不受 Node 20 弃用影响 |
| `softprops/action-gh-release` | v2 | **v3** | node24 | v3 `action.yml` = node24 |
| `peter-evans/create-pull-request` | v7 | v7（保持） | node24 | main 分支 = node24 |
| `subosito/flutter-action` | v2 | v2（保持） | composite | action.yaml = composite，无独立 node 运行时 |

## 7. 未验证项汇总

- CI 在真实 runner 上的 analyze / test / web / android 全流程（本机资源与 SDK 受限）。
- Web 产物的 base href、404 兜底与产物体积（阻塞于 `lib/` 编译错误，见 §4.2）。
- APK 签名、产物体积与 Release 发布流程（本机无 Android SDK，见 §4.3）。
- 失败摘要 Step summary 的实际排版与可见性（命令与抽取逻辑已就位，待真实失败触发）。
- `sync-repos.yml` 定时抓取的线上命中率（尚无历史运行）。
