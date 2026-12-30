#!/bin/bash
set -euo pipefail
umask 022
cd "$(dirname "$0")"
export COPYFILE_DISABLE=1
dest=${1:-"$HOME/Applications"}
app="$dest/Task Bar Hero Mac.app"
if [[ -e "$app" && "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist")" != io.github.taskbarhero-mac.launcher ]]; then
    echo "An unrelated app already exists at $app." >&2
    exit 1
fi
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
temp=$build
source ./packages.sh
wine_package
dxmt_package
dxmt_source
unix=wswine.bundle/lib/wine/x86_64-unix
nice -n 15 tar -xJf "$cache/$archive" -C "$build" "$unix/"{winemac,ntdll,win32u}.so
./metal.sh "$cache/dxmt-source.tar.gz" "$build" "$build/$unix"

bundle="$build/Task Bar Hero Mac.app"
res="$bundle/Contents/Resources"
mkdir -p "$res" "$bundle/Contents/MacOS" "$dest"
cp Info.plist "$bundle/Contents/"
cp setup.sh packages.sh wine-env.sh wine-sandbox.sb retina.reg "$build/winemetal.so" "$res/"
chmod 644 "$bundle/Contents/Info.plist" "$res/"*.sh "$res/"*.sb "$res/retina.reg"
chmod 755 "$res/winemetal.so"
./build-pe.sh position.c "$res/position.exe"
xcrun --sdk macosx swift icon.swift "$build/AppIcon.iconset"
iconutil -c icns "$build/AppIcon.iconset" -o "$res/AppIcon.icns"
xcrun --sdk macosx swiftc -target arm64-apple-macos15.0 -j 1 -O main.swift -o "$bundle/Contents/MacOS/TBHMac"
codesign --force --sign - "$bundle"
ditto "$bundle" "$app"
codesign --verify --deep --strict "$app"
