# Third-party notices

Task Bar Hero Mac is an independent compatibility launcher. Task Bar Hero, Steam and Apple names belong to their respective owners. No endorsement is implied.

## Included WineMetal component

[DXMT v0.81](https://github.com/3Shain/dxmt/tree/v0.81) is copyright © 2023–2026 Feifan He for CodeWeavers. See [DXMT's notice](licenses/DXMT.txt) and the [GNU LGPL version 2.1](licenses/LGPL-2.1.txt). DXMT and the changes in `transparent.patch` are licensed under LGPL-2.1-or-later.

On 2026-12-29 and 2026-12-30, the launcher contributors modified the Unix side of WineMetal to retain per-pixel alpha and mirror the game's mouse pass-through flag on the macOS window. The DMG includes the resulting `winemetal.so`. Its corresponding source is in the adjacent Source folder, including the upstream source archive, patch, license and build scripts. The source repository also pins the [upstream archive](https://codeload.github.com/3Shain/dxmt/tar.gz/refs/tags/v0.81) in `packages.sh`.

To rebuild or replace the library, extract the launcher source archive, put `dxmt-source.tar.gz` from the DMG in `~/Library/Caches/TBHMac/`, edit `transparent.patch`, then run `./build.sh`. To install the modified library into an existing runtime, quit Windows Steam and the game and run `./setup.sh` from the modified source tree. This keeps the independent Steam library. You may modify and debug the LGPL component as permitted by its license.

## Downloaded at installation

- [Sikarugir Wine 10.0 revision 8](https://github.com/Sikarugir-App/Engines/releases/tag/v1.0) runs the Windows client. See [Wine's license](https://github.com/wine-mirror/wine/blob/wine-10.0/LICENSE).
- [CXBuilder](https://github.com/101arrowz/cxbuilder/tree/v25.1.1-c8bcb2bd) supplies support libraries. The upstream download contains additional components with separate terms. Setup omits GPTK, DXVK and the bundled Wine tree during extraction.
- [DXMT v0.81 release](https://github.com/3Shain/dxmt/releases/tag/v0.81) provides the Windows DLLs and shader compiler used by WineMetal.
- [7-Zip 26.06](https://github.com/ip7z/7zip/releases/tag/26.06) extracts the [Steam bootstrap installer](https://cdn.akamai.steamstatic.com/client/installer/SteamSetup.exe). See [7-Zip's license](https://www.7-zip.org/license.txt).
- Steam and the game remain subject to the [Steam Subscriber Agreement](https://store.steampowered.com/subscriber_agreement/) and applicable game terms. Users install [TBH on Steam](https://store.steampowered.com/app/3678970/) with their own accounts.

The launcher does not distribute the game, Valve's installer, user data, an entire Wine runtime or Apple D3DMetal.
