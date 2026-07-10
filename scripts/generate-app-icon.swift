import AppKit

guard CommandLine.arguments.count == 2 else {
    fatalError("Usage: swift scripts/generate-app-icon.swift <output.png>")
}

let size = NSSize(width: 1024, height: 1024)
guard let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: 1024,
    pixelsHigh: 1024,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fatalError("Could not create bitmap")
}
bitmap.size = size

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

let background = NSBezierPath(rect: NSRect(origin: .zero, size: size))
NSColor(calibratedRed: 0.035, green: 0.435, blue: 0.322, alpha: 1).setFill()
background.fill()

let page = NSBezierPath(roundedRect: NSRect(x: 182, y: 150, width: 660, height: 724), xRadius: 96, yRadius: 96)
NSColor(calibratedWhite: 0.98, alpha: 1).setFill()
page.fill()

let soundPath = NSBezierPath()
soundPath.lineWidth = 42
soundPath.lineCapStyle = .round
NSColor(calibratedRed: 0.93, green: 0.33, blue: 0.22, alpha: 1).setStroke()
for index in 0..<5 {
    let x = CGFloat(332 + index * 90)
    let height = CGFloat([170, 280, 390, 280, 170][index])
    soundPath.move(to: NSPoint(x: x, y: 512 - height / 2))
    soundPath.line(to: NSPoint(x: x, y: 512 + height / 2))
}
soundPath.stroke()

NSGraphicsContext.restoreGraphicsState()

guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Could not render icon")
}
try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]), options: .atomic)
