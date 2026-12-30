#!/bin/bash
set -eu
src=$1
exe=$2
shift 2
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
lld="$(rustc --print sysroot)/lib/rustlib/$(rustc -vV | sed -n 's/^host: //p')/bin/rust-lld"
# The two small helpers use only Win32 imports, no Windows SDK or CRT.
for dll in kernel32 user32 d3d11; do
    {
        printf 'LIBRARY %s.dll\nEXPORTS\n' "$dll"
        sed -n "s/^IMPORT($dll, [^,]*, \([^)]*\)).*/\1/p" "$src"
    } > "$out/$dll.def"
    if [[ $(wc -l < "$out/$dll.def") -gt 2 ]]; then
        "$lld" -flavor link /lib /machine:x64 "/def:$out/$dll.def" "/out:$out/$dll.lib"
    fi
done
xcrun clang --target=x86_64-pc-windows-msvc -O1 -ffreestanding -Wall -Werror "$@" -c "$src" -o "$out/test.obj"
"$lld" -flavor link /entry:mainCRTStartup /subsystem:windows /nodefaultlib "$out"/*.lib "$out/test.obj" "/out:$exe"
