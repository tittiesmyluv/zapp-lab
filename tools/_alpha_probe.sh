#!/bin/bash
# α探査: fault検知 -> 人間打鍵のPATCH封筒投入 -> 反応観測
set -u
ZAPP=/Users/nexus/zapp-lab
M=$ZAPP/_meta
MON=$M/monitor.in
SER=$M/run-serial.log

# 現在のMandelを抜けてプロンプトへ
printf 'sendkey esc\n' > "$MON"; sleep 8
OFF_BEFORE=$(stat -f %z "$SER")
# プリセット2起動
printf 'sendkey 2\n' > "$MON"; sleep 2
printf 'sendkey ret\n' > "$MON"
# FAULT検知（最大40秒、0.5秒間隔）
FOUND=0
for i in $(seq 1 80); do
  sleep 0.5
  SEG=$(tail -c +$((OFF_BEFORE+1)) "$SER" | tr -d '\b\r')
  case "$SEG" in *"FAULT CAUGHT"*) FOUND=1; break;; esac
done
echo "fault_detected=$FOUND elapsed_wait=$i"
[ "$FOUND" = 1 ] || { echo 'NO FAULT THIS TIME'; exit 3; }
# 検知即、手打ち封筒（範囲外200行指定=受理されればFORMAT ERRORが出る）
bash "$ZAPP/tools/_probe.sh" type 'PATCH 200 200'
bash "$ZAPP/tools/_probe.sh" type 'nop'
bash "$ZAPP/tools/_probe.sh" type 'END'
sleep 8
echo '--- serial tail ---'
tail -c 900 "$SER" | tr -d '\b\r' | tail -14
