import Foundation

let prefsPath = NSString(string: "~/Library/Preferences/com.rogueamoeba.arkaudiod.plist").expandingTildeInPath
let scarlettUID = "AppleUSBAudioEngine:Focusrite:Scarlett 4i4 USB:D8GF8AE050E7CC:1,2"
let deviceName = "LC Service Send"

let prefsURL = URL(fileURLWithPath: prefsPath)
let backupURL = URL(fileURLWithPath: "\(prefsPath).backup-\(Int(Date().timeIntervalSince1970))")

try FileManager.default.copyItem(at: prefsURL, to: backupURL)

let data = try Data(contentsOf: prefsURL)
var format = PropertyListSerialization.PropertyListFormat.binary
guard var root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any] else {
    fatalError("Could not read Loopback preferences as a dictionary")
}

guard var devices = root["virtual-devices"] as? [String: Any] else {
    fatalError("Loopback preferences do not contain virtual-devices")
}

var updated = false
for key in devices.keys {
    guard var device = devices[key] as? [String: Any],
          device["name"] as? String == deviceName else {
        continue
    }

    let sourceUID = UUID().uuidString
    let scarlettDref = #"{"i":true,"od":false,"uid":"\#(scarlettUID)"}"#
    device["sources"] = [[
        "dref": scarlettDref,
        "ex": true,
        "map": [
            "input": true,
            "mappings": [
                ["dst": 1, "mc": 1, "src": 1],
                ["dst": 2, "mc": 1, "src": 1]
            ]
        ],
        "mm": "never",
        "prefs": [],
        "uid": sourceUID,
        "v": 1,
        "vn": 1
    ]]

    devices[key] = device
    updated = true
}

guard updated else {
    fatalError("Could not find Loopback virtual device named \(deviceName)")
}

root["virtual-devices"] = devices
let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
try output.write(to: prefsURL, options: .atomic)

print("Updated \(deviceName) to use Scarlett 4i4 input 1, centered to channels 1 and 2.")
print("Backup: \(backupURL.path)")
