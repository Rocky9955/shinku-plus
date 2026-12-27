#!/bin/sh
# Rebuilds a release Shinku.exe (unless --no-build is passed), captures fresh README/website
# screenshots against the deterministic demo folder, and regenerates docs/social-preview.png.
#   tools/pictures/refresh.sh [--no-build]
set -eu
here=$(cd "$(dirname "$0")/../.." && pwd)
cd "$here"

build=1
if [ "${1:-}" = "--no-build" ]; then
    build=0
fi

if [ "$build" -eq 1 ]; then
    SHINKU_RELEASE=1 tools/build/windows.sh
fi

# Prefer D: when available (plenty of free space for the ~130 GB demo tree), else %TEMP%.
if [ -d /mnt/d ]; then
    base="/mnt/d/shinku-demo-$$"
else
    base="$(wslpath "$(cmd.exe /c 'echo %TEMP%' < /dev/null 2>/dev/null | tr -d '\r')")/shinku-demo-$$"
fi
demo="$base/Alex"
trap 'rm -rf "$base"' EXIT

python3 tools/pictures/demo.py "$demo"
win_demo=$(wslpath -w "$demo")

SHOT_WAIT=5 tools/pictures/shot.sh docs/shinku.png "$win_demo"
# Click "Browsers" in Categories and "Matches only" at the top of the map (client px at 1.25x DPI).
SHOT_WAIT=5 tools/pictures/shot.sh docs/browsers.png "$win_demo" 1540,602 1316,90
chmod 644 docs/shinku.png docs/browsers.png

(
    cd site
    bun run social
    bun run build
)

ls -lh docs/shinku.png docs/browsers.png docs/social-preview.png
