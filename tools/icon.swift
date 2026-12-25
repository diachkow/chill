// Draws the app's icon in every size macOS wants: three cards on a soft square. The app draws the same in `emblem`.
// Usage: icon <folder.iconset>
import AppKit

func color(_ hex: Int) -> NSColor {
  NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
}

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
    color(0xd9dbde).set()
    NSBezierPath(roundedRect: square, xRadius: side * 185 / 1024, yRadius: side * 185 / 1024).fill()
    // The cards on a square of 64, from the back to the front, counted from the top.
    let one = square.width / 64
    for (top, high, hex) in [(11.0, 24.0, 0xffffff), (18.5, 24.0, 0x8fb9e8), (26.0, 28.0, 0x1a5bab)] {
      color(hex).set()
      let card = NSRect(x: square.minX + 11 * one, y: square.maxY - (top + high) * one, width: 42 * one, height: high * one)
      NSBezierPath(roundedRect: card, xRadius: 6 * one, yRadius: 6 * one).fill()
    }
    let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
    try image.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent(name))
  }
}
