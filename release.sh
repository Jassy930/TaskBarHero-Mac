#!/bin/bash
set -euo pipefail
umask 022
cd "$(dirname "$0")"
export COPYFILE_DISABLE=1
name=TaskBarHero-Mac-0.1.0-beta
out="$PWD/dist"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
image="$stage/image"
src="$stage/$name"
mkdir -p "$out" "$image/Source" "$src/tests" "$src/licenses"
cp .gitignore Info.plist LICENSE README.md README.en.md RELEASE.md THIRD-PARTY.md \
    build.sh build-pe.sh icon.swift main.swift metal.sh packages.sh position.c release.sh \
    retina.reg setup.sh transparent.patch wine-env.sh wine-sandbox.sb "$src/"
cp tests/{alpha.swift,check.sh,d3d11.c,first-run.sh,pointer.swift,sandbox.sh} "$src/tests/"
cp licenses/{DXMT.txt,LGPL-2.1.txt} "$src/licenses/"
chmod 644 "$src"/*.{md,swift,c,reg,patch,plist} "$src/"{.gitignore,LICENSE} "$src/tests/"*.{swift,c} "$src/licenses/"*.txt
chmod 644 "$src/"{packages,wine-env}.sh "$src/wine-sandbox.sb"
chmod 755 "$src/"{build,build-pe,metal,release,setup}.sh "$src/tests/"*.sh
"$src/build.sh" "$image"
(cd "$stage" && zip -Xqr "$name-source.zip" "$name")
cp "$stage/$name-source.zip" "$image/Source/"
cp "$HOME/Library/Caches/TBHMac/dxmt-source.tar.gz" "$image/Source/"
cp "$src/THIRD-PARTY.md" "$src/LICENSE" "$src/licenses/"*.txt "$image/Source/"
cp "$src/RELEASE.md" "$image/Read Me.txt"
chmod 644 "$image/Source/"* "$image/Read Me.txt"
ln -s /Applications "$image/Applications"
hdiutil create -quiet -fs HFS+ -format UDZO -volname 'Task Bar Hero Mac' -srcfolder "$image" "$stage/$name-arm64.dmg"
hdiutil verify -quiet "$stage/$name-arm64.dmg"
(cd "$stage" && shasum -a 256 "$name-arm64.dmg" "$name-source.zip" > SHA256SUMS)
mv "$stage/$name-arm64.dmg" "$stage/$name-source.zip" "$stage/SHA256SUMS" "$out/"
(cd "$out" && shasum -a 256 -c SHA256SUMS)
