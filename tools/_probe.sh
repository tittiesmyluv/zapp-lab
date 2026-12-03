#!/bin/bash
# usage: _probe.sh <subcommand> [args]
#   start : log退避 -> FIFO作成 -> QEMU(HVF) 起動
#   stop  : monitor quit
#   k KEY : sendkey KEY
#   sd PATH : screendump PATH
#   t N   : serial log tail N bytes
set -u
ZAPP=/Users/nexus/zapp-lab
M=$ZAPP/_meta
MON=$M/monitor.in
SER=$M/run-serial.log

case "${1:-}" in
start)
  cp "$SER" "$M/serial-backup-pre-gamma-ocean.log"
  cp "$M/qemu-debug.log" "$M/qemu-debug-backup-pre-gamma-ocean.log"
  rm -f "$MON"; mkfifo "$MON"
  # 書き側ホルダ（reader が出るまで open で滞留する子プロセス）
  ( sleep 14400 > "$MON" ) &
  bash "$ZAPP/tools/run-hvf.sh" < "$MON" > "$M/run-gamma-ocean-mon.log" 2>&1 &
  echo "QEMU PID $!"
  ;;
stop)
  printf 'quit\n' > "$MON"; sleep 2
  pgrep -fl qemu-system-x86_64 || echo STOPPED
  ;;
k)
  printf 'sendkey %s\n' "$2" > "$MON"
  ;;
sd)
  printf 'screendump %s\n' "$2" > "$MON"
  ;;
t)
  tail -c "${2:-800}" "$SER" | tr -d '\b\r'
  ;;
type)
  # $2 = 1行テキスト。1キー0.35sで sendkey、Enter後のエコーを検証
  TEXT="$2"
  typekey() {
    case $1 in
      ' ') key=spc;; ',' ) key=comma;; '[' ) key=bracket_left;; ']' ) key=bracket_right;;
      ':' ) key=shift-semicolon;; ';' ) key=semicolon;; '+' ) key=shift-equal;; '=' ) key=equal;;
      '.' ) key=period;; '-' ) key=minus;; '/' ) key=slash;; '(' ) key=shift-9;; ')' ) key=shift-0;;
      [a-z0-9] ) key="$1";;
      [A-Z] ) key="shift-$(echo $1 | tr A-Z a-z)";;
      * ) echo "UNKNOWN KEY: [$1] (stray=$key so far)" >&2; echo "STRAY:[$key]" >> "$M/type-residue.txt"; return;;
    esac
    printf 'sendkey %s\n' "$key" > "$MON"
    sleep 0.35
  }
  for ((i=0;i<${#TEXT};i++)); do typekey "${TEXT:$i:1}"; done
  printf 'sendkey ret\n' > "$MON"
  sleep 2.5
  tail -c 700 "$SER" | tr -d '\b\r' | grep -a -v '^$' | tail -2
  ;;
*)
  echo "unknown subcommand" >&2; exit 9;;
esac

