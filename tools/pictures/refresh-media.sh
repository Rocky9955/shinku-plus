#!/bin/sh
# One-command visual asset refresh for Shinku (matches the Handcut media refresh contract):
#   1. Regenerates app icons (shinku.ico, shinku-dev.ico, shinku.png, shinku.icns).
#   2. Builds a release Shinku.exe (unless --no-build) and captures fresh deterministic
#      screenshots in docs/ (unless --skip-shots).
#   3. Regenerates docs/social-preview.png via @handcut/site-kit's handcut-social.
#   4. Copies assets into site/public/ and builds the Astro website.
#
# Usage: tools/pictures/refresh-media.sh [--skip-shots] [--no-build]
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"

skip_shots=0
build=1
while [ $# -gt 0 ]; do
    case "$1" in
        --skip-shots) skip_shots=1; shift ;;
        --no-build) build=0; shift ;;
        *) echo "refresh-media.sh: unknown argument $1 (expected --skip-shots or --no-build)" >&2; exit 2 ;;
    esac
done

echo "==> Regenerating Shinku icons"
python3 tools/pictures/icon.py

if [ "$skip_shots" -eq 0 ]; then
    if [ "$build" -eq 1 ]; then
        echo "==> Building release Shinku.exe"
        SHINKU_RELEASE=1 tools/build/windows.sh
    fi

    echo "==> Refreshing deterministic app screenshots"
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
fi

echo "==> Generating 1280x640 social preview card and building site"
(
    cd site
    bun run social
    bun run build
)

ls -lh docs/shinku.png docs/browsers.png docs/social-preview.png
