#!/bin/bash
# usage: _probe_abi.sh <<'PROG'
# ...asm lines...
# PROG
# 1行タイプ毎にゲストエコーを検証するバリア付き uasm 入力ドライバ
set -u
ZAPP=/Users/nexus/zapp-lab
SER=$ZAPP/_meta/run-serial.log
MON=$ZAPP/_meta/monitor.in
SHOT=${1:-/tmp/abi-probe.ppm}
SHOTLABEL="$1"; shift || true
PROG=$(cat)

size_now() { stat -f %z "$SER"; }
lastline() { tail -c 400 "$SER" | tr -d '\b\r' | grep -a -v '^$' | tail -1; }

sk() { printf 'sendkey %s\n' "$1" > "$MON"; sleep 0.35; }
barrier() { # Enter後に新エコー行が現れるまで最大12s
  local b=$(size_now) n=0
  while [ $n -lt 24 ]; do
    sleep 0.5; n=$((n+1))
    local c=$(size_now)
    [ "$c" -gt "$b" ] && return 0
  done
  return 1
}

typekey() {
  case $1 in
    ' ') sk spc;; ',' ) sk comma;; '[' ) sk bracket_left;; ']' ) sk bracket_right;;
    ':' ) sk shift-semicolon;; '+' ) sk shift-equal;; '.' ) sk period;;
    '-' ) sk minus;; [a-z0-9x] ) sk "$1";;
    [A-Z] ) sk shift-"$(echo $1 | tr A-Z a-z)";;
    * ) echo "UNKNOWN KEY: [$1]" >&2; exit 9;;
  esac
}

typeline() { # $1=期待エコー(部分一致)
  local line="$1"
  local i
  for ((i=0;i<${#line};i++)); do typekey "${line:$i:1}"; done
  sk ret
  barrier
  local got=$(lastline)
  if [[ "$got" != *"${line: -6}"* ]]; then
    echo "ECHO-MISMATCH want=[$line] got=[$got]" >&2
    return 1
  fi
  echo "OK: $got"
}

# --- 入力フェーズ: 残渣 Enter 2発で行バッファを掃いてから asm モードへ ---
sk ret; sk ret; sleep 1
typeline "asm" || { echo "ABORT at asm entry"; exit 1; }
sleep 1
tail -c 300 "$SER" | tr -d '\b\r' | grep -aq "finish with 'END'" || { echo "NO UASM EDITOR BANNER"; exit 2; }
echo "-- asm editor ready --"
LINE_NO=0
while IFS= read -r line; do
  [ -z "$line" ] && continue
  LINE_NO=$((LINE_NO+1))
  typeline "$line" || { echo "ABORT at prog line $LINE_NO"; exit 1; }
done <<< "$PROG"

# 結果待ち（組立 or エラー表示、最大90s）
sleep 3
local_b=$(size_now)
for n in $(seq 1 60); do
  sleep 1.5
  tail -c 800 "$SER" | tr -d '\b\r' | grep -aq -e 'assembled' -e 'UASM' -e 'TASK' && break
done
sleep 2
printf 'screendump %s\n' "$SHOTLABEL" > "$MON"
sleep 3
echo "--- tail ---"
tail -c 500 "$SER" | tr -d '\b\r' | tail -8
ls -l "$SHOTLABEL" 2>/dev/null || echo NOSHOT