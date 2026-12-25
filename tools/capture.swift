// Screenshots an app the way macOS really composites it, glass included.
// Usage: capture <pid> <out.png>
//
// `screencapture -l` loses native glass. ScreenCaptureKit keeps it, and lets us include only the app
// plus a backdrop we draw, so nothing else on the desktop is captured. The window is under the wallpaper, and the
// backdrop goes under the window, so neither is ever visible.
import AppKit
import ScreenCaptureKit

func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data("capture: \(message)\n".utf8))
  exit(1)
}

guard CommandLine.arguments.count == 3, let pid = pid_t(CommandLine.arguments[1]) else {
  fail("usage: capture <pid> <out.png>")
}
let out = URL(fileURLWithPath: CommandLine.arguments[2])

/// Colour with light and dark bars: glass has something to bend, and unreadable text shows up.
final class Backdrop: NSView {
  override func draw(_ dirtyRect: NSRect) {
    NSGradient(colors: [.systemIndigo, .systemTeal, .systemOrange])!.draw(in: bounds, angle: 30)
    let step = bounds.width / 12
    for i in 0..<12 {
      (i % 2 == 0 ? NSColor.white : NSColor.black).withAlphaComponent(0.45).setFill()
      NSRect(x: CGFloat(i) * step, y: 0, width: step / 2, height: bounds.height).fill()
    }
  }
}

func onScreen() async throws -> SCShareableContent {
  try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
}

@MainActor func capture() async throws {
  // The window is briefly missing while a change of desktop or a first launch settles.
  var app: [SCWindow] = []
  for _ in 0..<50 where app.isEmpty {
    app = try await onScreen().windows.filter {
      $0.owningApplication?.processID == pid && $0.frame.width > 50
    }
    if app.isEmpty { try await Task.sleep(for: .milliseconds(100)) }
  }
  guard app.allSatisfy({ $0.windowLayer < Int(CGWindowLevelForKey(.desktopWindow)) - 1 }) else {
    fail("a window is above the wallpaper, where the user can see it")
  }
  guard let first = app.first else {
    fail("process \(pid) has no window. Is the display asleep or locked?")
  }
  // A panel or the quick window alone, even if the main window is open behind it.
  if let panel = app.first(where: { $0.title != "chill" }) { app = [panel] }
  let frame = app.reduce(first.frame) { $0.union($1.frame) }.insetBy(dx: -24, dy: -24)

  // AppKit counts from the bottom left of the primary screen, ScreenCaptureKit from the top left.
  let primaryHeight = NSScreen.screens[0].frame.height
  let window = NSWindow(
    contentRect: NSRect(
      x: frame.minX, y: primaryHeight - frame.maxY, width: frame.width, height: frame.height),
    styleMask: .borderless, backing: .buffered, defer: false)
  window.contentView = Backdrop()
  window.level = NSWindow.Level(rawValue: first.windowLayer - 1)
  window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
  window.orderFrontRegardless()
  try await Task.sleep(for: .milliseconds(400))

  let content = try await onScreen()
  guard let backdrop = content.windows.first(where: { $0.windowID == window.windowNumber }),
    let display = content.displays.first(where: { $0.frame.intersects(frame) })
  else { fail("the backdrop did not appear on screen") }

  let filter = SCContentFilter(display: display, including: app + [backdrop])
  let config = SCStreamConfiguration()
  config.sourceRect = frame.offsetBy(dx: -display.frame.minX, dy: -display.frame.minY)
  config.width = Int(frame.width * CGFloat(filter.pointPixelScale))
  config.height = Int(frame.height * CGFloat(filter.pointPixelScale))
  config.showsCursor = false
  let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
  guard let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
  else { fail("could not encode the PNG") }
  try png.write(to: out)
}

if !CGPreflightScreenCaptureAccess() {
  fail("no Screen Recording permission. Grant it to your terminal in System Settings → Privacy & Security")
}
NSApplication.shared.setActivationPolicy(.accessory)
Task { @MainActor in
  do {
    try await capture()
    exit(0)
  } catch { fail("\(error)") }
}
NSApplication.shared.run()
