import AppKit
import ScreenCaptureKit

_ = NSApplication.shared
guard CGPreflightScreenCaptureAccess() else {
    print("需要屏幕录制权限来定位游戏窗口。")
    exit(1)
}
let windows = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true).windows
guard let game = windows.first(where: { $0.title == "TaskBarHero" && $0.windowLayer == 3 }) else {
    print("请先进入战斗。")
    exit(1)
}
let frame = game.frame
let top = CGDisplayBounds(CGMainDisplayID()).height
for (label, interactive) in [("透明区", false), ("游戏菜单按钮", true), ("透明区", false)] {
    print("请将指针停在\(label)")
    let deadline = Date().addingTimeInterval(10)
    var hits = 0
    while hits < 3 {
        guard Date() < deadline else { print("等待\(label)命中状态超时"); exit(1) }
        let point = NSEvent.mouseLocation
        let inside = frame.contains(CGPoint(x: point.x, y: top - point.y))
        let target = NSWindow.windowNumber(at: point, belowWindowWithWindowNumber: 0)
        hits = inside && (target == Int(game.windowID)) == interactive ? hits + 1 : 0
        try await Task.sleep(for: .milliseconds(50))
    }
}
print("鼠标穿透和游戏交互切换正常")
