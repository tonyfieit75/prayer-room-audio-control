import Foundation
import CoreAudio

struct CoreAudioDevice {
    let name: String
    let manufacturer: String
    let uid: String
    let inputChannels: Int
    let outputChannels: Int
}

func property<T>(_ selector: AudioObjectPropertySelector, objectID: AudioObjectID, scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal, element: AudioObjectPropertyElement = kAudioObjectPropertyElementMain, as type: T.Type) -> T? {
    var address = AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: element)
    var size = UInt32(MemoryLayout<T>.size)
    var value = unsafeBitCast(0, to: T.self)
    let status = AudioObjectGetPropertyData(objectID, &address, 0, nil, &size, &value)
    return status == noErr ? value : nil
}

func stringProperty(_ selector: AudioObjectPropertySelector, objectID: AudioObjectID) -> String {
    guard let cfString: CFString = property(selector, objectID: objectID, as: CFString.self) else {
        return ""
    }
    return cfString as String
}

func channelCount(_ deviceID: AudioDeviceID, scope: AudioObjectPropertyScope) -> Int {
    var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyStreamConfiguration, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(deviceID, &address, 0, nil, &size) == noErr else {
        return 0
    }
    let bufferList = UnsafeMutablePointer<AudioBufferList>.allocate(capacity: Int(size))
    defer { bufferList.deallocate() }
    guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, bufferList) == noErr else {
        return 0
    }
    let buffers = UnsafeMutableAudioBufferListPointer(bufferList)
    return buffers.reduce(0) { $0 + Int($1.mNumberChannels) }
}

func coreAudioDevices() -> [CoreAudioDevice] {
    var address = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDevices, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size) == noErr else {
        fatalError("Could not read CoreAudio device list size")
    }

    let count = Int(size) / MemoryLayout<AudioDeviceID>.size
    var deviceIDs = Array(repeating: AudioDeviceID(), count: count)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &deviceIDs) == noErr else {
        fatalError("Could not read CoreAudio device list")
    }

    return deviceIDs.map { deviceID in
        CoreAudioDevice(
            name: stringProperty(kAudioObjectPropertyName, objectID: deviceID),
            manufacturer: stringProperty(kAudioObjectPropertyManufacturer, objectID: deviceID),
            uid: stringProperty(kAudioDevicePropertyDeviceUID, objectID: deviceID),
            inputChannels: channelCount(deviceID, scope: kAudioDevicePropertyScopeInput),
            outputChannels: channelCount(deviceID, scope: kAudioDevicePropertyScopeOutput)
        )
    }
}

let devices = coreAudioDevices()
guard let scarlettSolo = devices.first(where: {
    $0.name.localizedCaseInsensitiveContains("Scarlett Solo")
    && $0.manufacturer.localizedCaseInsensitiveContains("Focusrite")
    && $0.inputChannels > 0
    && $0.outputChannels > 0
}) else {
    print("Available CoreAudio devices:")
    for device in devices {
        print("- \(device.name) | \(device.manufacturer) | \(device.uid) | inputs=\(device.inputChannels) | outputs=\(device.outputChannels)")
    }
    fatalError("Could not find Scarlett Solo. Connect Scarlett Solo 4th Gen and try again.")
}

let prefsPath = NSString(string: "~/Library/Preferences/com.rogueamoeba.arkaudiod.plist").expandingTildeInPath
let prefsURL = URL(fileURLWithPath: prefsPath)
let backupURL = URL(fileURLWithPath: "\(prefsPath).home-office-backup-\(Int(Date().timeIntervalSince1970))")
try FileManager.default.copyItem(at: prefsURL, to: backupURL)

let data = try Data(contentsOf: prefsURL)
var format = PropertyListSerialization.PropertyListFormat.binary
guard var root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any] else {
    fatalError("Could not read Loopback preferences")
}

var virtualDevices = root["virtual-devices"] as? [String: Any] ?? [:]
let existingIcon = virtualDevices.values.compactMap { ($0 as? [String: Any])?["icon"] }.first
let appPath = "/Applications/Loopback.app"
let appExe = "\(appPath)/Contents/MacOS/Loopback"
let helperExe = "/Users/tonyfieit/Library/Application Support/Loopback/Loopback.app/Contents/MacOS/Loopback"

func uidForDevice(named name: String) -> String {
    for (uid, value) in virtualDevices {
        if let device = value as? [String: Any], device["name"] as? String == name {
            return uid
        }
    }
    return "com.rogueamoeba.Loopback::\(UUID().uuidString)"
}

let zoomMicUID = uidForDevice(named: "LCS Zoom Mic + Program")
let recordMixUID = uidForDevice(named: "LCS Record Mix")
let zoomReturnUID = uidForDevice(named: "LCS Zoom Return")
let krkMonitorUID = uidForDevice(named: "LCS KRK Mono Monitor")
let legacyServiceUID = uidForDevice(named: "LC Service Send")
let legacyRecordUID = uidForDevice(named: "LC Program Record")
let legacyZoomReturnUID = uidForDevice(named: "LC Zoom Return")
let micInputChannel = 2

func gid(from uid: String) -> String {
    guard let range = uid.range(of: ":", options: .backwards) else {
        return uid
    }
    return String(uid[..<range.lowerBound]) + ":"
}

func hardwareDref(device: CoreAudioDevice, input: Bool) -> String {
    let inputText = input ? "true" : "false"
    return #"{"gid":"\#(gid(from: device.uid))","i":\#(inputText),"m":"\#(device.manufacturer)","md":"\#(device.name)","n":"\#(device.name)","t":"usb ","uid":"\#(device.uid)"}"#
}

func loopbackDref(uid: String, input: Bool, outputDevice: Bool) -> String {
    #"{"i":\#(input ? "true" : "false"),"od":\#(outputDevice ? "true" : "false"),"uid":"\#(uid)"}"#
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

func stereoInputMap(leftSource: Int = 1, rightSource: Int = 2) -> [String: Any] {
    [
        "input": true,
        "mappings": [
            ["dst": 1, "mc": 1, "src": leftSource],
            ["dst": 2, "mc": 1, "src": rightSource]
        ]
    ]
}

func stereoOutputMap() -> [String: Any] {
    [
        "input": false,
        "mappings": [
            ["dst": 1, "mc": 1, "src": 1],
            ["dst": 2, "mc": 1, "src": 2]
        ]
    ]
}

func monoOutputLeftMap() -> [String: Any] {
    [
        "input": false,
        "mappings": [
            ["dst": 1, "mc": 1, "src": 1],
            ["dst": 1, "mc": 1, "src": 2]
        ]
    ]
}

func source(rawDref: String, map: [String: Any], muteMode: String = "never", prefs: [String] = [], enabled: Bool = true, volume: Double = 1.0) -> [String: Any] {
    [
        "dref": rawDref,
        "ex": enabled,
        "map": map,
        "mm": muteMode,
        "prefs": prefs,
        "uid": UUID().uuidString,
        "v": volume,
        "vn": 1
    ]
}

func appSource(bundleID: String, name: String, hiddenFromNormalOutput: Bool = false) -> [String: Any] {
    source(
        rawDref: #"{"i":false,"od":true}"#,
        map: [
            "input": true,
            "mappings": [
                ["dst": 1, "mc": 1, "src": "left"],
                ["dst": 2, "mc": 1, "src": "right"]
            ]
        ],
        muteMode: "capturing",
        prefs: [#"{"bid":"\#(bundleID)","h":\#(hiddenFromNormalOutput ? "true" : "false"),"n":"\#(name)"}"#],
        enabled: false
    )
}

func player(rawDref: String, map: [String: Any]) -> [String: Any] {
    [
        "dref": rawDref,
        "map": map,
        "rm": "active",
        "sync": 0,
        "uid": UUID().uuidString,
        "v": 1,
        "vn": 1
    ]
}

func baseDevice(name: String, uid: String, sources: [[String: Any]], players: [[String: Any]] = []) -> [String: Any] {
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
        "safety-timeout": 0,
        "sample-rate": 48000,
        "sources": sources,
        "uid": uid
    ]
    if !players.isEmpty {
        device["players"] = players
    }
    if let existingIcon {
        device["icon"] = existingIcon
    }
    return device
}

let soloInputDref = hardwareDref(device: scarlettSolo, input: true)
let soloOutputDref = hardwareDref(device: scarlettSolo, input: false)

virtualDevices[zoomMicUID] = baseDevice(
    name: "LCS Zoom Mic + Program",
    uid: zoomMicUID,
    sources: [
        source(rawDref: soloInputDref, map: monoCenteredMap(source: micInputChannel)),
        appSource(bundleID: "org.videolan.vlc", name: "VLC", hiddenFromNormalOutput: false)
    ]
)

virtualDevices[recordMixUID] = baseDevice(
    name: "LCS Record Mix",
    uid: recordMixUID,
    sources: [
        source(rawDref: soloInputDref, map: monoCenteredMap(source: micInputChannel)),
        appSource(bundleID: "org.videolan.vlc", name: "VLC", hiddenFromNormalOutput: false),
        source(rawDref: loopbackDref(uid: zoomReturnUID, input: false, outputDevice: true), map: stereoInputMap())
    ]
)

virtualDevices[zoomReturnUID] = baseDevice(
    name: "LCS Zoom Return",
    uid: zoomReturnUID,
    sources: [
        source(rawDref: loopbackDref(uid: zoomReturnUID, input: false, outputDevice: true), map: stereoInputMap(), volume: 0.8)
    ],
    players: [
        player(rawDref: soloOutputDref, map: stereoOutputMap())
    ]
)

virtualDevices[krkMonitorUID] = baseDevice(
    name: "LCS KRK Mono Monitor",
    uid: krkMonitorUID,
    sources: [
        source(rawDref: loopbackDref(uid: krkMonitorUID, input: false, outputDevice: true), map: stereoInputMap())
    ],
    players: [
        player(rawDref: soloOutputDref, map: monoOutputLeftMap())
    ]
)

virtualDevices[legacyServiceUID] = baseDevice(
    name: "LC Service Send",
    uid: legacyServiceUID,
    sources: [
        source(rawDref: soloInputDref, map: monoCenteredMap(source: micInputChannel)),
        appSource(bundleID: "org.videolan.vlc", name: "VLC", hiddenFromNormalOutput: false)
    ]
)

virtualDevices[legacyRecordUID] = baseDevice(
    name: "LC Program Record",
    uid: legacyRecordUID,
    sources: [
        source(rawDref: soloInputDref, map: monoCenteredMap(source: micInputChannel)),
        appSource(bundleID: "org.videolan.vlc", name: "VLC", hiddenFromNormalOutput: false),
        source(rawDref: loopbackDref(uid: legacyZoomReturnUID, input: false, outputDevice: true), map: stereoInputMap())
    ]
)

virtualDevices[legacyZoomReturnUID] = baseDevice(
    name: "LC Zoom Return",
    uid: legacyZoomReturnUID,
    sources: [
        source(rawDref: loopbackDref(uid: legacyZoomReturnUID, input: false, outputDevice: true), map: stereoInputMap(), volume: 0.8)
    ],
    players: [
        player(rawDref: soloOutputDref, map: stereoOutputMap())
    ]
)

root["virtual-devices"] = virtualDevices

if var registry = root["client-registry"] as? [[String: Any]] {
    if !registry.contains(where: { $0["bundleID"] as? String == "com.rogueamoeba.Loopback" }) {
        registry.append([
            "bundleID": "com.rogueamoeba.Loopback",
            "name": "Loopback",
            "path": appPath,
            "policy": "device"
        ])
    }
    root["client-registry"] = registry
}

let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
try output.write(to: prefsURL, options: .atomic)

print("Configured Loopback home-office devices:")
print("- LCS Zoom Mic + Program: Scarlett Solo input \(micInputChannel) centered + optional VLC")
print("- LCS Record Mix: Scarlett Solo input \(micInputChannel) centered + optional VLC + LCS Zoom Return")
print("- LCS Zoom Return: Zoom speaker return monitored to Scarlett Solo outputs/headphones")
print("- LCS KRK Mono Monitor: stereo playback summed to Scarlett Solo output L")
print("- LC Service Send: repaired to Scarlett Solo input \(micInputChannel) + VLC")
print("- LC Program Record: repaired to Scarlett Solo input \(micInputChannel) + VLC + LC Zoom Return")
print("- LC Zoom Return: repaired to Scarlett Solo outputs/headphones")
print("Detected Scarlett Solo: \(scarlettSolo.name) | \(scarlettSolo.uid)")
print("Backup: \(backupURL.path)")
print("KRK validation is still pending until the KRK monitor is connected.")
