#!/bin/bash
# ppm2png.sh — shots フォルダの .ppm を PNG 化する（sips 利用、macOS 標準）
# 使い方: bash tools/ppm2png.sh [_meta/shots]
# 変換元 ppm は png/ へ移して退避（削除はしない）
set -eu
DIR="${1:-/Users/nexus/zapp-lab/_meta/shots}"
OUT="$DIR/png"
mkdir -p "$OUT"
moved=0
for f in "$DIR"/*.ppm; do
  [ -e "$f" ] || { echo "no ppm in $DIR"; exit 0; }
  base=$(basename "$f" .ppm)
  sips -s format png "$f" --out "$OUT/$base.png" >/dev/null
  mv "$f" "$OUT/$base.ppm.src"
  moved=$((moved+1))
done
echo "converted $moved ppm -> $OUT"
ls -la "$OUT" | grep png