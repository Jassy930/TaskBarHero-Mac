#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
temp=$2
lib=$3
tar -xzf "$1" -C "$temp" dxmt-0.81/src/winemetal dxmt-0.81/src/airconv/airconv_public.h
src="$temp/dxmt-0.81/src"
patch -s -F 0 "$src/winemetal/unix/winemetal_unix.c" < transparent.patch

# Reuse DXMT's shader compiler and cache instead of rebuilding LLVM.
cp "$temp/v0.81/x86_64-unix/winemetal.so" "$temp/airconv.so"
install_name_tool -id @rpath/airconv.so "$temp/airconv.so"
codesign -fs - "$temp/airconv.so"
xcrun clang -arch x86_64 -mmacosx-version-min=15.0 -dynamiclib -ObjC -O1 \
    -I"$src/airconv" "$src/winemetal/unix/winemetal_unix.c" \
    -Wl,-install_name,@rpath/winemetal.so -Wl,-rpath,@loader_path/ \
    -Wl,-exported_symbol,___wine_unix_call_funcs -Wl,-exported_symbol,___wine_unix_call_wow64_funcs \
    "$temp/airconv.so" "$lib/winemac.so" "$lib/win32u.so" "$lib/ntdll.so" \
    -framework MetalFX -framework Metal -framework QuartzCore -framework Cocoa -framework ColorSync \
    -o "$temp/winemetal.so"
install_name_tool -change winemac.so @rpath/winemac.so -change win32u.so @rpath/win32u.so \
    -change ntdll.so @rpath/ntdll.so "$temp/winemetal.so"
codesign -fs - "$temp/winemetal.so"
codesign --verify --strict "$temp/airconv.so"
codesign --verify --strict "$temp/winemetal.so"
