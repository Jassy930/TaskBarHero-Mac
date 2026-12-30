#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./wine-env.sh
cache="$HOME/Library/Caches/TBHMac"
mkdir -p "$base/home" "$base/tmp" "$cache"
sandbox=(/usr/bin/sandbox-exec -D BASE="$base" -D CACHE="$cache" -D HOME_DIR="$HOME"
         -D RESOURCES="$PWD" -f "$PWD/wine-sandbox.sb")
cd "$WINEPREFIX/drive_c"

"${sandbox[@]}" /bin/ls "$base" >/dev/null
if "${sandbox[@]}" /bin/ls /Volumes >/dev/null 2>&1; then
    echo "sandbox allowed /Volumes" >&2
    exit 1
fi

# --version never loads the Windows font driver.
probe=$(HOME="$base/home" TMPDIR="$base/tmp" "${sandbox[@]}" \
    /usr/bin/env "DYLD_FALLBACK_LIBRARY_PATH=$DYLD_FALLBACK_LIBRARY_PATH" \
    "$wine" cmd /c ver 2>&1) || { echo "$probe" >&2; exit 1; }
echo "$probe"
if [[ "$probe" == *"cannot find the FreeType font library"* ]]; then
    exit 1
fi
for drive in "$WINEPREFIX"/dosdevices/*; do
    [[ -L "$drive" ]] || continue
    if [[ "${drive##*/}" != "c:" ]]; then
        test "$(readlink "$drive")" = "$base/blocked-drive"
    fi
done
echo "macOS file sandbox checks passed"
