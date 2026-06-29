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
}) else {
    print("Available CoreAudio devices:")
    for device in devices {
        print("- \(device.name) | \(device.manufacturer) | \(device.uid) | inputs=\(device.inputChannels) | outputs=\(device.outputChannels)")
    }
    fatalError("Could not find Scarlett Solo. Connect Scarlett Solo 4th Gen and try again.")
}

guard let programRecord = devices.first(where: {
    $0.name == "LC Program Record"
    && $0.inputChannels > 0
}) else {
    print("Available CoreAudio devices:")
    for device in devices {
        print("- \(device.name) | \(device.manufacturer) | \(device.uid) | inputs=\(device.inputChannels) | outputs=\(device.outputChannels)")
    }
    fatalError("Could not find LC Program Record. Run Configure-Loopback-HomeOffice.swift first.")
}

let home = FileManager.default.homeDirectoryForCurrentUser.path
let obsRoot = "\(home)/Library/Application Support/obs-studio"
let scenePath = "\(obsRoot)/basic/scenes/Prayer Room.json"
let profilePath = "\(obsRoot)/basic/profiles/Prayer Room/basic.ini"
let recordingPath = "\(home)/Movies/Le Cri Du Soir Home Office Recordings"

func backupIfExists(_ path: String) throws {
    guard FileManager.default.fileExists(atPath: path) else { return }
    let backup = "\(path).home-office-backup-\(Int(Date().timeIntervalSince1970))"
    try FileManager.default.copyItem(atPath: path, toPath: backup)
    print("Backup: \(backup)")
}

func audioSource(deviceName: String, deviceUID: String, filterName: String) -> [String: Any] {
    [
        "prev_ver": 536936450,
        "name": deviceName,
        "uuid": "4d5fd25d-e2c4-40a1-bc40-f819e3a70b01",
        "id": "coreaudio_input_capture",
        "versioned_id": "coreaudio_input_capture",
        "settings": ["device_id": deviceUID],
        "mixers": 255,
        "sync": 0,
        "flags": 2,
        "volume": 1.0,
        "balance": 0.5,
        "enabled": true,
        "muted": false,
        "push-to-mute": false,
        "push-to-mute-delay": 0,
        "push-to-talk": false,
        "push-to-talk-delay": 0,
        "filters": [
            [
                "prev_ver": 536936450,
                "name": filterName,
                "uuid": "d4fcfcf2-879e-4ca0-96b4-b57e578494ff",
                "id": "gain_filter",
                "versioned_id": "gain_filter",
                "settings": ["db": 0.0],
                "mixers": 0,
                "sync": 0,
                "flags": 0,
                "volume": 1.0,
                "balance": 0.5,
                "enabled": true,
                "muted": false,
                "push-to-mute": false,
                "push-to-mute-delay": 0,
                "push-to-talk": false,
                "push-to-talk-delay": 0,
                "hotkeys": [:],
                "deinterlace_mode": 0,
                "deinterlace_field_order": 0,
                "monitoring_type": 0,
                "private_settings": [:]
            ]
        ],
        "hotkeys": [
            "libobs.mute": [],
            "libobs.unmute": [],
            "libobs.push-to-mute": [],
            "libobs.push-to-talk": []
        ],
        "deinterlace_mode": 0,
        "deinterlace_field_order": 0,
        "monitoring_type": 0,
        "private_settings": [:]
    ]
}

try FileManager.default.createDirectory(atPath: recordingPath, withIntermediateDirectories: true)

if FileManager.default.fileExists(atPath: scenePath) {
    try backupIfExists(scenePath)
    let data = try Data(contentsOf: URL(fileURLWithPath: scenePath))
    guard var root = try JSONSerialization.jsonObject(with: data, options: [.mutableContainers]) as? [String: Any] else {
        fatalError("Could not parse OBS scene JSON: \(scenePath)")
    }
    root["AuxAudioDevice1"] = audioSource(deviceName: programRecord.name, deviceUID: programRecord.uid, filterName: "Program Mix Gain +0 dB")
    let output = try JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys])
    try output.write(to: URL(fileURLWithPath: scenePath), options: .atomic)
    print("Updated OBS Prayer Room scene audio input to LC Program Record.")
} else {
    fatalError("OBS Prayer Room scene not found: \(scenePath)")
}

if FileManager.default.fileExists(atPath: profilePath) {
    try backupIfExists(profilePath)
    var text = try String(contentsOfFile: profilePath, encoding: .utf8)
    if text.range(of: #"(?m)^SampleRate=.*$"#, options: .regularExpression) != nil {
        text = text.replacingOccurrences(of: #"(?m)^SampleRate=.*$"#, with: "SampleRate=48000", options: .regularExpression)
    }
    if text.range(of: #"(?m)^ChannelSetup=.*$"#, options: .regularExpression) != nil {
        text = text.replacingOccurrences(of: #"(?m)^ChannelSetup=.*$"#, with: "ChannelSetup=Stereo", options: .regularExpression)
    }
    if text.range(of: #"(?m)^FilePath=.*$"#, options: .regularExpression) != nil {
        text = text.replacingOccurrences(of: #"(?m)^FilePath=.*$"#, with: "FilePath=\(recordingPath)", options: .regularExpression)
    }
    try text.write(toFile: profilePath, atomically: true, encoding: .utf8)
    print("Updated OBS Prayer Room profile sample rate and recording folder.")
}

print("Detected Scarlett Solo: \(scarlettSolo.name) | \(scarlettSolo.uid)")
print("Detected OBS program mix: \(programRecord.name) | \(programRecord.uid)")
print("OBS records the Loopback program mix with a neutral +0 dB gain filter.")
