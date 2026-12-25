// Draws the app's icon in every size macOS wants: 🧊 on a pale rounded square.
// Usage: icon <folder.iconset>
import AppKit

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
for points in [16, 32, 128, 256, 512] {
  for scale in [1, 2] {
    let pixels = points * scale
    let side = CGFloat(pixels)
    let image = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
      isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: image)
    // Apple's grid: the square takes 824 of 1024, with corners of 185.
    let square = NSRect(x: 0, y: 0, width: side, height: side).insetBy(dx: side * 100 / 1024, dy: side * 100 / 1024)
    let shape = NSBezierPath(roundedRect: square, xRadius: side * 185 / 1024, yRadius: side * 185 / 1024)
    NSGradient(starting: NSColor(srgbRed: 0.98, green: 0.99, blue: 1, alpha: 1), ending: NSColor(srgbRed: 0.84, green: 0.91, blue: 0.95, alpha: 1))!
      .draw(in: shape, angle: -90)
    let cube = NSAttributedString(string: "🧊", attributes: [.font: NSFont.systemFont(ofSize: side * 0.5)])
    let size = cube.size()
    cube.draw(at: NSPoint(x: (side - size.width) / 2, y: (side - size.height) / 2))
    let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
    try image.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent(name))
  }
}
