# Task Bar Hero Mac v0.1.0-beta

**Apple Silicon · macOS 15+ · Rosetta 2**
非官方启动器，使用自己的 Steam 账号安装原版。下载 DMG 后拖入「应用程序」，或用源码 ZIP 自行构建。启动器会在本机下载并校验依赖，不含游戏本体、Steam 客户端和个人数据。

- 新环境默认开启 Retina 和游戏原生 2×，支持透明背景、鼠标穿透和菜单栏启动。
- 本版仅本地签名，未经 Apple 公证。Steam 网页组件自身仍带有 `--no-sandbox`，启动器启动的 Wine 子进程另有 macOS 文件访问策略，非 `C:` 驱动器指向启动器自己的空目录，安装阶段不在该策略内。请避免打开外部链接。
- 在 M5 Pro、macOS 27、TBH 1.4.3 上验证过战斗画面、鼠标穿透和 1940 × 1784 像素输出。安装流程和文件访问策略另用两个全新目录及已校验缓存验证。尚未在第二台 Mac 上从下载到登录游玩完整复验。

## English

This unofficial launcher uses your Steam account to install the original game. Drag the app from the DMG to Applications or build the source ZIP. The launcher downloads and verifies dependencies locally. No game, Steam client or user data is bundled.

- New installations default to Retina and 2× in-game scale. Includes background transparency, click-through and menu bar controls.
- Ad-hoc signed, without Apple notarization. Steam web views still report `--no-sandbox`, while launcher-started Wine processes get an additional macOS file-access profile and non-`C:` drives point to an empty launcher-owned directory. Setup itself is outside that profile. Avoid external links.
- Battle rendering, click-through and 1940 × 1784 output were verified on M5 Pro, macOS 27 and TBH 1.4.3. Setup and the file-access profile were checked separately in two fresh directories with verified caches. A complete download-to-game walkthrough on a second Mac remains untested.
