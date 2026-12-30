# Task Bar Hero Mac

[简体中文](README.md) · **v0.1.0-beta** · Apple Silicon · macOS 15+

An unofficial menu bar launcher for [TBH: Task Bar Hero](https://store.steampowered.com/app/3678970/). Play the Steam original with 2× Retina rendering, transparent backgrounds and mouse pass-through. Install the game with your own Steam account in a separate Windows Steam library.

> **Before installing**
> This beta is ad-hoc signed. It has no Developer ID signature or Apple notarization. macOS may block it. Check the source and SHA-256 sums, or build from source.
>
> Steam web views still ran with `--no-sandbox` in testing. Steam, the game and Wine processes started by the launcher get an additional macOS file-access profile that blocks `/Volumes`, `/Network`, common personal and credential directories, and redirects every non-`C:` Wine drive to an empty launcher-owned directory. This is not the full App Sandbox. Setup and manually running `setup.sh` are outside the profile. Use only official Steam pages and open other links in your Mac browser.

## Install the DMG

1. Use an Apple Silicon Mac with [Rosetta 2](https://support.apple.com/en-us/102527). Setup downloads about 405 MiB plus Steam updates and the game.
2. Put the DMG, source ZIP and `SHA256SUMS` together and run `shasum -a 256 -c SHA256SUMS`. With only the DMG, compare `shasum -a 256 *.dmg` to the matching line.
3. Drag **Task Bar Hero Mac** to Applications and open it there. Confirm the first-run download. The menu bar shows **TBH…** during setup, then Windows Steam opens.
4. Sign in and install TBH in the default Steam library. If the install prompt is missing, choose **TBH → Open the Steam store page**. Choose **Play Task Bar Hero** after installation.

For errors, choose **Show log** or check `~/Library/Application Support/TBHMac/setup.log`. If verification fails, check the failed package and upstream version. Downloads are cached in `~/Library/Caches/TBHMac/`. If the upstream file changed, use a launcher update with a verified checksum.

## Usage and data

- New installations enable Retina and 2× game scaling without forcing a monitor position. On the tested built-in display, a 970 × 892 point window rendered at 1940 × 1784 pixels. On smaller or mixed displays the game may adjust scaling. Use the in-game scale setting as needed.
- Transparent areas pass mouse clicks to the app underneath. TBH controls the hit regions for game buttons. **Move to bottom of main display** runs only when selected.
- If Windows Steam is still running during an upgrade, choose **Quit Windows Steam** from the TBH menu, confirm, then choose **Set up runtime** to continue the migration.
- Quitting the launcher leaves Steam and the game running. Quit both before upgrading. Setup preserves existing game preferences. Check Steam prompts before interrupting a session on another device.
- Removing the app preserves the library. Keep `~/Library/Application Support/TBHMac/tbh/` private. It contains login data, game files and saves. Before removing it, check Steam Cloud and back up local saves.

## Source build

Install Xcode Command Line Tools and a Rust toolchain with `rust-lld`. Use the default case-insensitive macOS filesystem. Run these commands in the source directory.

```sh
./build.sh
open "$HOME/Applications/Task Bar Hero Mac.app"
```

Opening the app provisions the runtime. To rebuild and install WineMetal separately, quit Windows Steam and the game and run `./setup.sh`. Run `./release.sh` to create packages in `dist/`.

## Checks

| Command | Coverage |
| --- | --- |
| `./tests/first-run.sh` | Fresh installation and 2× defaults, before customization |
| `./tests/check.sh` | Mouse API, D3D11 presentation and test window placement |
| `./tests/sandbox.sh` | macOS file-access profile and Wine launch |
| `swift tests/alpha.swift` | Transparent area and visible battle strip with menus closed |
| `swift tests/pointer.swift` | Hover over empty space, menu button, then empty space to check targeting |

Only the last two checks require screen recording permission. When changing Wine versions, verify the `NtUserCallHwndParam_GetWindowLongW` index in `include/ntuser.h`.

Original launcher code and scripts use the [MIT License](LICENSE). The DXMT patch uses LGPL-2.1-or-later. See [third-party notices](THIRD-PARTY.md) and [beta test coverage](RELEASE.md).
