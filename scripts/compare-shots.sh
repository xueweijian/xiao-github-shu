#!/usr/bin/env bash
# 把 golden 截图与设计原图拼成左右对照图（需要 ImageMagick 的 `magick`/`convert`）。
# 用法：bash scripts/compare-shots.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SHOTS="$ROOT/apps/app/test/goldens/shots"
DESIGN="$ROOT/design/originals/gituncle-2026"
OUT="$ROOT/artifacts/compare"
mkdir -p "$OUT"
CONVERT=$(command -v magick || command -v convert || true)
if [ -z "$CONVERT" ]; then echo "未找到 ImageMagick（magick/convert），跳过拼图"; exit 0; fi
if [ ! -d "$SHOTS" ]; then echo "未找到截图目录 $SHOTS，先运行: cd apps/app && flutter test --update-goldens test/goldens"; exit 1; fi
shopt -s nullglob
n=0
for shot in "$SHOTS"/*.png; do
  base=$(basename "$shot" .png)
  poster=$(ls "$DESIGN"/${base%%-*}-*.webp 2>/dev/null | head -1 || true)
  if [ -n "$poster" ]; then
    "$CONVERT" "$poster" -resize x1400 /tmp/_design.png
    "$CONVERT" "$shot" -resize x1400 /tmp/_shot.png
    "$CONVERT" /tmp/_design.png /tmp/_shot.png +append -background white "$OUT/$base-vs-design.png"
  else
    cp "$shot" "$OUT/$base.png"
  fi
  n=$((n+1))
done
echo "生成 $n 张对照图 → $OUT"
