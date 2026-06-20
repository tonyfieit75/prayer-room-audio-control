import Foundation

let oldApp = "/Users/tonyfieit/Downloads/Loopback.app"
let oldExe = "\(oldApp)/Contents/MacOS/Loopback"
let newApp = "/Applications/Loopback.app"
let newExe = "\(newApp)/Contents/MacOS/Loopback"

func loadPlist(_ path: String) throws -> (URL, [String: Any], PropertyListSerialization.PropertyListFormat) {
    let url = URL(fileURLWithPath: NSString(string: path).expandingTildeInPath)
    let data = try Data(contentsOf: url)
    var format = PropertyListSerialization.PropertyListFormat.binary
    guard let root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any] else {
        fatalError("Could not read plist dictionary: \(url.path)")
    }
    return (url, root, format)
}

func savePlist(_ root: [String: Any], to url: URL, format: PropertyListSerialization.PropertyListFormat) throws {
    let backup = URL(fileURLWithPath: "\(url.path).backup-\(Int(Date().timeIntervalSince1970))")
    try FileManager.default.copyItem(at: url, to: backup)
    let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
    try output.write(to: url, options: .atomic)
    print("Updated \(url.path)")
    print("Backup: \(backup.path)")
}

do {
    var (url, root, format) = try loadPlist("~/Library/Preferences/com.rogueamoeba.loopbackd.plist")
    if root["appLaunchPath"] as? String == oldExe {
        root["appLaunchPath"] = newExe
    }
    try savePlist(root, to: url, format: format)
}

do {
    var (url, root, format) = try loadPlist("~/Library/Preferences/com.rogueamoeba.arkaudiod.plist")

    if var registry = root["client-registry"] as? [[String: Any]] {
        for index in registry.indices {
            if registry[index]["path"] as? String == oldApp {
                registry[index]["path"] = newApp
            }
        }
        root["client-registry"] = registry
    }

    if var devices = root["virtual-devices"] as? [String: Any] {
        for key in devices.keys {
            guard var device = devices[key] as? [String: Any] else {
                continue
            }
            if device["notify-agent-path-hint"] as? String == oldExe {
                device["notify-agent-path-hint"] = newExe
            }
            if device["safety-agent-path-hint"] as? String == oldExe {
                device["safety-agent-path-hint"] = newExe
            }
            devices[key] = device
        }
        root["virtual-devices"] = devices
    }

    try savePlist(root, to: url, format: format)
}

print("Loopback app paths now point to /Applications/Loopback.app.")
