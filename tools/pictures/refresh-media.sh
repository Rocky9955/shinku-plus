#!/bin/sh
# One-command visual asset refresh for Shinku (matches the Handcut media refresh contract):
#   1. Regenerates app icons (shinku.ico, shinku-dev.ico, shinku.png, shinku.icns).
#   2. Builds a release Shinku.exe (unless --no-build) and captures fresh deterministic
#      screenshots in docs/ (unless --skip-shots).
#   3. Regenerates docs/social-preview.png via @handcut/site-kit's handcut-social.
#   4. Copies assets into site/public/ and builds the Astro website.
#
# After a push that changes the window, .github/workflows/media.yml does the same by itself.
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
    # Windows can start an old copy of an exe that changed on the WSL disk, so it gets a new file.
    cp dist/Shinku.exe "$base/Shinku.exe"
    (cd /mnt/c && powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$root/tools/pictures/shots.ps1")" \
        -Exe "$(wslpath -w "$base/Shinku.exe")" -Demo "$(wslpath -w "$demo")" -Out "$(wslpath -w "$root/docs")" < /dev/null)
    chmod 644 docs/shinku.png docs/browsers.png
fi

echo "==> Generating 1280x640 social preview card and building site"
(
    cd site
    bun run social
    bun run build
)

ls -lh docs/shinku.png docs/browsers.png docs/social-preview.png
