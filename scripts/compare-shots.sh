#!/usr/bin/env bash
# 把 golden 截图与设计原图拼成左右对照图。
# 用法：bash scripts/compare-shots.sh
#
# 海报编号 → 设计图 webp 映射（设计图编号比截图编号晚 1 号，01 除外）：
#   截图 01a/01b  ↔ 01-discover-hotrank.webp
#   截图 02a/02b  ↔ 03-hardware-download.webp
#   …以此类推，见下方 DESIGN 映射表。
# 拼接：设计图与截图统一按高度 1400 缩放后左右拼接，输出 artifacts/compare/<截图名>-vs-design.png。
# 同时生成 artifacts/compare/INDEX.md 总览。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SHOTS="$ROOT/apps/app/test/goldens/shots"
DESIGN="$ROOT/design/originals/gituncle-2026"
OUT="$ROOT/artifacts/compare"
mkdir -p "$OUT"

if [ ! -d "$SHOTS" ]; then
  echo "未找到截图目录 $SHOTS，先运行: cd apps/app && flutter test test/goldens"
  exit 1
fi

# 海报编号(01..14) → 设计图文件名
# 海报编号(01..14) → 设计图文件名（case 映射，避免 set -u 下关联数组兼容问题）。
design_for() {
  case "$1" in
    01) echo "01-discover-hotrank.webp" ;;
    02) echo "03-hardware-download.webp" ;;
    03) echo "04-arena-alternatives.webp" ;;
    04) echo "05-detail-source.webp" ;;
    05) echo "06-ai-code-reader.webp" ;;
    06) echo "07-star-garden.webp" ;;
    07) echo "08-publish-ai-workshop.webp" ;;
    08) echo "09-daily-blindbox.webp" ;;
    09) echo "10-publish-community.webp" ;;
    10) echo "11-private-notes.webp" ;;
    11) echo "12-profile-follow.webp" ;;
    12) echo "13-search-awesome.webp" ;;
    13) echo "14-message-collab.webp" ;;
    14) echo "15-welcome-auth.webp" ;;
    *)  echo "" ;;
  esac
}

CONVERT=$(command -v magick || command -v convert || true)

H=1400
shopt -s nullglob
shots=("$SHOTS"/*.png)
n=0
rows=""
for shot in "${shots[@]}"; do
  base=$(basename "$shot" .png)
  poster="${base:0:2}"
  webp="$(design_for "$poster")"
  design="$DESIGN/$webp"
  out="$OUT/$base-vs-design.png"
  if [ -n "$webp" ] && [ -f "$design" ]; then
    if [ -n "$CONVERT" ]; then
      "$CONVERT" "$design" -resize x$H /tmp/_design.png
      "$CONVERT" "$shot" -resize x$H /tmp/_shot.png
      "$CONVERT" /tmp/_design.png /tmp/_shot.png +append -background white "$out"
    elif python3 -c "import PIL" >/dev/null 2>&1; then
      # PIL 退路：按高度 1400 缩放后横向拼接（白底）。
      python3 - "$design" "$shot" "$out" "$H" <<'PY'
import sys
from PIL import Image
design, shot, out, h = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
def fit(im):
    w = round(im.width * h / im.height)
    return im.resize((w, h), Image.LANCZOS)
d, s = fit(Image.open(design).convert("RGB")), fit(Image.open(shot).convert("RGB"))
canvas = Image.new("RGB", (d.width + s.width, h), "white")
canvas.paste(d, (0, 0)); canvas.paste(s, (d.width, 0))
canvas.save(out)
PY
    else
      echo "未找到 ImageMagick 与 PIL，跳过 $base"
      continue
    fi
    rows="${rows}
| $base | $webp | $base-vs-design.png |"
  else
    cp "$shot" "$OUT/$base.png"
    rows="${rows}
| $base | （未映射设计图） | $base.png |"
  fi
  n=$((n+1))
done

# 生成 INDEX.md
{
  echo "# 截图 ↔ 设计图对照总览"
  echo
  echo "截图目录：\`apps/app/test/goldens/shots/\`；设计图目录：\`design/originals/gituncle-2026/\`。"
  echo "对照图统一按高度 1400 缩放，左为设计图、右为真机截图。"
  echo
  echo "| 截图 | 设计图 | 对照图 |"
  echo "| --- | --- | --- |"
  echo "$rows"
} > "$OUT/INDEX.md"

echo "生成 $n 张对照图 → $OUT"
echo "总览：$OUT/INDEX.md"
