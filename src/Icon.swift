import AppKit

let destination = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
for (name, pixels) in [("icon_16x16",16), ("icon_16x16@2x",32),
                       ("icon_32x32",32), ("icon_32x32@2x",64),
                       ("icon_128x128",128), ("icon_128x128@2x",256),
                       ("icon_256x256",256), ("icon_256x256@2x",512),
                       ("icon_512x512",512), ("icon_512x512@2x",1024)] {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                                 bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                 isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    let scale = CGFloat(pixels) / 1024
    let transform = NSAffineTransform()
    transform.scale(by: scale)
    transform.concat()
    let shape = NSBezierPath(roundedRect: NSRect(x: 70, y: 70, width: 884, height: 884), xRadius: 205, yRadius: 205)
    let gradient = NSGradient(starting: NSColor(srgbRed: 0.30, green: 0.46, blue: 0.95, alpha: 1),
                              ending: NSColor(srgbRed: 0.12, green: 0.25, blue: 0.68, alpha: 1))!
    gradient.draw(in: shape, angle: -90)
    NSColor.white.setStroke()
    let nib = NSBezierPath()
    nib.lineJoinStyle = .round
    nib.lineCapStyle = .round
    nib.lineWidth = 39
    nib.move(to: CGPoint(x: 288, y: 348))
    for (x,y) in [(372,611),(546,701),(679,568),(589,394),(288,348),(458,518)] {
        nib.line(to: CGPoint(x: x, y: y))
    }
    nib.move(to: CGPoint(x: 606, y: 761))
    nib.line(to: CGPoint(x: 739, y: 628))
    nib.move(to: CGPoint(x: 255, y: 255))
    nib.line(to: CGPoint(x: 769, y: 255))
    nib.stroke()
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: 416, y: 476, width: 84, height: 84)).fill()
    NSGraphicsContext.restoreGraphicsState()
    try bitmap.representation(using: .png, properties: [:])!.write(to: destination.appendingPathComponent(name + ".png"))
}
