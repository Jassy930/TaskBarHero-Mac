#!/bin/bash
# Run against a newly provisioned test HOME before opening Steam.
set -euo pipefail
cd "$(dirname "$0")/.."
source ./wine-env.sh
test -f "$base/.ready-0.1.0-beta"
test -s "$WINEPREFIX/drive_c/Program Files (x86)/Steam/Steam.exe"
test ! -e "$base/runtime/cxwine/$cx/lib/gptk"
test ! -e "$base/runtime/cxwine/$cx/lib/dxvk"
test -s "$engine/bin/i.dylib"
test -s ./wine-sandbox.sb
test -d "$base/blocked-drive"
for drive in "$WINEPREFIX"/dosdevices/*; do
    [[ -L "$drive" ]] || continue
    if [[ "${drive##*/}" != "c:" ]]; then
        test "$(readlink "$drive")" = "$base/blocked-drive"
    fi
done
codesign --verify --strict "$engine/lib/wine/x86_64-unix/winemetal.so"
codesign --verify --strict "$engine/bin/i.dylib"
grep -Fqx '"LogPixels"=dword:000000c0' "$WINEPREFIX/system.reg"
while IFS= read -r setting; do
    case "$setting" in
        '"LogPixels"'*) ;;
        '"'*'='*) grep -Fqx "$setting" "$WINEPREFIX/user.reg" ;;
    esac
done < retina.reg
echo "First-run files and Retina settings OK"
