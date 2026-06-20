import Foundation
import CoreAudio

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

for deviceID in deviceIDs {
    let name = stringProperty(kAudioObjectPropertyName, objectID: deviceID)
    let manufacturer = stringProperty(kAudioObjectPropertyManufacturer, objectID: deviceID)
    let uid = stringProperty(kAudioDevicePropertyDeviceUID, objectID: deviceID)
    let inputChannels = channelCount(deviceID, scope: kAudioDevicePropertyScopeInput)
    let outputChannels = channelCount(deviceID, scope: kAudioDevicePropertyScopeOutput)
    print("\(name)|\(manufacturer)|\(uid)|inputs=\(inputChannels)|outputs=\(outputChannels)")
}
