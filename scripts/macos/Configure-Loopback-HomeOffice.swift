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
let devicesModelPath = NSString(string: "~/Library/Application Support/Loopback/Devices.plist").expandingTildeInPath
let devicesModelURL = URL(fileURLWithPath: devicesModelPath)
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

let legacyServiceUID = uidForDevice(named: "LC Service Send")
let legacyRecordUID = uidForDevice(named: "LC Program Record")
let legacyZoomReturnUID = uidForDevice(named: "LC Zoom Return")
let micInputChannel = 2
let micSoftwareGainDB = 0.0
let micSoftwareGain = pow(10.0, micSoftwareGainDB / 20.0)
let chromeBundleID = "com.google.Chrome"
let chromeAppName = "Google Chrome"
let chromeAppPath = "/Applications/Google Chrome.app"
let zoomBundleID = "us.zoom.xos"
let zoomAppName = "zoom.us"
let zoomAppPath = "/Applications/zoom.us.app"

func gid(from uid: String) -> String {
    guard let range = uid.range(of: ":", options: .backwards) else {
        return uid
    }
    return String(uid[..<range.lowerBound]) + ":"
}

func loopbackModelIdentifier(for device: CoreAudioDevice) -> String {
    if device.name == "Scarlett Solo 4th Gen" && device.manufacturer == "Focusrite" {
        return "Scarlett Solo 4th Gen:1235:8218"
    }
    return device.name
}

func hardwareDref(device: CoreAudioDevice, input: Bool) -> String {
    let inputText = input ? "true" : "false"
    return #"{"gid":"\#(gid(from: device.uid))","i":\#(inputText),"m":"\#(device.manufacturer)","md":"\#(loopbackModelIdentifier(for: device))","n":"\#(device.name)","t":"usb ","uid":"\#(device.uid)"}"#
}

func jsonString(_ object: Any) -> String {
    let data = try! JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])
    return String(data: data, encoding: .utf8)!
}

func hardwareReferenceData(device: CoreAudioDevice, input: Bool, channelCount: Int) -> Data {
    let payload: [String: Any] = [
        "ar": [44100, 48000, 88200, 96000, 176400, 192000],
        "as": [Any](),
        "c": channelCount,
        "hm": false,
        "hv": false,
        "l": input ? 0.001 : 0.0015,
        "m": device.manufacturer,
        "md": loopbackModelIdentifier(for: device),
        "mt": false,
        "n": device.name,
        "r": 48000,
        "ref": hardwareDref(device: device, input: input),
        "s": "",
        "sc": [1, 2],
        "t": "usb ",
        "v": 1,
        "vn": 1
    ]
    return Data("ACPDevice:\(jsonString(payload))".utf8)
}

func hardwareAudioDeviceReference(device: CoreAudioDevice, input: Bool) -> [String: Any] {
    let count = input ? max(device.inputChannels, 2) : max(device.outputChannels, 2)
    return [
        "channelCount": count,
        "device": hardwareReferenceData(device: device, input: input, channelCount: count),
        "deviceUID": device.uid,
        "hasMute": false,
        "hasVolume": false,
        "input": input,
        "name": device.name
    ]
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

func dualMonoCenteredMap(sources: [Int] = [1, 2]) -> [String: Any] {
    [
        "input": true,
        "mappings": sources.flatMap { source in
            [
                ["dst": 1, "mc": 1, "src": source],
                ["dst": 2, "mc": 1, "src": source]
            ]
        }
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

func appSource(bundleID: String, name: String, hiddenFromNormalOutput: Bool = false, enabled: Bool = true) -> [String: Any] {
    source(
        rawDref: #"{"i":false,"od":true}"#,
        map: [
            "input": true,
            "mappings": [
                ["dst": 1, "mc": 1, "src": "left"],
                ["dst": 2, "mc": 1, "src": "right"]
            ]
        ],
        muteMode: "never",
        prefs: [#"{"bid":"\#(bundleID)","h":\#(hiddenFromNormalOutput ? "true" : "false"),"n":"\#(name)"}"#],
        enabled: enabled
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

func intValue(_ value: Any?) -> Int? {
    if let value = value as? Int {
        return value
    }
    if let value = value as? NSNumber {
        return value.intValue
    }
    if let value = value as? String {
        return Int(value)
    }
    return nil
}

func boolValue(_ value: Any?) -> Bool {
    if let value = value as? Bool {
        return value
    }
    if let value = intValue(value) {
        return value != 0
    }
    return false
}

func channels(_ existing: [[String: Any]], className: String, count: Int) -> [[String: Any]] {
    var byValue: [Int: [String: Any]] = [:]
    for channel in existing {
        if let value = intValue(channel["value"]) {
            byValue[value] = channel
        }
    }

    return (1...count).map { value in
        var channel = byValue[value] ?? [:]
        channel["className"] = className
        channel["uid"] = channel["uid"] as? String ?? UUID().uuidString
        channel["value"] = value
        return channel
    }
}

func channelUID(_ subModel: [String: Any], value: Int) -> String? {
    guard let channels = subModel["channels"] as? [[String: Any]] else {
        return nil
    }
    return channels.first(where: { intValue($0["value"]) == value })?["uid"] as? String
}

func channelUID(_ subModel: [String: Any], value: String) -> String? {
    guard let channels = subModel["channels"] as? [[String: Any]] else {
        return nil
    }
    return channels.first(where: { ($0["value"] as? String) == value })?["uid"] as? String
}

func channelUIDs(_ subModel: [String: Any]) -> Set<String> {
    guard let channels = subModel["channels"] as? [[String: Any]] else {
        return []
    }
    return Set(channels.compactMap { $0["uid"] as? String })
}

func applicationChannels(_ existing: [[String: Any]]) -> [[String: Any]] {
    var byValue: [String: [String: Any]] = [:]
    for channel in existing {
        if let value = channel["value"] as? String {
            byValue[value] = channel
        }
    }

    return ["left", "right"].map { value in
        var channel = byValue[value] ?? [:]
        channel["className"] = "LBSourceChannel"
        channel["uid"] = channel["uid"] as? String ?? UUID().uuidString
        channel["value"] = value
        return channel
    }
}

func wire(sourceUID: String, targetUID: String) -> [String: Any] {
    [
        "className": "LBWire",
        "sourceUID": sourceUID,
        "targetUID": targetUID,
        "uid": UUID().uuidString
    ]
}

func refreshAudioDeviceReferences(in subModels: inout [[String: Any]], scarlett: CoreAudioDevice) {
    for index in subModels.indices {
        guard subModels[index]["audioDeviceReference"] is [String: Any] else {
            continue
        }

        let className = subModels[index]["className"] as? String ?? ""
        let existingReference = subModels[index]["audioDeviceReference"] as? [String: Any]
        let isInput = className == "LBSourceAudioDevice" || boolValue(existingReference?["input"])
        let channelClass = isInput ? "LBSourceChannel" : "LBMonitorChannel"
        let channelCount = isInput ? max(scarlett.inputChannels, 2) : max(scarlett.outputChannels, 2)
        let existingChannels = subModels[index]["channels"] as? [[String: Any]] ?? []

        subModels[index]["audioDeviceReference"] = hardwareAudioDeviceReference(device: scarlett, input: isInput)
        subModels[index]["channels"] = channels(existingChannels, className: channelClass, count: channelCount)
        subModels[index]["enabled"] = true
        subModels[index]["volumeMuted"] = false
        subModels[index]["volumeLevel"] = subModels[index]["volumeLevel"] ?? 100
    }
}

func ensureScarlettSource(in subModels: inout [[String: Any]], scarlett: CoreAudioDevice) {
    if let index = subModels.firstIndex(where: { ($0["className"] as? String) == "LBSourceAudioDevice" }) {
        var source = subModels[index]
        source["audioDeviceReference"] = hardwareAudioDeviceReference(device: scarlett, input: true)
        source["channels"] = channels(source["channels"] as? [[String: Any]] ?? [], className: "LBSourceChannel", count: max(scarlett.inputChannels, 2))
        source["collapsed"] = false
        source["enabled"] = true
        source["volumeLevel"] = 100
        source["volumeMuted"] = false
        subModels[index] = source
        return
    }

    let source: [String: Any] = [
        "audioDeviceReference": hardwareAudioDeviceReference(device: scarlett, input: true),
        "channels": channels([], className: "LBSourceChannel", count: max(scarlett.inputChannels, 2)),
        "className": "LBSourceAudioDevice",
        "collapsed": false,
        "enabled": true,
        "name": "",
        "uid": UUID().uuidString,
        "volumeLevel": 100,
        "volumeMuted": false
    ]
    let insertIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBOutputGroup" }) ?? subModels.count
    subModels.insert(source, at: insertIndex)
}

func centerScarlettInputs(in subModels: inout [[String: Any]], channels selectedChannels: [Int]) {
    guard
        let sourceIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBSourceAudioDevice" }),
        let outputIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBOutputGroup" }),
        let outputLeftUID = channelUID(subModels[outputIndex], value: 1),
        let outputRightUID = channelUID(subModels[outputIndex], value: 2)
    else {
        return
    }

    let sourceUIDs = channelUIDs(subModels[sourceIndex])
    subModels.removeAll {
        ($0["className"] as? String) == "LBWire"
        && sourceUIDs.contains($0["sourceUID"] as? String ?? "")
    }
    for channel in selectedChannels {
        guard let micUID = channelUID(subModels[sourceIndex], value: channel) else {
            continue
        }
        subModels.append(wire(sourceUID: micUID, targetUID: outputLeftUID))
        subModels.append(wire(sourceUID: micUID, targetUID: outputRightUID))
    }
}

func disableVLCApplicationSources(in subModels: inout [[String: Any]]) {
    for index in subModels.indices {
        guard
            (subModels[index]["className"] as? String) == "LBSourceApplication",
            (subModels[index]["bundleID"] as? String) == "org.videolan.vlc"
        else {
            continue
        }

        subModels[index]["enabled"] = false
        subModels[index]["volumeLevel"] = 100
        subModels[index]["volumeMuted"] = true
        subModels[index]["muteWhenCapturing"] = true
    }
}

func applicationFileReference(path: String) -> [String: Any] {
    var reference: [String: Any] = [
        "path": path,
        "pathType": "root"
    ]
    let url = URL(fileURLWithPath: path)
    if FileManager.default.fileExists(atPath: path),
       let bookmark = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil) {
        reference["bookmark"] = bookmark
    }
    return reference
}

func ensureApplicationSource(in subModels: inout [[String: Any]], bundleID: String, name: String, appPath: String, executableName: String? = nil) {
    if let index = subModels.firstIndex(where: {
        ($0["className"] as? String) == "LBSourceApplication"
        && ($0["bundleID"] as? String) == bundleID
    }) {
        var source = subModels[index]
        source["channels"] = applicationChannels(source["channels"] as? [[String: Any]] ?? [])
        source["collapsed"] = false
        source["enabled"] = true
        source["executableName"] = executableName ?? name
        source["fref"] = applicationFileReference(path: appPath)
        source["muteWhenCapturing"] = false
        source["name"] = name
        source["volumeLevel"] = 100
        source["volumeMuted"] = false
        subModels[index] = source
        return
    }

    let source: [String: Any] = [
        "bundleID": bundleID,
        "channels": applicationChannels([]),
        "className": "LBSourceApplication",
        "collapsed": false,
        "enabled": true,
        "executableName": executableName ?? name,
        "fref": applicationFileReference(path: appPath),
        "muteWhenCapturing": false,
        "name": name,
        "uid": UUID().uuidString,
        "used": Date(),
        "volumeLevel": 100,
        "volumeMuted": false
    ]
    let insertIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBSourcePassThru" })
        ?? subModels.firstIndex(where: { ($0["className"] as? String) == "LBOutputGroup" })
        ?? subModels.count
    subModels.insert(source, at: insertIndex)
}

func wireStereoApplicationSource(in subModels: inout [[String: Any]], bundleID: String) {
    guard
        let sourceIndex = subModels.firstIndex(where: {
            ($0["className"] as? String) == "LBSourceApplication"
            && ($0["bundleID"] as? String) == bundleID
        }),
        let outputIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBOutputGroup" }),
        let sourceLeftUID = channelUID(subModels[sourceIndex], value: "left"),
        let sourceRightUID = channelUID(subModels[sourceIndex], value: "right"),
        let outputLeftUID = channelUID(subModels[outputIndex], value: 1),
        let outputRightUID = channelUID(subModels[outputIndex], value: 2)
    else {
        return
    }

    let sourceUIDs = channelUIDs(subModels[sourceIndex])
    subModels.removeAll {
        ($0["className"] as? String) == "LBWire"
        && sourceUIDs.contains($0["sourceUID"] as? String ?? "")
    }
    subModels.append(wire(sourceUID: sourceLeftUID, targetUID: outputLeftUID))
    subModels.append(wire(sourceUID: sourceRightUID, targetUID: outputRightUID))
}

func wireOutputToMonitor(in subModels: inout [[String: Any]]) {
    guard
        let outputIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBOutputGroup" }),
        let monitorIndex = subModels.firstIndex(where: { ($0["className"] as? String) == "LBMonitor" }),
        let outputLeftUID = channelUID(subModels[outputIndex], value: 1),
        let outputRightUID = channelUID(subModels[outputIndex], value: 2),
        let monitorLeftUID = channelUID(subModels[monitorIndex], value: 1),
        let monitorRightUID = channelUID(subModels[monitorIndex], value: 2)
    else {
        return
    }

    let monitorUIDs = channelUIDs(subModels[monitorIndex])
    subModels.removeAll {
        ($0["className"] as? String) == "LBWire"
        && monitorUIDs.contains($0["targetUID"] as? String ?? "")
    }
    subModels.append(wire(sourceUID: outputLeftUID, targetUID: monitorLeftUID))
    subModels.append(wire(sourceUID: outputRightUID, targetUID: monitorRightUID))
}

func removeAllMonitors(in subModels: inout [[String: Any]]) {
    let monitors = subModels.filter { ($0["className"] as? String) == "LBMonitor" }
    let monitorUIDs = Set(monitors.compactMap { $0["uid"] as? String })
    let monitorChannelUIDs = Set(monitors.flatMap { channelUIDs($0) })
    subModels.removeAll { model in
        if (model["className"] as? String) == "LBMonitor" {
            return true
        }
        guard (model["className"] as? String) == "LBWire" else {
            return false
        }
        let sourceUID = model["sourceUID"] as? String ?? ""
        let targetUID = model["targetUID"] as? String ?? ""
        return monitorUIDs.contains(sourceUID)
            || monitorUIDs.contains(targetUID)
            || monitorChannelUIDs.contains(sourceUID)
            || monitorChannelUIDs.contains(targetUID)
    }
}

@discardableResult
func patchLoopbackDeviceModel(at url: URL, scarlett: CoreAudioDevice, micInputChannel: Int) throws -> URL? {
    guard FileManager.default.fileExists(atPath: url.path) else {
        print("Loopback UI model not found, skipped: \(url.path)")
        return nil
    }

    let backupURL = URL(fileURLWithPath: "\(url.path).home-office-backup-\(Int(Date().timeIntervalSince1970))")
    try FileManager.default.copyItem(at: url, to: backupURL)

    let data = try Data(contentsOf: url)
    var format = PropertyListSerialization.PropertyListFormat.binary
    guard var root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any] else {
        fatalError("Could not read Loopback UI model")
    }

    var items = root["modelItems"] as? [[String: Any]] ?? []
    for itemIndex in items.indices {
        var item = items[itemIndex]
        guard var subModels = item["patchSubModels"] as? [[String: Any]] else {
            continue
        }

        refreshAudioDeviceReferences(in: &subModels, scarlett: scarlett)

        let name = item["name"] as? String ?? ""
        if name.hasPrefix("LC ") {
            item["volumeMuted"] = false
            item["volumeLevel"] = 100
            item["enabled"] = true
        }
        if name == "LC Service Send" || name == "LC Program Record" {
            // These are send/record buses, never local listening devices. A
            // monitor here feeds the live mic back to the operator and can
            // create speaker feedback. Only LC Zoom Return may be monitored.
            removeAllMonitors(in: &subModels)
            ensureScarlettSource(in: &subModels, scarlett: scarlett)
            centerScarlettInputs(in: &subModels, channels: [micInputChannel])
            disableVLCApplicationSources(in: &subModels)
        }
        if name == "LC Program Record" {
            ensureApplicationSource(in: &subModels, bundleID: chromeBundleID, name: chromeAppName, appPath: chromeAppPath)
            wireStereoApplicationSource(in: &subModels, bundleID: chromeBundleID)
            ensureApplicationSource(in: &subModels, bundleID: zoomBundleID, name: zoomAppName, appPath: zoomAppPath, executableName: "zoom.us")
            wireStereoApplicationSource(in: &subModels, bundleID: zoomBundleID)
        }
        if name == "LC Zoom Return" {
            wireOutputToMonitor(in: &subModels)
        }

        item["patchSubModels"] = subModels
        items[itemIndex] = item
    }

    root["modelItems"] = items
    let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
    try output.write(to: url, options: .atomic)
    return backupURL
}

let soloOutputDref = hardwareDref(device: scarlettSolo, input: false)
let soloInputDref = hardwareDref(device: scarlettSolo, input: true)

virtualDevices[legacyServiceUID] = baseDevice(
    name: "LC Service Send",
    uid: legacyServiceUID,
    sources: [
        source(rawDref: soloInputDref, map: monoCenteredMap(source: micInputChannel), volume: micSoftwareGain),
        source(rawDref: loopbackDref(uid: legacyServiceUID, input: false, outputDevice: true), map: stereoInputMap())
    ]
)

virtualDevices[legacyRecordUID] = baseDevice(
    name: "LC Program Record",
    uid: legacyRecordUID,
    sources: [
        source(rawDref: soloInputDref, map: monoCenteredMap(source: micInputChannel), volume: micSoftwareGain),
        appSource(bundleID: chromeBundleID, name: chromeAppName),
        appSource(bundleID: zoomBundleID, name: zoomAppName),
        source(rawDref: loopbackDref(uid: legacyServiceUID, input: false, outputDevice: true), map: stereoInputMap()),
        source(rawDref: loopbackDref(uid: legacyZoomReturnUID, input: false, outputDevice: true), map: stereoInputMap(), volume: 0.8)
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
let devicesModelBackupURL = try patchLoopbackDeviceModel(at: devicesModelURL, scarlett: scarlettSolo, micInputChannel: micInputChannel)

print("Configured visible Loopback home-office devices:")
print("- LC Service Send: repaired to Scarlett Solo input \(micInputChannel), copied to L/R at unity gain + direct music pass-through")
print("- LC Program Record: repaired to Scarlett Solo input \(micInputChannel), copied to L/R at unity gain + Google Chrome + Zoom app + LC Service Send music + Zoom return")
print("- LC Zoom Return: repaired to Scarlett Solo outputs/headphones")
print("Detected Scarlett Solo: \(scarlettSolo.name) | \(scarlettSolo.uid)")
print("Engine backup: \(backupURL.path)")
if let devicesModelBackupURL {
    print("Loopback UI model backup: \(devicesModelBackupURL.path)")
}
print("KRK validation is still pending until the KRK monitor is connected.")
