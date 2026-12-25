#!/bin/bash
# Builds a ready-to-flash SD card image from the files in card/. Needs macOS (diskutil, hdiutil) and xz. No sudo.
# usage: tools/make-card-image.sh <bytes> <output.img.xz>
#
# Layout, the same as on the card FilmCam was developed with:
#   partition 1  START  FAT16, 64 MB   DISKBOOT.BIN. The camera boots from here when the card's slider is on LOCK
#   partition 2  FOTOS  FAT32, rest    films and photos. FilmCam switches the camera over to it
# The camera only boots from a card with the word BOOTDISK at byte 64 of the first partition.
set -euo pipefail
[ $# = 2 ] || { sed -n 2,4p "$0"; exit 1; }
SIZE=$1; OUT=$2
CARD="$(cd "$(dirname "$0")/../card" && pwd)"
T=$(mktemp -d); DEV=""
cleanup() { [ -z "$DEV" ] || hdiutil detach -force "$DEV" >/dev/null 2>&1 || true; rm -rf "$T"; }
trap cleanup EXIT
export COPYFILE_DISABLE=1
IMG="$T/filmcam.img"

mkfile -n "$SIZE" "$IMG"
attach() { hdiutil attach -imagekey diskimage-class=CRawDiskImage -nomount "$IMG" | awk 'NR==1{print $1}'; }
DEV=$(attach)
case "$DEV" in /dev/disk*) ;; *) echo "no disk"; exit 1;; esac
INFO=$(hdiutil info)
case "$INFO" in *"$(basename "$T")/filmcam.img"*) ;; *) echo "not our image"; exit 1;; esac
diskutil partitionDisk "$DEV" 2 MBR "MS-DOS FAT16" START 64M "MS-DOS FAT32" FOTOS R >/dev/null

mount_point() { diskutil info "$1" | sed -n 's/^ *Mount Point: *//p'; }
S=$(mount_point "${DEV}s1"); F=$(mount_point "${DEV}s2")
[ -d "$S" ] && [ -d "$F" ] || { echo "partitions not mounted"; exit 1; }
cp -RX "$CARD/START/" "$S/"
cp -RX "$CARD/FOTOS/" "$F/"
mkdir -p "$F/CHDK/LOGS"
diff -r "$CARD/START" "$S" | grep -v "Only in $S" || true
for v in "$S" "$F"; do
  rm -rf "$v/.fseventsd" "$v/.Spotlight-V100" "$v/.Trashes"
  find "$v" -name '._*' -delete
done
sync
diskutil unmountDisk "$DEV" >/dev/null
# boot mark
START=$(xxd -s 454 -l 4 -p "$IMG" | sed 's/\(..\)\(..\)\(..\)\(..\)/\4\3\2\1/'); START=$((16#$START))
[ "$(dd if="$IMG" bs=1 skip=$((START * 512 + 54)) count=5 2>/dev/null)" = FAT16 ] || { echo "no FAT16"; exit 1; }
hdiutil detach "$DEV" >/dev/null; DEV=""
printf BOOTDISK | dd of="$IMG" bs=1 seek=$((START * 512 + 64)) conv=notrunc 2>/dev/null
[ "$(dd if="$IMG" bs=1 skip=$((START * 512 + 64)) count=8 2>/dev/null)" = BOOTDISK ]
xz -T0 -6 -c "$IMG" > "$OUT"
echo "$OUT: $(stat -f %z "$OUT") bytes, card needs $SIZE bytes"
