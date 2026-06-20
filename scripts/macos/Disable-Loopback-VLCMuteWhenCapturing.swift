import Foundation

let prefsPath = NSString(string: "~/Library/Preferences/com.rogueamoeba.arkaudiod.plist").expandingTildeInPath
let prefsURL = URL(fileURLWithPath: prefsPath)
let backupURL = URL(fileURLWithPath: "\(prefsPath).backup-\(Int(Date().timeIntervalSince1970))")
try FileManager.default.copyItem(at: prefsURL, to: backupURL)

let data = try Data(contentsOf: prefsURL)
var format = PropertyListSerialization.PropertyListFormat.binary
guard var root = try PropertyListSerialization.propertyList(from: data, options: [.mutableContainersAndLeaves], format: &format) as? [String: Any],
      var devices = root["virtual-devices"] as? [String: Any] else {
    fatalError("Could not read Loopback virtual devices")
}

var changed = false

for deviceKey in devices.keys {
    guard var device = devices[deviceKey] as? [String: Any],
          var sources = device["sources"] as? [[String: Any]] else {
        continue
    }

    for index in sources.indices {
        guard var prefs = sources[index]["prefs"] as? [String] else {
            continue
        }

        for prefIndex in prefs.indices {
            if prefs[prefIndex].contains(#""bid":"org.videolan.vlc""#) {
                prefs[prefIndex] = #"{"bid":"org.videolan.vlc","h":false,"n":"VLC"}"#
                sources[index]["prefs"] = prefs
                changed = true
            }
        }
    }

    device["sources"] = sources
    devices[deviceKey] = device
}

root["virtual-devices"] = devices
let output = try PropertyListSerialization.data(fromPropertyList: root, format: format, options: 0)
try output.write(to: prefsURL, options: .atomic)

print(changed ? "Disabled VLC mute-when-capturing in Loopback." : "No VLC Loopback source found.")
print("Backup: \(backupURL.path)")
