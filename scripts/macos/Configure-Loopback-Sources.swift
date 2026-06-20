import Foundation

let prefsPath = NSString(string: "~/Library/Preferences/com.rogueamoeba.arkaudiod.plist").expandingTildeInPath
let scarlettDref = #"{"gid":"AppleUSBAudioEngine:Focusrite:Scarlett 4i4 USB:D8GF8AE050E7CC:","i":true,"m":"Focusrite","md":"Scarlett 4i4 USB:1235:8212","n":"Scarlett 4i4 USB","t":"usb ","uid":"AppleUSBAudioEngine:Focusrite:Scarlett 4i4 USB:D8GF8AE050E7CC:1,2"}"#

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

func rawDrefSource(_ rawDref: String, map: [String: Any]) -> [String: Any] {
    [
        "dref": rawDref,
        "ex": true,
        "map": map,
        "mm": "never",
        "prefs": [],
        "uid": UUID().uuidString,
        "v": 1,
        "vn": 1
    ]
}

func appSource(bundleID: String, name: String) -> [String: Any] {
    [
        "dref": #"{"i":false,"od":true}"#,
        "ex": false,
        "map": [
            "input": true,
            "mappings": [
                ["dst": 1, "mc": 1, "src": "left"],
                ["dst": 2, "mc": 1, "src": "right"]
            ]
        ],
        "mm": "capturing",
        "prefs": [
            #"{"bid":"\#(bundleID)","h":true,"n":"\#(name)"}"#
        ],
        "uid": UUID().uuidString,
        "v": 1,
        "vn": 1
    ]
}

let prefsURL = URL(fileURLWithPath: prefsPath)
let backupURL = URL(fileURLWithPath: "\(prefsPath).backup-\(Int(Date().timeIntervalSince1970))")
try FileManager.default.copyItem(at: prefsURL, to: backupURL)

let data = try Data(contentsOf: prefsURL)
var format = PropertyListSerialization.PropertyListFormat.binary
guard var root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any],
      var devices = root["virtual-devices"] as? [String: Any] else {
    fatalError("Could not read Loopback virtual devices")
}

var uidByName: [String: String] = [:]
for (uid, value) in devices {
    if let device = value as? [String: Any], let name = device["name"] as? String {
        uidByName[name] = uid
    }
}

for required in ["LC Service Send", "LC Program Record", "LC Zoom Return", "LC WhatsApp Return"] {
    if uidByName[required] == nil && required != "LC WhatsApp Return" {
        fatalError("Missing Loopback device: \(required)")
    }
}

let serviceUID = uidByName["LC Service Send"]!
let programUID = uidByName["LC Program Record"]!
let zoomUID = uidByName["LC Zoom Return"]!
let whatsAppUID = uidByName["LC WhatsApp Return"]

func updateDevice(_ uid: String, sources: [[String: Any]]) {
    guard var device = devices[uid] as? [String: Any] else {
        fatalError("Could not update device \(uid)")
    }
    device["sources"] = sources
    devices[uid] = device
}

updateDevice(serviceUID, sources: [
    rawDrefSource(scarlettDref, map: monoCenteredMap(source: 1)),
    appSource(bundleID: "org.videolan.vlc", name: "VLC")
])

updateDevice(programUID, sources: [
    rawDrefSource(scarlettDref, map: monoCenteredMap(source: 1)),
    appSource(bundleID: "org.videolan.vlc", name: "VLC"),
    source(uid: zoomUID, input: false, outputDevice: true, map: stereoMap())
])

updateDevice(zoomUID, sources: [
    source(uid: zoomUID, input: false, outputDevice: true, map: stereoMap())
])

if let whatsAppUID {
    updateDevice(whatsAppUID, sources: [
        source(uid: whatsAppUID, input: false, outputDevice: true, map: stereoMap())
    ])
}

root["virtual-devices"] = devices
let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
try output.write(to: prefsURL, options: .atomic)

print("Updated Loopback sources:")
print("- LC Service Send: Scarlett 4i4 input 1 + VLC")
print("- LC Program Record: Scarlett 4i4 input 1 + VLC + LC Zoom Return")
print("- LC Zoom Return: pass-thru for Zoom speaker audio")
if whatsAppUID != nil {
    print("- LC WhatsApp Return: pass-thru for WhatsApp backup audio")
}
print("Backup: \(backupURL.path)")
