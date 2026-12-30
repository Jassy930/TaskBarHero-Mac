# Task Bar Hero Mac

[English](README.en.md) · **v0.1.0-beta** · Apple Silicon · macOS 15+

通过独立的 Windows 版 Steam 运行[正版 TBH: Task Bar Hero](https://store.steampowered.com/app/3678970/)。非官方项目。支持 Retina 2×、透明背景、透明区鼠标穿透和菜单栏启动。请用自己的 Steam 账号安装游戏。

> **安装前请看**
> 本版只有本地签名，未经 Apple Developer ID 签名和公证。macOS 可能阻止打开。请先核对来源和 SHA-256，有疑虑时选择源码构建。
> Steam 网页组件自身在测试中仍带有 `--no-sandbox`。启动器启动的 Steam、游戏和 Wine 子进程会额外使用 macOS 文件访问策略，禁止访问 `/Volumes`、`/Network` 及常见个人和凭据目录，Wine 的非 `C:` 驱动器统一指向启动器自己的空目录。该策略不是完整的 App Sandbox，安装阶段和手动运行 `setup.sh` 不在此策略内。请只访问 Steam 官方页面，外部链接用 Mac 浏览器打开。

## DMG 安装

1. 准备 Apple Silicon Mac 和 [Rosetta 2](https://support.apple.com/zh-cn/102527)。安装依赖约需下载 405 MiB，Steam 自身更新和游戏另计。
2. 将 DMG、`SHA256SUMS` 和源码 ZIP 放在同一目录，运行 `shasum -a 256 -c SHA256SUMS`。若只下载了 DMG，可用 `shasum -a 256 *.dmg` 对照清单中的对应行。
3. 打开磁盘映像，把 **Task Bar Hero Mac** 拖到「应用程序」，再从那里打开。首次启动会询问是否下载。菜单栏显示「TBH…」时正在安装，完成后会打开 Windows 版 Steam。
4. 登录 Steam，在默认库安装 TBH。如果没有弹出安装页，点「TBH → 打开游戏商店页」。安装后在菜单栏选「启动 Task Bar Hero」。

安装出错时，点「查看日志」或检查 `~/Library/Application Support/TBHMac/setup.log`。校验失败时停止安装，确认失败的文件和上游版本。缓存目录为 `~/Library/Caches/TBHMac/`。若上游替换了安装包，请使用已更新校验值的版本。

## 使用与数据

- 新环境默认开启 Retina 和游戏原生 2×，不写死显示器坐标。在测试的内屏上，970 × 892 点的窗口输出 1940 × 1784 像素。跨屏或小屏时，游戏可能调整缩放。可在游戏设置内调节。
- 透明区域可点击下方应用，菜单和战斗条的交互区域由游戏决定。「移到主屏底部」只在手动选择时移动窗口。
- 如果升级时 Windows Steam 仍在运行，可在 TBH 菜单选择「关闭 Windows Steam」，确认退出后再选择「安装运行环境」继续迁移。
- 退出启动器会保留游戏和 Steam。更新前先退出游戏和 Windows 版 Steam。已有环境保留原缩放和存档。若 Steam 提示另一台设备正在游戏，请先确认是否要中断该会话。
- 删除应用会保留数据。登录状态、游戏和存档位于 `~/Library/Application Support/TBHMac/tbh/`，请勿上传该目录。彻底卸载前请确认云同步并备份本地存档。

## 从源码构建

准备 Xcode 命令行工具和带 `rust-lld` 的 Rust 工具链。使用 macOS 默认的大小写不敏感磁盘。在源码目录执行以下命令。

```sh
./build.sh
open "$HOME/Applications/Task Bar Hero Mac.app"
```

首次打开应用会安装运行环境。若需从源码单独重建和安装 WineMetal，可在游戏与 Windows 版 Steam 退出后执行 `./setup.sh`。发布构建使用 `./release.sh`，产物写入 `dist/`。

## 验证

| 命令 | 检查内容 |
| --- | --- |
| `./tests/first-run.sh` | 新环境的安装文件和 2× 初始值，修改偏好后无需运行 |
| `./tests/check.sh` | 鼠标接口、D3D11 呈现、测试窗口定位 |
| `./tests/sandbox.sh` | macOS 文件访问策略和 Wine 启动 |
| `swift tests/alpha.swift` | 在战斗界面收起面板，检查上方透明区域和战斗条 |
| `swift tests/pointer.swift` | 按提示将鼠标移到透明区、菜单按钮和透明区，检查目标切换 |

后两项检查需要屏幕录制权限，日常运行游戏无需授予启动器该权限。升级 Wine 需复核 `include/ntuser.h` 中的 `NtUserCallHwndParam_GetWindowLongW` 编号。

启动器和自写脚本采用 [MIT](LICENSE)，DXMT 补丁沿用 LGPL-2.1-or-later。参见[第三方组件与许可](THIRD-PARTY.md)和[测试范围](RELEASE.md)。
