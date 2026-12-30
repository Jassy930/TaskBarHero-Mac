#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
source ./wine-env.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
./build-pe.sh tests/d3d11.c "$tmp/TBHCheck.exe"
./build-pe.sh position.c "$tmp/TBHPositionTest.exe" -DTEST_WINDOW
cd "$tmp"
"$wine" ./TBHCheck.exe
echo '鼠标指针、Direct3D 11.0 设备与 Present 验证通过'
"$wine" ./TBHPositionTest.exe
echo '窗口位置与大小验证通过'
