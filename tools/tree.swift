import AppKit
guard AXIsProcessTrusted() else { print("not trusted for Accessibility"); exit(1) }
func get(_ e: AXUIElement, _ k: String) -> CFTypeRef? { var v: CFTypeRef?; return AXUIElementCopyAttributeValue(e, k as CFString, &v) == .success ? v : nil }
func dump(_ e: AXUIElement, _ d: Int) {
  let f = ["AXRole", "AXSubrole", "AXRoleDescription", "AXTitle", "AXDescription", "AXLabel", "AXValue", "AXFocused", "AXSelected"].compactMap { k in get(e, k).map { "\(k.dropFirst(2))=\($0)" } }
  print(String(repeating: "  ", count: d) + f.joined(separator: " | "))
  for c in (get(e, "AXChildren") as? [AXUIElement]) ?? [] { dump(c, d + 1) }
}
let app = AXUIElementCreateApplication(pid_t(CommandLine.arguments[1])!)
for w in (get(app, "AXWindows") as? [AXUIElement]) ?? [] { dump(w, 0) }
