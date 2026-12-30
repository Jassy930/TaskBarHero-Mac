# Source from the installer or the release build.
cache="$HOME/Library/Caches/TBHMac"
mkdir -p "$cache"

package() {
    local url="$1" file="$cache/${3:-${1##*/}}"
    echo "Checking ${file##*/}"
    if [[ ! -s "$file" ]]; then
        curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 2 \
            --connect-timeout 20 --speed-limit 1024 --speed-time 90 "$url" -o "$temp/download"
        echo "$2  $temp/download" | shasum -a 256 -c -
        mv "$temp/download" "$file"
    else
        echo "$2  $file" | shasum -a 256 -c -
    fi
}

wine_package() {
    archive=WS12WineSikarugir10.0_8.tar.xz
    package "https://github.com/Sikarugir-App/Engines/releases/download/v1.0/$archive" \
        2a6bcf2a3bf13cddf825599b6bc1e3659cbf71e1282c6d77141a92f6ac8d4c68
}

dxmt_package() {
    package https://github.com/3Shain/dxmt/releases/download/v0.81/dxmt-v0.81.tar.gz \
        476e59eccd974c3dc74510ea8a9d8d923684414ff1a67c3c76d919cc05eccbe3
    tar -xzf "$cache/dxmt-v0.81.tar.gz" -C "$temp" v0.81/x86_64-windows v0.81/x86_64-unix
}

dxmt_source() {
    package https://codeload.github.com/3Shain/dxmt/tar.gz/refs/tags/v0.81 \
        47ca0408c2811fa2a8d61b7102ec32be75ea65393559ee73d4d54e6cfee620bc dxmt-source.tar.gz
}
