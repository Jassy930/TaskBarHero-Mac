import AppKit

let directory = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
func color(_ rgb: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: 1)
}
for size in [16, 32, 128, 256, 512] {
    for scale in 1...2 {
        let pixels = size * scale
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                                      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        let unit = CGFloat(pixels) / 32
        NSGraphicsContext.current!.cgContext.scaleBy(x: unit, y: unit)
        let tile = NSBezierPath(roundedRect: NSRect(x: 2, y: 2, width: 28, height: 28), xRadius: 6, yRadius: 6)
        NSGradient(starting: color(0x121a3c), ending: color(0x384aa1))!.draw(in: tile, angle: 90)
        func block(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ tint: Int) {
            color(tint).setFill()
            NSRect(x: x, y: y, width: w, height: h).fill()
        }
        block(6, 7, 20, 2, 0x57deda)
        for (y, width) in [2, 2, 4, 6, 10, 16, 10, 6, 4, 2, 2, 2].enumerated() {
            block(16 - width / 2, 12 + y, width, 1, y < 5 ? 0xff9c46 : 0xffdc68)
        }
        block(15, 16, 2, 4, 0xfffce1)
        block(22, 22, 2, 2, 0x97fcf5)
        block(8, 12, 2, 2, 0x97fcf5)
        NSGraphicsContext.current = nil
        let suffix = scale == 2 ? "@2x" : ""
        let file = "icon_\(size)x\(size)\(suffix).png"
        try bitmap.representation(using: .png, properties: [:])!.write(to: directory.appending(path: file))
    }
}
