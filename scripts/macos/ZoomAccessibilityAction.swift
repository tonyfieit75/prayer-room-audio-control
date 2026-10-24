import AppKit
import ApplicationServices
import Foundation

enum ActionError: Error {
    case usage
    case zoomNotRunning
    case elementNotFound(String)
    case pressFailed(AXError)
}

func attribute(_ element: AXUIElement, _ name: CFString) -> AnyObject? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, name, &value) == .success else { return nil }
    return value as AnyObject?
}

func identifier(_ element: AXUIElement) -> String? {
    attribute(element, kAXIdentifierAttribute as CFString) as? String
}

func children(_ element: AXUIElement) -> [AXUIElement] {
    (attribute(element, kAXChildrenAttribute as CFString) as? [AXUIElement]) ?? []
}

func find(_ root: AXUIElement, identifier target: String) -> AXUIElement? {
    var queue: [AXUIElement] = [root]
    var index = 0
    while index < queue.count {
        let current = queue[index]
        index += 1
        if identifier(current) == target { return current }
        queue.append(contentsOf: children(current))
    }
    return nil
}

func zoomProcess() -> NSRunningApplication? {
    NSWorkspace.shared.runningApplications.first {
        $0.bundleIdentifier == "us.zoom.xos" || $0.localizedName == "zoom.us" || $0.localizedName == "Zoom"
    }
}

do {
    guard CommandLine.arguments.count == 3 else { throw ActionError.usage }
    let operation = CommandLine.arguments[1]
    let target = CommandLine.arguments[2]
    guard operation == "find" || operation == "press" else { throw ActionError.usage }
    guard let zoom = zoomProcess() else { throw ActionError.zoomNotRunning }

    let app = AXUIElementCreateApplication(zoom.processIdentifier)
    guard let element = find(app, identifier: target) else {
        throw ActionError.elementNotFound(target)
    }

    if operation == "press" {
        let result = AXUIElementPerformAction(element, kAXPressAction as CFString)
        guard result == .success else { throw ActionError.pressFailed(result) }
    }
    print(target)
} catch ActionError.usage {
    fputs("usage: ZoomAccessibilityAction <find|press> <AXIdentifier>\n", stderr)
    exit(64)
} catch ActionError.zoomNotRunning {
    fputs("Zoom is not running.\n", stderr)
    exit(3)
} catch ActionError.elementNotFound(let target) {
    fputs("Zoom control not found: \(target)\n", stderr)
    exit(4)
} catch ActionError.pressFailed(let error) {
    fputs("Could not press Zoom control: \(error.rawValue)\n", stderr)
    exit(5)
} catch {
    fputs("Unexpected Zoom accessibility error: \(error)\n", stderr)
    exit(6)
}
