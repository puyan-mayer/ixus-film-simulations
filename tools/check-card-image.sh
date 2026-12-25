#!/bin/bash
# Unpacks a card image and checks it from the outside: layout, boot mark, file system, every file. Needs macOS and xz.
# usage: tools/check-card-image.sh <image.img.xz>
set -euo pipefail
CARD="$(cd "$(dirname "$0")/../card" && pwd)"
T=$(mktemp -d); DEV=""
cleanup() { [ -z "$DEV" ] || hdiutil detach -force "$DEV" >/dev/null 2>&1 || true; rm -rf "$T"; }
trap cleanup EXIT
bad() { echo "BAD: $1"; exit 1; }
xz -dc "$1" | dd of="$T/i.img" bs=1m conv=sparse 2>/dev/null
at() { xxd -s "$1" -l "$2" -p "$T/i.img"; }
[ "$(at 510 2)" = 55aa ] || bad "no partition table"
[ "$(at 450 1)" = 06 ] || bad "partition 1 is not FAT16"
[ "$(at 466 1)" = 0b ] || bad "partition 2 is not FAT32"
[ "$(at 454 4)" = 00080000 ] || bad "partition 1 does not start at sector 2048"
[ "$(at $((2048 * 512 + 64)) 8)" = 424f4f544449534b ] || bad "boot mark missing"
[ "$(at $((2048 * 512 + 510)) 2)" = 55aa ] || bad "boot sector"
DEV=$(hdiutil attach -readonly -imagekey diskimage-class=CRawDiskImage -nomount "$T/i.img" | awk 'NR==1{print $1}')
for p in 1 2; do
  fsck_msdos -n "${DEV}s$p" >"$T/fsck$p" 2>&1 || { cat "$T/fsck$p"; bad "file system $p"; }
  mkdir "$T/m$p"
  mount -t msdos -o rdonly,nobrowse "${DEV}s$p" "$T/m$p"
done
diff -r "$CARD/START" "$T/m1" || bad "files on START"
diff -r "$CARD/FOTOS" "$T/m2" | grep -v "Only in .*/CHDK: LOGS" && bad "files on FOTOS"
[ -d "$T/m2/CHDK/LOGS" ] || bad "no LOGS folder"
umount "$T/m1" "$T/m2"
echo "image ok: $(basename "$1")"
