#!/bin/bash
# video-release-kit 截图脚本
# 用法: bash screenshot.sh <slides.html 路径> [输出根目录，默认当前目录] [章节命名.txt]
#
# 产出：
#   <输出目录>/每页截图/slide-NN.png        每页全屏截图，尺寸 = 本机屏幕物理分辨率
#   传入第 3 个参数（章节命名.txt，每行「mm-ss 标题」按页序对应一页）时，
#   截图命名为 NN_mm-ss_标题.png（如 04_04-34_核心思路-文本驱动排版.png）
#   <输出目录>/cover-horizontal.png    横版封面 3840x2160（封面页 @ 1920x1080 视口，2x）
#   <输出目录>/cover-vertical.png      竖版封面 2160x3840（封面页 @ 1080x1920 视口，2x）
set -euo pipefail

HTML_IN="${1:?用法: bash screenshot.sh <slides.html 路径> [输出目录] [章节命名.txt]}"
OUT="${2:-.}"
NAMES="${3:-}"

HTML="$(cd "$(dirname "$HTML_IN")" && pwd)/$(basename "$HTML_IN")"
[ -f "$HTML" ] || { echo "找不到文件: $HTML_IN" >&2; exit 1; }
mkdir -p "$OUT/每页截图"

# 探测 Chrome
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
if [ ! -x "$CHROME" ]; then
  echo "未找到 Google Chrome（$CHROME）。请安装 Chrome，或用 CHROME 环境变量指定路径。" >&2
  exit 1
fi

# 检测主屏物理分辨率（如 MacBook Pro 14" 为 3024x1964），失败时回退到该值
read -r SW SH < <(system_profiler SPDisplaysDataType | awk '/Resolution:/{w=$2; h=$4; print w, h; exit}')
SW="${SW:-3024}"; SH="${SH:-1964}"
VW=$((SW / 2)); VH=$((SH / 2))

TOTAL=$(grep -o '<section class="slide' "$HTML" | wc -l | tr -d ' ')
[ "$TOTAL" -gt 0 ] || { echo "HTML 中没有 <section class=\"slide...\"> 页面" >&2; exit 1; }

shot() { # $1=url后缀 $2=输出文件 $3=视口宽 $4=视口高 $5=缩放倍数
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --window-size="$3,$4" --force-device-scale-factor="$5" \
    --screenshot="$2" "file://$HTML$1" >/dev/null 2>&1
}

echo "屏幕物理分辨率: ${SW}x${SH}，共 ${TOTAL} 页"

# 读取可选的命名映射：每行「mm-ss 标题」，按页序对应一页
NAME_OK=0
if [ -n "$NAMES" ]; then
  [ -f "$NAMES" ] || { echo "找不到命名文件: $NAMES" >&2; exit 1; }
  NLINES=$(grep -c . "$NAMES" || true)
  if [ "$NLINES" -ne "$TOTAL" ]; then
    echo "命名文件有 $NLINES 行，但 HTML 共 $TOTAL 页，行数必须一致" >&2; exit 1
  fi
  NAME_OK=1
fi

for i in $(seq 0 $((TOTAL - 1))); do
  n=$((i + 1))
  printf -v name "slide-%02d.png" "$n"
  shot "?slide=$i" "$OUT/每页截图/$name" "$VW" "$VH" 2
  if [ "$NAME_OK" -eq 1 ]; then
    line=$(sed -n "${n}p" "$NAMES" | tr -d '\r')
    ts=${line%% *}; title=${line#* }
    title=$(printf '%s' "$title" | sed 's/[[:space:]]\+/-/g; s/[:\/：]/-/g')
    printf -v name "%02d_%s_%s.png" "$n" "$ts" "$title"
    mv "$OUT/每页截图/slide-$(printf '%02d' "$n").png" "$OUT/每页截图/$name"
  fi
  echo "  每页截图/$name"
done

shot "?slide=0" "$OUT/cover-horizontal.png" 1920 1080 2
echo "  cover-horizontal.png (3840x2160)"
shot "?slide=0" "$OUT/cover-vertical.png" 1080 1920 2
echo "  cover-vertical.png (2160x3840)"

echo "完成。请用 sips 抽查尺寸，并逐张读图检查。"
