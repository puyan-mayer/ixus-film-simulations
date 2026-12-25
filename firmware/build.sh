#!/bin/bash
# Builds DISKBOOT.BIN, film.flt and _dng.flt from the public CHDK source plus filmcam.patch, and copies them to card/.
# Needs Docker, git and an internet connection. usage: firmware/build.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${FILMCAM_WORK:-$HERE/../build}"
GCC=gcc-arm-none-eabi-10.3-2021.10
mkdir -p "$WORK"; WORK="$(cd "$WORK" && pwd)"

if [ ! -d "$WORK/chdk" ]; then
  git init -q "$WORK/chdk"
  git -C "$WORK/chdk" fetch -q --depth 1 https://github.com/strobecat/chdk.git "$(cat "$HERE/CHDK-COMMIT")"
  git -C "$WORK/chdk" checkout -q FETCH_HEAD
  git -C "$WORK/chdk" apply "$HERE/filmcam.patch"
fi
case "$(docker version --format '{{.Server.Arch}}')" in arm64) A=aarch64;; *) A=x86_64;; esac
TAR="$GCC-$A-linux.tar.bz2"
[ -f "$WORK/$TAR" ] || curl -fL -o "$WORK/$TAR" "https://developer.arm.com/-/media/Files/downloads/gnu-rm/10.3-2021.10/$TAR"
if [ "$A" = aarch64 ]; then
  echo "f605b5f23ca898e9b8b665be208510a54a6e9fdd0fa5bfc9592002f6e7431208  $WORK/$TAR" | shasum -a 256 -c - >/dev/null
fi
docker run --rm -v "$WORK:/w" -e TAR="$TAR" ghcr.io/astral-sh/uv:python3.13-trixie bash -c '
  set -e
  mkdir -p /opt/arm; tar xjf "/w/$TAR" -C /opt/arm --strip-components=1
  export PATH=/opt/arm/bin:$PATH; git config --global --add safe.directory "*"
  cd /w/chdk; mkdir -p bin; make PLATFORM=ixus85_sd770 PLATFORMSUB=100a fir' </dev/null > "$WORK/build.log" 2>&1 || { tail -30 "$WORK/build.log"; exit 1; }
cp "$WORK/chdk/bin/DISKBOOT.BIN" "$HERE/../card/START/"
cp "$WORK/chdk/CHDK/MODULES/film.flt" "$WORK/chdk/CHDK/MODULES/_dng.flt" "$HERE/../card/FOTOS/CHDK/MODFILM/"
echo "done, see card/"
