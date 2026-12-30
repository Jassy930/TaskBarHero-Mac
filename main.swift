import AppKit

private let chinese = Locale.preferredLanguages.first?.hasPrefix("zh") == true
private func tr(_ zh: String, _ en: String) -> String { chinese ? zh : en }

final class Launcher: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let files = FileManager.default
    private let base = URL.applicationSupportDirectory.appending(path: "TBHMac")
    private lazy var prefix = base.appending(path: "tbh")
    private lazy var steam = prefix.appending(path: "drive_c/Program Files (x86)/Steam")
    private lazy var wine = base.appending(path: "runtime/sikarugir/wswine.bundle/bin/wine")
    private lazy var wineserver = base.appending(path: "runtime/sikarugir/wswine.bundle/bin/wineserver")
    private lazy var dosdevices = prefix.appending(path: "dosdevices")
    private lazy var blockedDrive = base.appending(path: "blocked-drive")
    private lazy var sandboxLibrary = base.appending(path: "runtime/sikarugir/wswine.bundle/bin/i.dylib")
    private lazy var cache = URL.cachesDirectory.appending(path: "TBHMac")
    private lazy var sandboxHome = base.appending(path: "home")
    private lazy var sandboxTemp = base.appending(path: "tmp")
    private lazy var sandboxProfile = Bundle.main.url(forResource: "wine-sandbox", withExtension: "sb")
    private let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let play = NSMenuItem(title: "", action: #selector(launchGame), keyEquivalent: "")
    private let closeSteamItem = NSMenuItem(title: tr("关闭 Windows Steam", "Quit Windows Steam"),
                                            action: #selector(closeSteam), keyEquivalent: "")
    private let move = NSMenuItem(title: tr("移到主屏底部", "Move to bottom of main display"),
                                  action: #selector(positionGame), keyEquivalent: "")
    private var preparing = false
    private var drivesHardened: Bool {
        guard files.fileExists(atPath: blockedDrive.path),
              let drives = try? files.contentsOfDirectory(at: dosdevices, includingPropertiesForKeys: nil)
        else { return false }
        return drives.allSatisfy { drive in
            if drive.lastPathComponent == "c:" { return true }
            return (try? files.destinationOfSymbolicLink(atPath: drive.path)) == blockedDrive.path
        }
    }
    private var ready: Bool {
        files.fileExists(atPath: base.appending(path: ".ready-0.1.0-beta").path)
        && files.isExecutableFile(atPath: wine.path)
        && files.fileExists(atPath: steam.appending(path: "steam.exe").path)
        && files.isExecutableFile(atPath: wineserver.path)
        && files.fileExists(atPath: sandboxLibrary.path)
        && drivesHardened
    }
    private var installed: Bool {
        files.fileExists(atPath: steam.appending(path: "steamapps/common/TaskbarHero/TaskBarHero.exe").path)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        status.button?.title = "TBH"
        status.button?.toolTip = "Task Bar Hero Mac · 0.1.0 beta"
        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false
        menu.addItem(play)
        menu.addItem(move)
        menu.addItem(.separator())
        menu.addItem(withTitle: tr("打开 Windows 版 Steam", "Open Windows Steam"), action: #selector(showSteam), keyEquivalent: "")
        menu.addItem(withTitle: tr("打开游戏商店页", "Open the Steam store page"), action: #selector(store), keyEquivalent: "")
        menu.addItem(closeSteamItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: tr("退出启动器", "Quit launcher"), action: #selector(quit), keyEquivalent: "q")
        for item in menu.items where !item.isSeparatorItem { item.target = self }
        status.menu = menu
        launchGame()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        launchGame()
        return true
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        play.title = preparing ? tr("正在准备运行环境…", "Preparing runtime…")
            : !ready ? tr("安装运行环境", "Set up runtime")
            : installed ? tr("启动 Task Bar Hero", "Play Task Bar Hero")
            : tr("通过 Steam 安装游戏", "Install game via Steam")
        for item in menu.items where !item.isSeparatorItem {
            item.isEnabled = !preparing && (ready || item == play || item == closeSteamItem || item.action == #selector(quit))
        }
        move.isEnabled = !preparing && ready && installed
    }

    @discardableResult
    private func alert(_ message: String, confirm: String? = nil) -> Bool {
        let alert = NSAlert()
        alert.messageText = "Task Bar Hero Mac"
        alert.informativeText = message
        if let confirm {
            alert.addButton(withTitle: confirm)
            alert.addButton(withTitle: tr("取消", "Cancel"))
        }
        NSApp.activate(ignoringOtherApps: true)
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func setup() {
        preparing = true
        guard alert(tr(
            "此非官方启动器需要 Rosetta 2，将下载约 405 MiB 的依赖和 Windows 版 Steam。请先退出这套 Windows 版 Steam 和游戏。\n\n在测试环境中，Steam 网页组件未启用沙箱。Wine 也能访问本机文件。请仅使用 Steam 官方页面，不要打开外部链接。\n\n安装期间，菜单栏会显示 TBH…。完成后自动启动 Steam。",
            "This unofficial launcher needs Rosetta 2 and downloads about 405 MiB including Windows Steam. Quit this Windows Steam instance and the game before setup.\n\nSteam web views ran without a sandbox in testing. Wine can access local files. Stay on official Steam pages and avoid external links.\n\nThe menu bar shows TBH… during setup. Steam opens when ready."),
            confirm: tr("下载并安装", "Download and install")) else { preparing = false; return }
        let task = Process()
        let log = base.appending(path: "setup.log")
        do {
            try files.createDirectory(at: base, withIntermediateDirectories: true)
            try Data().write(to: log, options: .atomic)
            let output = try FileHandle(forWritingTo: log)
            defer { try? output.close() }
            task.executableURL = URL(fileURLWithPath: "/bin/bash")
            task.currentDirectoryURL = Bundle.main.resourceURL
            task.arguments = ["./setup.sh"]
            task.environment = ["HOME": files.homeDirectoryForCurrentUser.path, "USER": NSUserName(),
                                "PATH": "/usr/bin:/bin:/usr/sbin:/sbin", "TMPDIR": files.temporaryDirectory.path]
            task.standardInput = FileHandle.nullDevice
            task.standardOutput = output
            task.standardError = output
            task.terminationHandler = { task in
                DispatchQueue.main.async {
                    self.status.button?.title = "TBH"
                    self.preparing = false
                    switch task.terminationStatus {
                    case 0 where self.ready: self.launchGame()
                    case 20: self.alert(tr("请先按 Apple 官方指引安装 Rosetta 2，再重试。",
                                           "Install Rosetta 2 using Apple’s instructions, then retry."))
                    case 21: self.alert(tr("请先退出独立的 Windows 版 Steam 和游戏，再从 TBH 菜单重试。",
                                           "Quit Windows Steam and the game, then retry from the TBH menu."))
                    default:
                        if self.alert(tr("安装失败。可在 TBH 菜单重试。", "Setup failed. Retry from the TBH menu."),
                                      confirm: tr("查看日志", "Show log")) {
                            NSWorkspace.shared.activateFileViewerSelecting([log])
                        }
                    }
                }
            }
            try task.run()
            status.button?.title = "TBH…"
        } catch {
            preparing = false
            alert(error.localizedDescription)
        }
    }

    private func run(_ arguments: [String], positioning: Bool = false, sandboxed: Bool = true) {
        guard !sandboxed || sandboxProfile != nil else {
            alert(tr("启动器缺少安全策略文件。请重新安装应用。", "The launcher is missing its security profile. Reinstall the app."))
            return
        }
        let process = Process()
        process.executableURL = sandboxed ? URL(fileURLWithPath: "/usr/bin/sandbox-exec") : wine
        let libraries = base.appending(path: "runtime/cxwine/crossover-25.1.1-wine-macos-arm/lib").path + ":/usr/lib"
        var env = ProcessInfo.processInfo.environment
        process.currentDirectoryURL = steam
        if sandboxed, let sandboxProfile {
            // macOS strips DYLD_* when starting sandbox-exec. Set Wine's FreeType path inside the sandbox.
            process.arguments = ["-D", "BASE=\(base.path)", "-D", "CACHE=\(cache.path)",
                                 "-D", "HOME_DIR=\(files.homeDirectoryForCurrentUser.path)",
                                 "-D", "RESOURCES=\(Bundle.main.resourceURL?.path ?? "")",
                                 "-f", sandboxProfile.path, "/usr/bin/env",
                                 "DYLD_FALLBACK_LIBRARY_PATH=\(libraries)", wine.path] + arguments
        } else {
            env["DYLD_FALLBACK_LIBRARY_PATH"] = libraries
            process.arguments = arguments
        }
        env["WINEPREFIX"] = prefix.path
        env["HOME"] = sandboxHome.path
        env["TMPDIR"] = sandboxTemp.path
        env["XDG_CACHE_HOME"] = cache.path
        env["WINEDEBUG"] = "-all"
        env["WINEDLLOVERRIDES"] = "winemenubuilder.exe=d"
        env["MVK_CONFIG_LOG_LEVEL"] = "0"
        process.environment = env
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        process.terminationHandler = { task in
            let code = task.terminationStatus
            if code == 0 { return }
            DispatchQueue.main.async {
                if positioning && code == 2 {
                    self.alert(tr("请先打开游戏并恢复游戏窗口。", "Start the game and restore its window first."))
                } else {
                    self.alert(tr("Wine 操作失败（\(code)）。", "Wine failed (\(code))."))
                }
            }
        }
        do {
            try files.createDirectory(at: sandboxHome, withIntermediateDirectories: true)
            try files.createDirectory(at: sandboxTemp, withIntermediateDirectories: true)
            try files.createDirectory(at: cache, withIntermediateDirectories: true)
            try process.run()
        }
        catch { alert(error.localizedDescription) }
    }

    private func openSteam(_ arguments: [String]) {
        let folder = #"C:\Program Files (x86)\Steam"#
        run(["start", "/d", folder, "/b", folder + #"\steam.exe"#, "-language", chinese ? "schinese" : "english"] + arguments)
    }

    @objc private func launchGame() {
        guard !preparing else { return }
        guard ready else { setup(); return }
        openSteam(installed ? ["-applaunch", "3678970"] : ["steam://install/3678970"])
    }

    @objc private func showSteam() { openSteam(["steam://open/main"]) }
    @objc private func store() { openSteam(["steam://store/3678970"]) }

    @objc private func closeSteam() {
        guard alert(tr("请先保存并退出游戏。确定要关闭 Windows Steam 吗？",
                       "Save and quit the game first. Quit Windows Steam now?"),
                    confirm: tr("关闭 Steam", "Quit Steam")) else { return }
        run(["taskkill", "/F", "/IM", "steam.exe", "/T"], sandboxed: false)
    }

    @objc private func positionGame() {
        guard let exe = Bundle.main.url(forResource: "position", withExtension: "exe") else {
            alert(tr("启动器缺少窗口定位程序。", "The window positioning helper is missing."))
            return
        }
        run([exe.path], positioning: true)
    }

    @objc private func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let launcher = Launcher()
app.delegate = launcher
app.run()
