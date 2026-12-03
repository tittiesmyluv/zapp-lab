#!/bin/bash
# Zero-App OS 起動 / HVF 第一候補 (.clinerules/40-vm.md)
set -u
ZAPP=/Users/nexus/zapp-lab
QEMU=/opt/local/bin/qemu-system-x86_64
WORK=$ZAPP/run/zappm-work.zappm
SIZE=2684620800

[ -x "$QEMU" ] || { echo "STOPPED: QEMU MISSING"; exit 1; }
[ -f "$ZAPP/disk/zero-app-os.iso" ] || { echo "STOPPED: ISO MISSING"; exit 1; }
[ -f "$WORK" ] || { echo "STOPPED: WORK FILE MISSING"; exit 1; }

GOT=$(stat -f '%z' "$WORK")
[ "$GOT" = "$SIZE" ] || { echo "STOPPED: SIZE $GOT != $SIZE"; exit 1; }

exec "$QEMU" \
  -machine q35,accel=hvf,nvdimm=on \
  -cpu host \
  -m 3G,slots=2,maxmem=8G \
  -object memory-backend-file,id=nv0,size=$SIZE,mem-path="$WORK",share=on \
  -device nvdimm,memdev=nv0,id=nv0 \
  -cdrom "$ZAPP/disk/zero-app-os.iso" \
  -boot d \
  -smp 4 \
  -monitor stdio \
  -display cocoa \
  -vga std \
  -nic none \
  -serial file:"$ZAPP/_meta/run-serial.log" \
  -d guest_errors \
  -D "$ZAPP/_meta/qemu-debug.log"
