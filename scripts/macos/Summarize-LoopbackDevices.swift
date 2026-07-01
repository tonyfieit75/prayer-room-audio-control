import Foundation

let prefsPath = NSString(string: "~/Library/Preferences/com.rogueamoeba.arkaudiod.plist").expandingTildeInPath
let data = try Data(contentsOf: URL(fileURLWithPath: prefsPath))
var format = PropertyListSerialization.PropertyListFormat.binary
let root = try PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any]
let devices = root?["virtual-devices"] as? [String: Any] ?? [:]

for (_, value) in devices {
    guard let device = value as? [String: Any],
          let name = device["name"] as? String,
          name.hasPrefix("LC") else {
        continue
    }
    let sources = device["sources"] as? [[String: Any]] ?? []
    print("\(name): \(sources.count) source(s)")
    for source in sources {
        let dref = source["dref"] as? String ?? "unknown"
        let prefs = source["prefs"] as? [String] ?? []
        if let appPrefs = prefs.first {
            print("  - app: \(appPrefs)")
        } else {
            print("  - \(dref)")
        }

        if let uid = device["uid"] as? String,
           dref.contains(#""uid":"\#(uid)""#) {
            if name == "LC Service Send" || name == "LC Program Record" {
                print("    pass-through source for direct music/app audio")
            } else if !name.contains("Zoom Return"),
                      !name.contains("WhatsApp Return"),
                      !name.contains("KRK Mono Monitor") {
                print("    WARNING: this device may be feeding itself. Review this route.")
            }
        }
    }
}
