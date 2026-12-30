import AppKit
import ScreenCaptureKit

_ = NSApplication.shared
guard CGPreflightScreenCaptureAccess() else {
    print("需要屏幕录制权限来读取游戏窗口的透明度。")
    exit(1)
}
let windows = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true).windows
guard let game = windows.first(where: { $0.title == "TaskBarHero" && $0.frame.width > 0 && $0.frame.height > 0 }) else {
    print("找不到 TaskBarHero 窗口。")
    exit(1)
}
let config = SCStreamConfiguration()
let width = Int(game.frame.width), height = Int(game.frame.height)
config.width = width
config.height = height
config.showsCursor = false
config.ignoreShadowsSingleWindow = true
let image: CGImage = try await SCScreenshotManager.captureImage(
    contentFilter: SCContentFilter(desktopIndependentWindow: game), configuration: config)
var alpha = [UInt8](repeating: 0, count: width * height)
alpha.withUnsafeMutableBytes { bytes in
    let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8,
                            bytesPerRow: width, space: nil, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.alphaOnly.rawValue))!
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
}
let sky = alpha[(height * width / 8)..<(height / 2 * width)]
let strip = alpha[(height * 3 / 4 * width)...]
let clear = sky.filter { $0 == 0 }.count
let solid = strip.filter { $0 == 255 }.count
print("上方透明像素 \(clear)/\(sky.count)，下方不透明像素 \(solid)/\(strip.count)")
guard clear > sky.count / 2, solid > width else { exit(1) }
