#!/bin/bash
# Calculates the film profiles (.FLM) again from published film data, and copies them to card/. Needs Docker and git.
# Only needed if you want to change a film. usage: films/make-profiles.sh   (run firmware/build.sh first)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${FILMCAM_WORK:-$HERE/../build}"; WORK="$(cd "$WORK" && pwd)"
[ -d "$WORK/chdk" ] || { echo "run firmware/build.sh first"; exit 1; }
if [ ! -d "$WORK/film-src" ]; then
  git init -q "$WORK/film-src"
  git -C "$WORK/film-src" fetch -q --depth 1 https://github.com/younes-mahfoudi/chdk-film-simulation.git babc103148182156d786b86567a7ceaec85688b4
  git -C "$WORK/film-src" checkout -q FETCH_HEAD
fi
cp "$HERE"/*.json "$WORK/film-src/filmlab/data/profiles/"
cp "$HERE/extra_profiles.py" "$WORK/"
docker run --rm -v "$WORK:/w" ghcr.io/astral-sh/uv:python3.13-trixie bash -c '
  set -e; cd /w/film-src/filmlab; git config --global --add safe.directory "*"
  export UV_PROJECT_ENVIRONMENT=/tmp/venv UV_LINK_MODE=copy
  uv sync --frozen -q
  uv run --frozen python tools/make_film_profiles.py --chdk-src /w/chdk --platform ixus85_sd770
  uv run --frozen python /w/extra_profiles.py' </dev/null > "$WORK/films.log" 2>&1 || { tail -20 "$WORK/films.log"; exit 1; }
for f in "$HERE"/../card/FOTOS/CHDK/FILMS/*.FLM; do cp "$WORK/film-src/filmlab/out/film_profiles/ixus85_sd770/$(basename "$f")" "$f"; done
echo "done, see card/FOTOS/CHDK/FILMS/"
