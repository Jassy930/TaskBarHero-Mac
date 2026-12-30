#!/bin/bash
set -euo pipefail
umask 077
cd "$(dirname "$0")"
source ./wine-env.sh
source ./packages.sh
steam="$WINEPREFIX/drive_c/Program Files (x86)/Steam"
marker="$base/.ready-0.1.0-beta"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
export COPYFILE_DISABLE=1

if ! /usr/bin/arch -x86_64 /usr/bin/true 2>/dev/null; then
    echo "Rosetta 2 is required." >&2
    exit 20
fi
if ps -axww -o comm= | grep -F "$engine/" | grep 'wineserver$' >/dev/null; then
    echo "Quit the Windows Steam instance and game before setup." >&2
    exit 21
fi

package "https://github.com/101arrowz/cxbuilder/releases/download/v25.1.1-c8bcb2bd/$cx.tar.gz" \
    96b751a9c1435ff0b638e9a840faae1d6df4a57e44b64cea5c6b752564298c24
wine_package
dxmt_package
if [[ -f ./metal.sh ]]; then
    dxmt_source
else
    test -s ./winemetal.so
fi
if [[ ! -s "$steam/steam.exe" && ! -s "$steam/Steam.exe" ]]; then
    package https://github.com/ip7z/7zip/releases/download/26.06/7z2606-mac.tar.xz \
        b6f17920b4240940461dac8ef4009891881ac44d2a5ead625ede2ec8472185dd
    package https://cdn.akamai.steamstatic.com/client/installer/SteamSetup.exe \
        7d3654531c32d941b8cae81c4137fc542172bfa9635f169cb392f245a0a12bcb
    tar -xJf "$cache/7z2606-mac.tar.xz" -C "$temp" 7zz
    "$temp/7zz" x -mmt=1 -bd -bso0 "-o$temp/Steam" "$cache/SteamSetup.exe" Steam.exe 'bin/*' 'public/*'
    test -s "$temp/Steam/Steam.exe"
fi

echo "Preparing Wine and Metal"
mkdir -p "$base/runtime/"{cxwine,sikarugir}
if [[ ! -s "$base/runtime/cxwine/$cx/lib/libgnutls.30.dylib" ]]; then
    nice -n 15 tar -xzf "$cache/$cx.tar.gz" -C "$temp" --exclude '*/lib/wine' \
        --exclude '*/lib/gptk' --exclude '*/lib/dxvk' "$cx/lib"
    test -s "$temp/$cx/lib/libgnutls.30.dylib"
    test ! -e "$temp/$cx/lib/gptk"
    ditto "$temp/$cx" "$base/runtime/cxwine/$cx"
fi
if [[ ! -x "$wine" ]]; then
    nice -n 15 tar -xJf "$cache/$archive" -C "$temp"
    ditto "$temp/wswine.bundle" "$engine"
fi
"$wine" --version
lib="$engine/lib/wine"
if [[ -f ./metal.sh ]]; then
    ./metal.sh "$cache/dxmt-source.tar.gz" "$temp" "$lib/x86_64-unix"
else
    cp ./winemetal.so "$temp/"
fi
mv "$temp/v0.81/x86_64-unix/winemetal.so" "$lib/x86_64-unix/airconv.so"
mv "$temp/winemetal.so" "$lib/x86_64-unix/"
mv "$temp/v0.81/x86_64-windows/"{winemetal,d3d11,d3d10core,dxgi}.dll "$lib/x86_64-windows/"

# Keep the sandboxed wineserver independent of DYLD_* environment variables.
server="$engine/bin/wineserver"
inotify="$base/runtime/cxwine/$cx/lib/libinotify.0.dylib"
if otool -L "$server" | grep -Fq '@rpath/libinotify.0.dylib'; then
    test -s "$inotify"
    cp "$inotify" "$engine/bin/i.dylib"
    /usr/bin/install_name_tool -change '@rpath/libinotify.0.dylib' '@loader_path/i.dylib' "$server"
    /usr/bin/codesign -fs - "$server" "$engine/bin/i.dylib"
elif ! otool -L "$server" | grep -Fq '@loader_path/i.dylib'; then
    echo "Unsupported wineserver libinotify dependency." >&2
    exit 1
fi

# Keep existing profiles and game preferences on upgrades.
users="$WINEPREFIX/drive_c/users"
if [[ -d "$users/crossover" && ! -e "$users/$USER" ]]; then
    ln -s crossover "$users/$USER"
fi
if [[ ! -f "$WINEPREFIX/system.reg" ]]; then
    touch "$base/.first-run"
    WINEDLLOVERRIDES="$WINEDLLOVERRIDES;mscoree,mshtml=" "$wine" wineboot -i
elif ! cmp -s "$lib/x86_64-windows/user32.dll" "$WINEPREFIX/drive_c/windows/system32/user32.dll" ||
     ! cmp -s "$lib/x86_64-windows/winemetal.dll" "$WINEPREFIX/drive_c/windows/system32/winemetal.dll"; then
    "$wine" wineboot -u
fi
if [[ -e "$base/.first-run" ]]; then
    "$wine" regedit /S "$PWD/retina.reg"
    "$engine/bin/wineserver" -w
    grep -Fq '"RetinaMode"="Y"' "$WINEPREFIX/user.reg"
    grep -Fq '"windowZoomRate_h254723900"=dword:00000003' "$WINEPREFIX/user.reg"
    unlink "$base/.first-run"
fi

# Keep the compatibility prefix's non-C drives inside the launcher directory.
blocked="$base/blocked-drive"
mkdir -p "$blocked"
for drive in "$WINEPREFIX"/dosdevices/*; do
    [[ -L "$drive" ]] || continue
    [[ "${drive##*/}" == "c:" ]] || unlink "$drive"
done
for code in {a..z}; do
    [[ "$code" == c ]] || ln -s "$blocked" "$WINEPREFIX/dosdevices/$code:"
done
if [[ -d "$temp/Steam" ]]; then
    mkdir -p "$steam"
    ditto "$temp/Steam" "$steam"
fi
test -s "$steam/steam.exe" || test -s "$steam/Steam.exe"
touch "$marker"
echo "Ready"
