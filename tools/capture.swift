// Screenshots an app the way macOS really composites it.
// Usage: capture <pid> <out.png>
//
// ScreenCaptureKit lets us include only the app, so nothing else on the desktop is captured. The window is under the wallpaper,
// where the user never sees it.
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

  guard let display = try await onScreen().displays.first(where: { $0.frame.intersects(frame) })
  else { fail("the window is on no display") }

  let filter = SCContentFilter(display: display, including: app)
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
