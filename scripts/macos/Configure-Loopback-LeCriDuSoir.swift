import Foundation

let prefsPath = NSString(string: "~/Library/Preferences/com.rogueamoeba.arkaudiod.plist").expandingTildeInPath
let appPath = "/Applications/Loopback.app"
let appExe = "\(appPath)/Contents/MacOS/Loopback"
let helperExe = "/Users/tonyfieit/Library/Application Support/Loopback/Loopback.app/Contents/MacOS/Loopback"
let scarlettUID = "AppleUSBAudioEngine:Focusrite:Scarlett 4i4 USB:D8GF8AE050E7CC:1,2"

let fixedUIDs: [String: String] = [
    "LC Service Send": "com.rogueamoeba.Loopback::F24BEDAE-6FF2-4E4C-B5F1-5F3E3136868D",
    "LC Program Record": "com.rogueamoeba.Loopback::C8D81F8A-4E5E-4E58-A002-B4878F3EA001",
    "LC Zoom Return": "com.rogueamoeba.Loopback::D5ED6F14-2D7E-49E2-A3CF-CBBA9758A002",
    "LC WhatsApp Return": "com.rogueamoeba.Loopback::A43F603C-F22F-4B95-BA77-E2F39F12A003"
]

func dref(uid: String, input: Bool, outputDevice: Bool) -> String {
    #"{"i":\#(input ? "true" : "false"),"od":\#(outputDevice ? "true" : "false"),"uid":"\#(uid)"}"#
}

func stereoMap(leftSource: Int = 1, rightSource: Int = 2) -> [String: Any] {
    [
        "input": true,
        "mappings": [
            ["dst": 1, "mc": 1, "src": leftSource],
            ["dst": 2, "mc": 1, "src": rightSource]
        ]
    ]
}

func monoCenteredMap(source: Int = 1) -> [String: Any] {
    [
        "input": true,
        "mappings": [
            ["dst": 1, "mc": 1, "src": source],
            ["dst": 2, "mc": 1, "src": source]
        ]
    ]
}

func source(uid: String, input: Bool, outputDevice: Bool, map: [String: Any]) -> [String: Any] {
    [
        "dref": dref(uid: uid, input: input, outputDevice: outputDevice),
        "ex": true,
        "map": map,
        "mm": "never",
        "prefs": [],
        "uid": UUID().uuidString,
        "v": 1,
        "vn": 1
    ]
}

func passThruSource(deviceUID: String) -> [String: Any] {
    source(uid: deviceUID, input: false, outputDevice: true, map: stereoMap())
}

func baseDevice(name: String, uid: String, icon: Any?, sources: [[String: Any]]) -> [String: Any] {
    var device: [String: Any] = [
        "channel-count": [2, 2],
        "hidden": 0,
        "latency-mode": "medium",
        "loopback-version": 3,
        "managed": 1,
        "name": name,
        "notify-agent": "com.rogueamoeba.loopbackd",
        "notify-agent-path-hint": helperExe,
        "reported-latency": [0, 0],
        "safety-agent": "com.rogueamoeba.Loopback",
        "safety-agent-path-hint": appExe,
        "safety-timeout": 1200,
        "sample-rate": 48000,
        "sources": sources,
        "uid": uid
    ]
    if let icon {
        device["icon"] = icon
    }
    return device
}

let prefsURL = URL(fileURLWithPath: prefsPath)
let backupURL = URL(fileURLWithPath: "\(prefsPath).backup-\(Int(Date().timeIntervalSince1970))")
try FileManager.default.copyItem(at: prefsURL, to: backupURL)

let data = try Data(contentsOf: prefsURL)
var format = PropertyListSerialization.PropertyListFormat.binary
guard var root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any] else {
    fatalError("Could not read Loopback preferences")
}

var devices = root["virtual-devices"] as? [String: Any] ?? [:]
let existingIcon = devices.values.compactMap { ($0 as? [String: Any])?["icon"] }.first

let serviceUID = fixedUIDs["LC Service Send"]!
let programUID = fixedUIDs["LC Program Record"]!
let zoomUID = fixedUIDs["LC Zoom Return"]!
let whatsAppUID = fixedUIDs["LC WhatsApp Return"]!

devices[serviceUID] = baseDevice(
    name: "LC Service Send",
    uid: serviceUID,
    icon: existingIcon,
    sources: [
        source(uid: scarlettUID, input: true, outputDevice: false, map: monoCenteredMap(source: 1))
    ]
)

devices[zoomUID] = baseDevice(
    name: "LC Zoom Return",
    uid: zoomUID,
    icon: existingIcon,
    sources: [passThruSource(deviceUID: zoomUID)]
)

devices[whatsAppUID] = baseDevice(
    name: "LC WhatsApp Return",
    uid: whatsAppUID,
    icon: existingIcon,
    sources: [passThruSource(deviceUID: whatsAppUID)]
)

devices[programUID] = baseDevice(
    name: "LC Program Record",
    uid: programUID,
    icon: existingIcon,
    sources: [
        source(uid: scarlettUID, input: true, outputDevice: false, map: monoCenteredMap(source: 1)),
        source(uid: zoomUID, input: false, outputDevice: true, map: stereoMap()),
        source(uid: whatsAppUID, input: false, outputDevice: true, map: stereoMap())
    ]
)

root["virtual-devices"] = devices

if var registry = root["client-registry"] as? [[String: Any]], !registry.contains(where: { $0["bundleID"] as? String == "com.rogueamoeba.Loopback" }) {
    registry.append([
        "bundleID": "com.rogueamoeba.Loopback",
        "name": "Loopback",
        "path": appPath,
        "policy": "device"
    ])
    root["client-registry"] = registry
}

let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
try output.write(to: prefsURL, options: .atomic)

print("Configured Loopback devices:")
print("- LC Service Send: Scarlett 4i4 input 1, centered")
print("- LC Program Record: Scarlett input 1 + LC Zoom Return + LC WhatsApp Return")
print("- LC Zoom Return: pass-thru device for Zoom speaker output")
print("- LC WhatsApp Return: pass-thru device for WhatsApp speaker output")
print("Backup: \(backupURL.path)")
