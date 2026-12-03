#!/bin/bash
# Zero-App OS 起動 / HVF 第一候補 (.clinerules/40-vm.md)
# 公式(-kernel)本線: カーネルが Bochs VGA を直叩き。GRUB/Multiboot の fb 引き渡し要件(1024x768/32bpp/pitch4096)から解放
set -u
ZAPP=/Users/nexus/zapp-lab
QEMU=/opt/local/bin/qemu-system-x86_64
WORK=$ZAPP/run/zappm-work.zappm
KERNEL=$ZAPP/disk/zero-app-os.elf
SIZE=2684620800

[ -x "$QEMU" ] || { echo "STOPPED: QEMU MISSING"; exit 1; }
[ -f "$KERNEL" ] || { echo "STOPPED: KERNEL ELF MISSING"; exit 1; }
[ -f "$WORK" ] || { echo "STOPPED: WORK FILE MISSING"; exit 1; }

GOT=$(stat -f '%z' "$WORK")
[ "$GOT" = "$SIZE" ] || { echo "STOPPED: SIZE $GOT != $SIZE"; exit 1; }

exec "$QEMU" \
  -machine pc,accel=hvf,nvdimm=on \
  -cpu host \
  -m 3G,slots=2,maxmem=8G \
  -object memory-backend-file,id=nv0,size=$SIZE,mem-path="$WORK",readonly=on,share=on \
  -device nvdimm,memdev=nv0,id=nv0,unarmed=on \
  -kernel "$KERNEL" \
  -smp 8 \
  -monitor stdio \
  -display cocoa \
  -vga std \
  -nic none \
  -serial file:"$ZAPP/_meta/run-serial.log" \
  -d guest_errors \
  -D "$ZAPP/_meta/qemu-debug.log"
