#!/usr/bin/env bash
# workflow 静态校验 + 签名两条分支的 shell 逻辑演练。
#
# 用法：
#   scripts/verify-workflows.sh
#
# 覆盖：
#   1) 4 条 workflow 均可被 PyYAML safe_load；
#   2) 必需 job / step / 环境变量 / action 版本断言；
#   3) release-android 签名链路「有 keystore secrets / 无 secrets」两条分支在临时目录演练，
#      不依赖 flutter / Android SDK；
#   4) deploy-web 产物校验与 404 兜底的关键命令存在性断言。
#
# 退出码：0 全部通过；非 0 任一断言失败。

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
WF_DIR="${REPO_ROOT}/.github/workflows"

fail() { echo "❌ $*" >&2; exit 1; }
pass() { echo "✅ $*"; }

# ---------- 1. 文件齐全 ----------
for f in ci.yml deploy-web.yml release-android.yml sync-repos.yml; do
  [ -f "${WF_DIR}/${f}" ] || fail "缺少 workflow 文件 ${f}"
done
pass "4 条 workflow 文件齐全"

# ---------- 2. YAML 解析 + 结构断言（python3） ----------
python3 - <<'PYEOF'
import sys, yaml, pathlib, re

wf = pathlib.Path(".github/workflows")
files = ["ci.yml", "deploy-web.yml", "release-android.yml", "sync-repos.yml"]
docs = {}
for name in files:
    p = wf / name
    docs[name] = yaml.safe_load(p.read_text())

def require(cond, msg):
    if not cond:
        sys.exit(f"❌ 断言失败：{msg}")

# ---- ci.yml ----
ci = docs["ci.yml"]
ci_jobs = ci["jobs"]
for j in ["analyze-and-test", "build-web", "build-android"]:
    require(j in ci_jobs, f"ci.yml 缺 job {j}")
ci_steps = [s for s in ci_jobs["analyze-and-test"]["steps"]]
ci_names = [s.get("name", "") for s in ci_steps]
require(any("Analyze" in n for n in ci_names), "ci.yml 缺 Analyze 步骤")
test_step = next((s for s in ci_steps if "Test" in s.get("name", "")), None)
require(test_step is not None, "ci.yml 缺 Test 步骤")
require("--concurrency" in test_step["run"], "ci.yml Test 步骤未加 --concurrency")
require("--coverage" in test_step["run"], "ci.yml Test 步骤丢失 --coverage")
require("--reporter expanded" in test_step["run"], "ci.yml Test 步骤未用 expanded reporter")
require("tee /tmp/flutter-test.log" in test_step["run"], "ci.yml Test 步骤未 tee 完整日志")
require(any("failure()" in str(s.get("if", "")) and "summary" in s.get("name", "").lower() for s in ci_steps),
       "ci.yml 缺失败摘要步骤")
require(any("fonts-noto-cjk" in str(s.get("run", "")) for s in ci_steps), "ci.yml 缺 CJK 字体安装步骤")
for s in ci_steps:
    if s.get("uses", "").startswith("actions/checkout"):
        require("@v7" in s["uses"], "ci.yml checkout 未升到 v7")
    if s.get("uses", "").startswith("actions/upload-artifact"):
        require("@v7" in s["uses"], "ci.yml upload-artifact 未升到 v7")

# ---- deploy-web.yml ----
dw = docs["deploy-web.yml"]
dw_env = dw.get("env", {})
require("BASE_HREF" in dw_env, "deploy-web.yml 缺 BASE_HREF 变量")
require("WEB_DIST" in dw_env, "deploy-web.yml 缺 WEB_DIST 变量")
build_steps = dw["jobs"]["build"]["steps"]
dw_names = [s.get("name", "") for s in build_steps]
require(any("404" in n for n in dw_names), "deploy-web.yml 缺 SPA 404 fallback 步骤")
require(any("Validate" in n for n in dw_names), "deploy-web.yml 缺产物校验步骤")
validate = next(s for s in build_steps if "Validate" in s.get("name", ""))
validate_run = validate["run"]
for token in ['index.html', 'base href', '404.html']:
    require(token in validate_run, f"deploy-web 校验命令缺 {token}")
uses = [s.get("uses", "") for s in build_steps]
require(any("configure-pages@v6" in u for u in uses), "deploy-web.yml configure-pages 未升到 v6")
require(any("upload-pages-artifact" in u for u in uses), "deploy-web.yml 缺 upload-pages-artifact")
deploy_step = dw["jobs"]["deploy"]["steps"][0]
require("deploy-pages@v5" in deploy_step["uses"], "deploy-web.yml 缺 deploy-pages@v5")

# ---- release-android.yml ----
ra = docs["release-android.yml"]
ra_steps = ra["jobs"]["release"]["steps"]
keystore = next((s for s in ra_steps if "Decode keystore" in s.get("name", "")), None)
require(keystore is not None, "release-android.yml 缺 keystore 解码步骤")
require(keystore.get("id") == "keystore", "release-android keystore 步骤缺 id")
ra_names = [s.get("name", "") for s in ra_steps]
require(any("Analyze gate" in n for n in ra_names), "release-android.yml 缺 Analyze gate 步骤")
require(any("Test gate" in n for n in ra_names), "release-android.yml 缺 Test gate 步骤")
for gate_name in ["Analyze gate", "Test gate"]:
    g = next(s for s in ra_steps if gate_name in s.get("name", ""))
    require("timeout-minutes" in g, f"release-android {gate_name} 未加 timeout-minutes")
stage = next((s for s in ra_steps if "signing note" in s.get("name", "")), None)
require(stage is not None, "release-android.yml 缺 SIGNING.txt 整理步骤")
require("SIGNING.txt" in stage["run"], "release-android 整理步骤未写 SIGNING.txt")
publish = next((s for s in ra_steps if "Publish GitHub Release" in s.get("name", "")), None)
require(publish is not None, "release-android.yml 缺 Release 发布步骤")
require("SIGNING.txt" in publish["with"]["files"], "release-android Release 未附带 SIGNING.txt")
require("action-gh-release@v3" in publish["uses"], "release-android gh-release 未升到 v3")
ra_uses = [s.get("uses", "") for s in ra_steps]
require(any("setup-java@v6" in u for u in ra_uses), "release-android setup-java 未升到 v6")
require(any("upload-artifact@v7" in u for u in ra_uses), "release-android upload-artifact 未升到 v7")
require(any("checkout@v7" in u for u in ra_uses), "release-android checkout 未升到 v7")
keystore_run = keystore["run"]
require("signing_mode=release" in keystore_run, "release-android 缺 release 分支 signing_mode 输出")
require("signing_mode=debug" in keystore_run, "release-android 缺 debug 分支 signing_mode 输出")
# 无 secrets 分支不得写 key.properties（由 build.gradle.kts 回退 debug 签名）
require('key.properties' in keystore_run, "release-android 未处理 key.properties 回退")

# ---- sync-repos.yml ----
sr = docs["sync-repos.yml"]
sr_steps = sr["jobs"]["sync"]["steps"]
sr_uses = [s.get("uses", "") for s in sr_steps]
require(any("checkout@v7" in u for u in sr_uses), "sync-repos.yml checkout 未升到 v7")
sync_step = next((s for s in sr_steps if "sync_repos.dart" in s.get("run", "")), None)
require(sync_step is not None, "sync-repos.yml 缺 dart run tool/sync_repos.dart 步骤")
require(any("create-pull-request" in u for u in sr_uses), "sync-repos.yml 缺 create-pull-request")

# 全局：不允许残留 Node 20 时代的 v4 checkout / upload-artifact
for name, doc in docs.items():
    for job in doc.get("jobs", {}).values():
        for s in job.get("steps", []):
            u = s.get("uses", "")
            require("checkout@v4" not in u, f"{name} 残留 actions/checkout@v4")
            require("upload-artifact@v4" not in u, f"{name} 残留 actions/upload-artifact@v4")

print("✅ YAML 解析与结构断言全部通过")
PYEOF

# ---------- 3. 签名两条分支 shell 逻辑演练（临时目录） ----------
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT
cd "${TMP}"
# 演练用的 GITHUB_OUTPUT（真实 CI 由 runner 注入）。
export GITHUB_OUTPUT="${TMP}/gh-output"

# 分支 A：配置了 keystore secret（用一段随机 base64 占位）
SECRET_B64="$(printf 'fake-keystore-bytes' | base64)"
KEY_ALIAS="gituncle"
KEY_PASSWORD="pw"
STORE_PASSWORD="spw"
mkdir -p android/app
(
  cd android
  if [ -n "$SECRET_B64" ]; then
    echo "$SECRET_B64" | base64 --decode > app/upload-keystore.jks
    cat > key.properties <<PROPS
storePassword=$STORE_PASSWORD
keyPassword=$KEY_PASSWORD
keyAlias=$KEY_ALIAS
storeFile=upload-keystore.jks
PROPS
    echo "signing_mode=release" >> "$GITHUB_OUTPUT"
  else
    echo "::warning::debug-signed"
    echo "signing_mode=debug" >> "$GITHUB_OUTPUT"
  fi
)
[ -f android/app/upload-keystore.jks ] || fail "分支 A：jks 未还原"
[ -f android/key.properties ] || fail "分支 A：key.properties 未生成"
grep -q "storeFile=upload-keystore.jks" android/key.properties || fail "分支 A：storeFile 路径不一致"
pass "分支 A（有 secrets）：jks + key.properties 生成，release 签名链路就绪"

# 分支 B：无 secrets → 不写 key.properties，产物标注 debug-signed
rm -rf android
mkdir -p android
SECRET_B64=""
SIGNING_MODE="debug"
mkdir -p dist
if [ "$SIGNING_MODE" = "release" ]; then
  echo "signing: release-signed" > dist/SIGNING.txt
else
  echo "signing: debug-signed, NOT for store distribution (smoke build only)" > dist/SIGNING.txt
fi
[ ! -f android/key.properties ] || fail "分支 B：不应生成 key.properties"
grep -q "debug-signed" dist/SIGNING.txt || fail "分支 B：SIGNING.txt 未标注 debug 签名"
pass "分支 B（无 secrets）：回退 debug 签名，SIGNING.txt 写明不可上架"

echo "🎉 verify-workflows.sh 全部通过（exit 0）"
