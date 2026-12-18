#!/usr/bin/env bash
# 一键串行性能基准（Round-3）。
#
# 覆盖指标：
#   A 28 路由首帧构建墙钟 / element 树规模 / 图层数   → test/perf/perf_routes_test.dart
#   B discover/hot 滚动帧耗时 + 重建代理计数          → test/perf/perf_scroll_test.dart
#   C test/perf 执行墙钟 + 「仅受影响测试」子集对比   → 本脚本计时（全量数字引用 Round-2）
#   D web wasm release 构建墙钟 + 产物体积            → 可选 --build
#   E 字体加载：观察项，不在本脚本测量（见 docs/06-optimization.md）
#
# 用法：
#   scripts/bench.sh                 # 测当前工作树（优化后）
#   BASELINE_DIR=/tmp/r3_base scripts/bench.sh baseline   # 测改前基线副本
#   scripts/bench.sh worktree --build   # 附加 web wasm 构建/体积测量
#
# 约定：
#   - 只跑 test/perf 与指定 scoped 子集，绝不跑全量 `flutter test`；
#   - flutter --concurrency=1；遇 exit 137/143（OOM）等 25s 重试一次；
#   - 基准数字受本机并发负载影响，权威数字以 Organizer 全部完工后串行重跑本脚本为准。

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-worktree}"
case "$MODE" in
  baseline) APP_DIR="${BASELINE_DIR:-/tmp/r3_base}/apps/app" ;;
  opt) APP_DIR="${OPT_DIR:-/tmp/r3_opt}/apps/app" ;;
  worktree|*) APP_DIR="${APP_DIR:-$REPO_ROOT/apps/app}" ;;
esac
OUT_DIR="$REPO_ROOT/artifacts/bench"
PERF_DIR="$OUT_DIR/perf-$MODE"
LOG_DIR="$OUT_DIR/logs"
mkdir -p "$PERF_DIR" "$LOG_DIR"

export PATH="/home/user/sdk/flutter/bin:$PATH"
export PERF_DIR="$PERF_DIR"

log() { echo "[$(date '+%H:%M:%S')] $*"; }

# 带 OOM 重试的 flutter 命令封装：$1=描述，其余=命令。
run_retry() {
  local desc="$1"; shift
  local n=0
  while true; do
    log "→ $desc"
    "$@"
    local code=$?
    if [[ $code -eq 137 || $code -eq 143 ]]; then
      n=$((n+1))
      if [[ $n -ge 2 ]]; then log "OOM/被杀，重试仍失败 (exit $code)"; return $code; fi
      log "exit $code（疑似 OOM），等待 25s 后重试…"
      sleep 25
      continue
    fi
    return $code
  done
}

log "MODE=$MODE  APP_DIR=$APP_DIR  PERF_DIR=$PERF_DIR"

# 0. /tmp 快照副本（baseline / opt）需要先离线取依赖，不提交仓库。
if [[ "$MODE" == "baseline" || "$MODE" == "opt" ]]; then
  (cd "$APP_DIR" && flutter pub get --offline) || { log "pub get --offline 失败"; exit 1; }
fi

# 1. A/B：test/perf 全量基准（串行，concurrency=1）。
run_retry "flutter test test/perf（A 路由首帧 + B 滚动 + 重建计数）" \
  bash -c "cd '$APP_DIR' && flutter test test/perf --concurrency=1 --reporter expanded 2>&1" \
  | tee "$LOG_DIR/perf-$MODE.log"
PERF_CODE=${PIPESTATUS[0]}
log "test/perf 退出码=$PERF_CODE"

# 2. C：仅受影响测试子集示例（scoped）。计时对比用；全量测试不在本脚本执行。
log "C: scoped 子集示例 → flutter test test/features/repo"
if [[ -d "$APP_DIR/test/features/repo" ]]; then
  SUB_START=$(date +%s.%N)
  run_retry "flutter test test/features/repo（子集示例）" \
    bash -c "cd '$APP_DIR' && flutter test test/features/repo --concurrency=1 2>&1" \
    | tee "$LOG_DIR/scoped-repo-$MODE.log"
  SUB_CODE=${PIPESTATUS[0]}
  SUB_END=$(date +%s.%N)
  SUB_SEC=$(python3 -c "print(f'{$SUB_END - $SUB_START:.2f}')")
  log "scoped 子集 test/features/repo 墙钟=${SUB_SEC}s（exit=$SUB_CODE）"
  echo "{\"mode\":\"$MODE\",\"subset\":\"test/features/repo\",\"wallSeconds\":$SUB_SEC,\"exit\":$SUB_CODE}" \
    > "$PERF_DIR/scoped-repo.json"
else
  log "跳过：$APP_DIR/test/features/repo 不存在"
fi
cat > "$PERF_DIR/suite-reference.json" <<EOF
{
  "mode": "$MODE",
  "note": "全量 flutter test 不在本脚本执行（并行改 features/ 期间会互相干扰；2 vCPU/4GB 下易 OOM）。",
  "round2FullSuite": {"tests": 195, "wallSeconds": 62, "concurrency": 2, "source": "docs/06-optimization.md Round-2 实测"}
}
EOF

# 3. D（可选）：web wasm release 构建耗时 + 产物体积。
if [[ "${2:-}" == "--build" || "${3:-}" == "--build" ]]; then
  log "D: flutter build web --release --wasm"
  BUILD_START=$(date +%s.%N)
  run_retry "flutter build web --release --wasm" \
    bash -c "cd '$APP_DIR' && flutter build web --release --wasm 2>&1" \
    | tee "$LOG_DIR/build-wasm-$MODE.log"
  BUILD_CODE=${PIPESTATUS[0]}
  BUILD_END=$(date +%s.%N)
  BUILD_SEC=$(python3 -c "print(f'{$BUILD_END - $BUILD_START:.2f}')")
  SIZE_BYTES=0
  if [[ -d "$APP_DIR/build/web" ]]; then
    SIZE_BYTES=$(du -sb "$APP_DIR/build/web" | cut -f1)
  fi
  cat > "$PERF_DIR/build-wasm.json" <<EOF
{"mode":"$MODE","wallSeconds":$BUILD_SEC,"exit":$BUILD_CODE,"buildWebBytes":$SIZE_BYTES}
EOF
  log "wasm 构建墙钟=${BUILD_SEC}s  build/web=${SIZE_BYTES}B"

  # APK：只检查 SDK 可行性，不实际构建（本 VM 通常无 Android SDK）。
  if [[ -z "${ANDROID_HOME:-}" || ! -d "${ANDROID_HOME:-/nonexistent}" ]]; then
    log "APK：ANDROID_HOME 未设置/不存在，本 VM 无法构建 APK，未测。"
    echo "{\"mode\":\"$MODE\",\"apk\":\"skipped\",\"reason\":\"ANDROID_HOME 不可用，本 VM 无 Android SDK\"}" \
      > "$PERF_DIR/apk.json"
  else
    log "APK：检测到 ANDROID_HOME=$ANDROID_HOME（未在本轮自动构建，留给真机/CI）"
  fi
fi

# 4. 汇总打印：从 JSON 提取关键指标。
log "==== 汇总 ($MODE) ===="
python3 - "$PERF_DIR" <<'PY'
import json, sys, pathlib
d = pathlib.Path(sys.argv[1])
def load(name):
    p = d / f"perf-{name}.json"
    return json.loads(p.read_text()) if p.exists() else None
r = load("routes")
if r:
    print(f"A 路由首帧: {r['routeCount']} 条 | 总 {r['totalFirstFrameUs']/1000:.1f}ms | 中位 {r['medianFirstFrameUs']/1000:.2f}ms | 均值 {r['meanFirstFrameUs']/1000:.2f}ms")
    for row in r["rows"]:
        print(f"  {row['route']:<22} {row['firstFrameMs']:>8}ms  elements={row['elements']:<5} layers={row['layers']}")
for key in ("discover", "hot"):
    s = load(f"scroll-{key}")
    if s:
        print(f"B 滚动 {key}: 帧={s['frames']} 中位 {s['medianFrameUs']}µs 均值 {s['meanFrameUs']:.0f}µs 最大 {s['maxFrameUs']}µs | 重建代理 rebuilt={s['rebuiltElements']} added={s['addedElements']}")
c = load("rebuild-counter")
if c:
    print(f"重建计数演示: 整页 setState={c['wholePageSetStateRebuilt']} 局部订阅={c['localNotifyRebuilt']} 比例={c['ratio']}")
PY

log "完成。产物目录：$PERF_DIR"
