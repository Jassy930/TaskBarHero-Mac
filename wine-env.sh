base="$HOME/Library/Application Support/TBHMac"
engine="$base/runtime/sikarugir/wswine.bundle"
wine="$engine/bin/wine"
cx=crossover-25.1.1-wine-macos-arm
export DYLD_FALLBACK_LIBRARY_PATH="$base/runtime/cxwine/$cx/lib:/usr/lib"
export WINEPREFIX="$base/tbh" WINEDEBUG=-all WINEDLLOVERRIDES=winemenubuilder.exe=d MVK_CONFIG_LOG_LEVEL=0
