import AppKit
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: 1024, height: 1024)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let bg = NSBezierPath(roundedRect: NSRect(x: 72, y: 72, width: 880, height: 880), xRadius: 200, yRadius: 200)
let gradient = NSGradient(starting: NSColor(calibratedRed: 0.12, green: 0.25, blue: 0.65, alpha: 1), ending: NSColor(calibratedRed: 0.10, green: 0.65, blue: 0.75, alpha: 1))!
gradient.draw(in: bg, angle: -45)
let tail = NSBezierPath()
tail.move(to: NSPoint(x: 325, y: 350))
tail.line(to: NSPoint(x: 265, y: 240))
tail.line(to: NSPoint(x: 480, y: 340))
tail.close()
NSColor.white.setFill()
tail.fill()
NSBezierPath(roundedRect: NSRect(x: 220, y: 315, width: 584, height: 415), xRadius: 140, yRadius: 140).fill()
NSColor(calibratedRed: 0.12, green: 0.36, blue: 0.65, alpha: 1).setFill()
for (i, h) in [90, 170, 240, 170, 90].enumerated() {
    NSBezierPath(roundedRect: NSRect(x: CGFloat(310 + i * 90), y: CGFloat(522 - h / 2), width: 40, height: CGFloat(h)), xRadius: 20, yRadius: 20).fill()
}
NSGraphicsContext.restoreGraphicsState()
let data = rep.representation(using: .png, properties: [:])!
try data.write(to: URL(fileURLWithPath: "Assets/AppIcon.png"))
