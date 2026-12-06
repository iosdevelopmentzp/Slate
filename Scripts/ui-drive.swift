import AppKit
import ApplicationServices
import ImageIO
import ScreenCaptureKit
import UniformTypeIdentifiers

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

func attribute(_ element: AXUIElement, _ name: String) -> AnyObject? {
    var value: AnyObject?
    guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
    return value
}

func text(_ element: AXUIElement, _ name: String) -> String {
    attribute(element, name) as? String ?? ""
}

func children(_ element: AXUIElement) -> [AXUIElement] {
    attribute(element, kAXChildrenAttribute) as? [AXUIElement] ?? []
}

func frame(_ element: AXUIElement) -> CGRect? {
    guard let position = attribute(element, kAXPositionAttribute), let size = attribute(element, kAXSizeAttribute) else { return nil }
    var point = CGPoint.zero
    var extent = CGSize.zero
    AXValueGetValue(position as! AXValue, .cgPoint, &point)
    AXValueGetValue(size as! AXValue, .cgSize, &extent)
    return CGRect(origin: point, size: extent)
}

func labels(_ element: AXUIElement) -> [String] {
    [kAXDescriptionAttribute, kAXTitleAttribute, kAXValueAttribute, kAXPlaceholderValueAttribute, kAXIdentifierAttribute, kAXHelpAttribute]
        .map { text(element, $0) }
        .filter { $0.isEmpty == false }
}

var seen: Set<AXUIElement> = []
let maximumNodes = 8000

func walk(_ root: AXUIElement, depth: Int = 0, limit: Int = 40, visit: (AXUIElement, Int) -> Bool) -> Bool {
    guard seen.count < maximumNodes, seen.insert(root).inserted else { return false }
    if visit(root, depth) { return true }
    guard depth < limit else { return false }
    for child in children(root) {
        if walk(child, depth: depth + 1, limit: limit, visit: visit) { return true }
    }
    return false
}

func roots(_ app: AXUIElement) -> [AXUIElement] {
    attribute(app, kAXWindowsAttribute) as? [AXUIElement] ?? []
}

func find(_ app: AXUIElement, _ wanted: String, role: String? = nil) -> AXUIElement? {
    var exact: AXUIElement?
    var partial: AXUIElement?
    seen = []
    for window in roots(app) {
        _ = walk(window) { element, _ in
            if let role, text(element, kAXRoleAttribute) != role { return false }
            let found = labels(element)
            if found.contains(wanted) {
                exact = element
                return true
            }
            if partial == nil, found.contains(where: { $0.localizedCaseInsensitiveContains(wanted) }) {
                partial = element
            }
            return false
        }
        if exact != nil { break }
    }
    return exact ?? partial
}

func center(_ app: AXUIElement, _ wanted: String) -> CGPoint {
    guard let element = find(app, wanted), let rect = frame(element) else { fail("not found: \(wanted)") }
    return CGPoint(x: rect.midX, y: rect.midY)
}

func mouse(_ type: CGEventType, at point: CGPoint, button: CGMouseButton = .left, clicks: Int64 = 1) {
    guard let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: button) else { return }
    event.setIntegerValueField(.mouseEventClickState, value: clicks)
    event.post(tap: .cghidEventTap)
    usleep(40_000)
}

func click(at point: CGPoint, kind: String) {
    mouse(.mouseMoved, at: point)
    usleep(120_000)
    switch kind {
    case "right":
        mouse(.rightMouseDown, at: point, button: .right)
        mouse(.rightMouseUp, at: point, button: .right)
    case "double":
        mouse(.leftMouseDown, at: point)
        mouse(.leftMouseUp, at: point)
        mouse(.leftMouseDown, at: point, clicks: 2)
        mouse(.leftMouseUp, at: point, clicks: 2)
    default:
        mouse(.leftMouseDown, at: point)
        mouse(.leftMouseUp, at: point)
    }
}

func flags(_ names: String) -> CGEventFlags {
    var result: CGEventFlags = []
    for name in names.split(separator: ",") {
        switch name {
        case "cmd": result.insert(.maskCommand)
        case "shift": result.insert(.maskShift)
        case "alt": result.insert(.maskAlternate)
        case "ctrl": result.insert(.maskControl)
        default: break
        }
    }
    return result
}

func key(_ code: CGKeyCode, flags: CGEventFlags, pid: pid_t) {
    for down in [true, false] {
        guard let event = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down) else { continue }
        event.flags = flags
        event.postToPid(pid)
        usleep(30_000)
    }
}

func type(_ string: String, pid: pid_t) {
    for character in string {
        let units = Array(String(character).utf16)
        for down in [true, false] {
            guard let event = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: down) else { continue }
            event.keyboardSetUnicodeString(stringLength: units.count, unicodeString: units)
            event.postToPid(pid)
            usleep(15_000)
        }
    }
}

func menuItem(_ app: AXUIElement, path: [String]) -> AXUIElement {
    guard let bar = attribute(app, kAXMenuBarAttribute) else { fail("no menu bar") }
    var current = bar as! AXUIElement
    for name in path {
        var next: AXUIElement?
        for child in children(current) {
            if text(child, kAXTitleAttribute) == name {
                next = child
                break
            }
            for inner in children(child) where text(inner, kAXTitleAttribute) == name {
                next = inner
                break
            }
            if next != nil { break }
        }
        guard let next else { fail("no menu item: \(name)") }
        current = next
    }
    return current
}

func windows(of pid: pid_t, all: Bool = false) -> [[String: Any]] {
    let options: CGWindowListOption = all ? [.optionAll] : [.optionOnScreenOnly, .excludeDesktopElements]
    let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
    return list.filter { ($0[kCGWindowOwnerPID as String] as? pid_t) == pid }
}

let captureBackground = CGColor(gray: 0.5, alpha: 1)

final class CaptureResult: @unchecked Sendable {
    var isDone = false
    var problem: String?
}

func write(_ image: CGImage, to path: String) -> Bool {
    guard let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil) else { return false }
    CGImageDestinationAddImage(destination, image, nil)
    return CGImageDestinationFinalize(destination)
}

func area(of pid: pid_t) -> CGRect {
    var result = CGRect.null
    for window in windows(of: pid) {
        guard (window[kCGWindowLayer as String] as? Int ?? 0) != 25, let bounds = window[kCGWindowBounds as String] as? [String: CGFloat] else { continue }
        let rect = CGRect(x: bounds["X"] ?? 0, y: bounds["Y"] ?? 0, width: bounds["Width"] ?? 0, height: bounds["Height"] ?? 0)
        if rect.width > 4, rect.height > 4 { result = result.union(rect) }
    }
    return result
}

func shot(pid: pid_t, path: String) {
    let wanted = area(of: pid)
    guard wanted.isNull == false else { fail("no window on the screen") }
    let result = CaptureResult()
    SCShareableContent.getExcludingDesktopWindows(true, onScreenWindowsOnly: true) { content, error in
        guard let content, let target = content.applications.first(where: { $0.processID == pid }), let display = content.displays.first(where: { $0.frame.intersects(wanted) }) else {
            result.problem = error?.localizedDescription ?? "the app is not on a screen"
            result.isDone = true
            return
        }
        let visible = wanted.insetBy(dx: -12, dy: -12).intersection(display.frame)
        let filter = SCContentFilter(display: display, including: [target], exceptingWindows: [])
        let scale = CGFloat(filter.pointPixelScale)
        let configuration = SCStreamConfiguration()
        configuration.sourceRect = visible.offsetBy(dx: -display.frame.minX, dy: -display.frame.minY)
        configuration.width = Int(visible.width * scale)
        configuration.height = Int(visible.height * scale)
        configuration.showsCursor = false
        configuration.backgroundColor = captureBackground
        SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration) { image, error in
            if let image {
                if write(image, to: path) == false { result.problem = "cannot write \(path)" }
            } else {
                result.problem = error?.localizedDescription ?? "no picture"
            }
            result.isDone = true
        }
    }
    let limit = Date().addingTimeInterval(10)
    while result.isDone == false, Date() < limit {
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    }
    if result.isDone == false { fail("no answer from the screen capture") }
    if let problem = result.problem { fail(problem) }
}

func cover(path: String, shown: CGRect, hidden: CGRect) {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fail("cannot read \(path)") }
    let scale = CGFloat(image.width) / shown.width
    guard let space = CGColorSpace(name: CGColorSpace.sRGB), let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fail("cannot draw on \(path)") }
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let box = CGRect(x: (hidden.minX - shown.minX) * scale, y: CGFloat(image.height) - (hidden.maxY - shown.minY) * scale, width: hidden.width * scale, height: hidden.height * scale)
    context.setFillColor(CGColor(gray: 0.62, alpha: 1))
    context.addPath(CGPath(roundedRect: box, cornerWidth: 4 * scale, cornerHeight: 4 * scale, transform: nil))
    context.fillPath()
    guard let covered = context.makeImage(), write(covered, to: path) else { fail("cannot write \(path)") }
}

let arguments = Array(CommandLine.arguments.dropFirst())
guard let command = arguments.first else {
    fail("usage: ui-drive <screen|locked|windows|shot|cover|dump|menubar|menu|openmenu|popupitem|statusclick|press|showmenu|frame|click|hover|move|type|key|setvalue|focus|focused|front|activate> …")
}

if command == "screen" {
    let bounds = CGDisplayBounds(CGMainDisplayID())
    print("\(Int(bounds.width)) \(Int(bounds.height))")
    exit(0)
}

if command == "locked" {
    let session = CGSessionCopyCurrentDictionary() as? [String: Any]
    print(session?["CGSSessionScreenIsLocked"] as? Bool == true ? "yes" : "no")
    exit(0)
}

if command == "move" {
    guard arguments.count >= 3, let x = Double(arguments[1]), let y = Double(arguments[2]) else { fail("usage: move <x> <y>") }
    mouse(.mouseMoved, at: CGPoint(x: x, y: y))
    exit(0)
}

if command == "cover" {
    let numbers = arguments.dropFirst(2).compactMap { Double($0) }
    guard arguments.count == 10, numbers.count == 8 else { fail("usage: cover <png> <shown x y w h> <hidden x y w h>") }
    cover(path: arguments[1], shown: CGRect(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3]), hidden: CGRect(x: numbers[4], y: numbers[5], width: numbers[6], height: numbers[7]))
    exit(0)
}

guard arguments.count >= 2, let pid = pid_t(arguments[1]) else { fail("usage: ui-drive \(command) <pid> …") }
let app = AXUIElementCreateApplication(pid)
AXUIElementSetMessagingTimeout(app, 2)
let rest = Array(arguments.dropFirst(2))

switch command {
case "windows":
    for window in windows(of: pid, all: rest.first == "all") {
        let bounds = window[kCGWindowBounds as String] as? [String: CGFloat] ?? [:]
        let id = window[kCGWindowNumber as String] as? Int ?? 0
        let layer = window[kCGWindowLayer as String] as? Int ?? 0
        let name = window[kCGWindowName as String] as? String ?? ""
        print("\(id) \(layer) \(Int(bounds["X"] ?? 0)) \(Int(bounds["Y"] ?? 0)) \(Int(bounds["Width"] ?? 0)) \(Int(bounds["Height"] ?? 0)) \(name)")
    }
case "shot":
    guard let path = rest.first else { fail("usage: shot <pid> <png>") }
    shot(pid: pid, path: path)
case "dump":
    let limit = rest.first.flatMap(Int.init) ?? 14
    for window in roots(app) {
        _ = walk(window, limit: limit) { element, depth in
            let role = text(element, kAXRoleAttribute)
            let found = labels(element).map { $0.replacingOccurrences(of: "\n", with: " ").prefix(60) }.joined(separator: " | ")
            if found.isEmpty == false || role == "AXWindow" {
                print(String(repeating: "  ", count: depth) + role + "  " + found)
            }
            return false
        }
    }
case "popupitem":
    guard let wanted = rest.first else { fail("usage: popupitem <pid> <title>") }
    let mainBar = attribute(app, kAXMenuBarAttribute).map { $0 as! AXUIElement }
    var starts = children(app).filter { $0 != mainBar }
    if let extras = attribute(app, "AXExtrasMenuBar") { starts.append(extras as! AXUIElement) }
    var found: AXUIElement?
    seen = []
    for start in starts where found == nil {
        _ = walk(start) { element, _ in
            guard text(element, kAXRoleAttribute) == "AXMenuItem", text(element, kAXTitleAttribute) == wanted else { return false }
            found = element
            return true
        }
    }
    guard let found else { fail("no item in an open menu: \(wanted)") }
    let result = AXUIElementPerformAction(found, kAXPressAction as CFString)
    if result != .success { fail("cannot press \(wanted): \(result.rawValue)") }
case "statusclick":
    guard let extras = attribute(app, "AXExtrasMenuBar"), let item = children(extras as! AXUIElement).first, let rect = frame(item) else { fail("no menu bar icon") }
    click(at: CGPoint(x: rect.midX, y: rect.midY), kind: rest.first ?? "left")
    print("\(Int(rect.minX)) \(Int(rect.minY)) \(Int(rect.width)) \(Int(rect.height))")
case "menubar":
    guard let bar = attribute(app, kAXMenuBarAttribute) else { fail("no menu bar") }
    for item in children(bar as! AXUIElement) {
        let titles = children(item).flatMap { children($0) }.map { text($0, kAXTitleAttribute) }.filter { $0.isEmpty == false }
        print(text(item, kAXTitleAttribute) + ": " + titles.joined(separator: " | "))
    }
case "menu":
    let result = AXUIElementPerformAction(menuItem(app, path: rest), kAXPressAction as CFString)
    if result != .success { fail("cannot press the menu item \(rest.joined(separator: " → ")): \(result.rawValue)") }
case "openmenu":
    let item = menuItem(app, path: rest)
    AXUIElementPerformAction(item, kAXPressAction as CFString)
    usleep(400_000)
    if let menu = children(item).first, let rect = frame(menu) {
        print("\(Int(rect.minX)) \(Int(rect.minY)) \(Int(rect.width)) \(Int(rect.height))")
    }
case "press":
    guard let wanted = rest.first, let element = find(app, wanted) else { fail("not found: \(rest.first ?? "")") }
    let result = AXUIElementPerformAction(element, kAXPressAction as CFString)
    if result != .success { fail("cannot press \(wanted): \(result.rawValue)") }
case "showmenu":
    guard let wanted = rest.first, let element = find(app, wanted) else { fail("not found: \(rest.first ?? "")") }
    let result = AXUIElementPerformAction(element, kAXShowMenuAction as CFString)
    if result != .success { fail("cannot show the menu of \(wanted): \(result.rawValue)") }
case "frame":
    guard let wanted = rest.first, let element = find(app, wanted), let rect = frame(element) else { fail("not found: \(rest.first ?? "")") }
    print("\(Int(rect.minX)) \(Int(rect.minY)) \(Int(rect.width)) \(Int(rect.height))")
case "click":
    guard let wanted = rest.first else { fail("usage: click <pid> <text> [right|double]") }
    click(at: center(app, wanted), kind: rest.count > 1 ? rest[1] : "left")
case "hover":
    guard let wanted = rest.first else { fail("usage: hover <pid> <text>") }
    let point = center(app, wanted)
    mouse(.mouseMoved, at: CGPoint(x: point.x - 3, y: point.y - 3))
    mouse(.mouseMoved, at: point)
case "type":
    type(rest.joined(separator: " "), pid: pid)
case "key":
    guard let code = rest.first.flatMap(UInt16.init) else { fail("usage: key <pid> <keycode> [cmd,shift,alt,ctrl]") }
    key(code, flags: flags(rest.count > 1 ? rest[1] : ""), pid: pid)
case "setvalue":
    guard rest.count >= 2, let element = find(app, rest[0]) else { fail("not found: \(rest.first ?? "")") }
    AXUIElementSetAttributeValue(element, kAXFocusedAttribute as CFString, kCFBooleanTrue)
    let result = AXUIElementSetAttributeValue(element, kAXValueAttribute as CFString, rest[1] as CFString)
    if result != .success { fail("cannot set the value of \(rest[0]): \(result.rawValue)") }
case "focus":
    guard let wanted = rest.first, let element = find(app, wanted) else { fail("not found: \(rest.first ?? "")") }
    AXUIElementSetAttributeValue(element, kAXFocusedAttribute as CFString, kCFBooleanTrue)
case "focused":
    guard let value = attribute(app, kAXFocusedUIElementAttribute) else {
        print("none")
        break
    }
    let element = value as! AXUIElement
    print(([text(element, kAXRoleAttribute)] + labels(element).map { String($0.prefix(40)) }).joined(separator: " | "))
case "front":
    print(NSWorkspace.shared.frontmostApplication?.processIdentifier ?? 0)
case "activate":
    NSRunningApplication(processIdentifier: pid)?.activate(options: [.activateAllWindows])
    AXUIElementSetAttributeValue(app, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
    usleep(300_000)
default:
    fail("unknown command: \(command)")
}
