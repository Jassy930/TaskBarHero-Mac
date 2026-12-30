#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./wine-env.sh
profile="$PWD/wine-sandbox.sb"
cache="$HOME/Library/Caches/TBHMac"
mkdir -p "$base/home" "$base/tmp" "$cache"

sandbox-exec -D BASE="$base" -D CACHE="$cache" -D HOME_DIR="$HOME" -D RESOURCES="$PWD" \
    -f "$profile" /bin/ls "$base" >/dev/null
if sandbox-exec -D BASE="$base" -D CACHE="$cache" -D HOME_DIR="$HOME" -D RESOURCES="$PWD" \
    -f "$profile" /bin/ls /Volumes >/dev/null 2>&1; then
    echo "sandbox allowed /Volumes" >&2
    exit 1
fi

env HOME="$base/home" TMPDIR="$base/tmp" \
    sandbox-exec -D BASE="$base" -D CACHE="$cache" -D HOME_DIR="$HOME" -D RESOURCES="$PWD" \
    -f "$profile" "$wine" --version
for drive in "$WINEPREFIX"/dosdevices/*; do
    [[ -L "$drive" ]] || continue
    if [[ "${drive##*/}" != "c:" ]]; then
        test "$(readlink "$drive")" = "$base/blocked-drive"
    fi
done
echo "macOS file sandbox checks passed"
