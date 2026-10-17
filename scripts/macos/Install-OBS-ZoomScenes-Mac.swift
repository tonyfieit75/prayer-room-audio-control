import Foundation

let args = CommandLine.arguments
let repoRoot = FileManager.default.currentDirectoryPath
let home = FileManager.default.homeDirectoryForCurrentUser.path
let obsScenePath = "\(home)/Library/Application Support/obs-studio/basic/scenes/Prayer Room.json"
let countdownPath = "\(repoRoot)/assets/zoom-countdown.html"
let presentersRoot = "\(home)/Documents/Presenter"

func isProcessRunning(_ name: String) -> Bool {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
    process.arguments = ["-x", name]
    process.standardOutput = Pipe()
    process.standardError = Pipe()
    try? process.run()
    process.waitUntilExit()
    return process.terminationStatus == 0
}

if isProcessRunning("OBS") {
    fatalError("OBS is running. Quit OBS before installing Zoom scenes so OBS does not overwrite the scene JSON on exit.")
}

var selectedScene: String?
var presenterDay = "lundi"
var index = 1
while index < args.count {
    switch args[index] {
    case "--scene":
        index += 1
        if index < args.count { selectedScene = args[index] }
    case "--presenter-day":
        index += 1
        if index < args.count { presenterDay = args[index] }
    default:
        break
    }
    index += 1
}

let validDays = ["lundi", "mardi", "mercredi", "jeudi", "vendredi"]
if !validDays.contains(presenterDay) {
    fatalError("Unknown presenter day: \(presenterDay)")
}

let presenterPath = "\(presentersRoot)/\(presenterDay).png"
let thirteenCriPath = "\(presentersRoot)/13 jours.png"
let podcastLivePath = "\(presentersRoot)/presenter-vaincre.png"
guard FileManager.default.fileExists(atPath: countdownPath) else {
    fatalError("Countdown asset not found: \(countdownPath)")
}
guard FileManager.default.fileExists(atPath: presenterPath) else {
    fatalError("Presenter asset not found: \(presenterPath)")
}
guard FileManager.default.fileExists(atPath: thirteenCriPath) else {
    fatalError("13cri presenter asset not found: \(thirteenCriPath)")
}
guard FileManager.default.fileExists(atPath: podcastLivePath) else {
    fatalError("Podcast Live presenter asset not found: \(podcastLivePath)")
}
guard FileManager.default.fileExists(atPath: obsScenePath) else {
    fatalError("OBS Prayer Room scene not found: \(obsScenePath)")
}

func backupIfExists(_ path: String) throws {
    guard FileManager.default.fileExists(atPath: path) else { return }
    let backup = "\(path).zoom-scenes-backup-\(Int(Date().timeIntervalSince1970))"
    try FileManager.default.copyItem(atPath: path, toPath: backup)
    print("Backup: \(backup)")
}

func uuid(_ value: String) -> String { value }

func baseSource(name: String, sourceUUID: String, id: String, settings: [String: Any]) -> [String: Any] {
    [
        "prev_ver": 536936450,
        "name": name,
        "uuid": sourceUUID,
        "id": id,
        "versioned_id": id,
        "settings": settings,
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
}

func sceneItem(name: String, sourceUUID: String, id: Int) -> [String: Any] {
    [
        "name": name,
        "source_uuid": sourceUUID,
        "visible": true,
        "locked": false,
        "rot": 0.0,
        "scale_ref": ["x": 1920.0, "y": 1080.0],
        "align": 5,
        "bounds_type": 0,
        "bounds_align": 0,
        "bounds_crop": false,
        "bounds": ["x": 0.0, "y": 0.0],
        "bounds_rel": ["x": 0.0, "y": 0.0],
        "crop_left": 0,
        "crop_top": 0,
        "crop_right": 0,
        "crop_bottom": 0,
        "id": id,
        "group_item_backup": false,
        "pos": ["x": 0.0, "y": 0.0],
        "pos_rel": ["x": -1.7777777910232544, "y": -1.0],
        "scale": ["x": 1.0, "y": 1.0],
        "scale_rel": ["x": 1.0, "y": 1.0],
        "scale_filter": "lanczos",
        "blend_method": "default",
        "blend_type": "normal",
        "show_transition": ["duration": 0],
        "hide_transition": ["duration": 0],
        "private_settings": [:]
    ]
}

func sceneSource(name: String, sourceUUID: String, itemName: String, itemSourceUUID: String) -> [String: Any] {
    var source = baseSource(name: name, sourceUUID: sourceUUID, id: "scene", settings: [
        "id_counter": 1,
        "custom_size": false,
        "items": [
            sceneItem(name: itemName, sourceUUID: itemSourceUUID, id: 1)
        ]
    ])
    source["hotkeys"] = [
        "OBSBasic.SelectScene": [],
        "libobs.show_scene_item.1": [],
        "libobs.hide_scene_item.1": []
    ]
    source["canvas_uuid"] = "6c69626f-6273-4c00-9d88-c5136d61696e"
    return source
}

func sceneSource(name: String, sourceUUID: String, items: [(String, String)]) -> [String: Any] {
    let sceneItems = items.enumerated().map { index, item in
        sceneItem(name: item.0, sourceUUID: item.1, id: index + 1)
    }
    var source = baseSource(name: name, sourceUUID: sourceUUID, id: "scene", settings: [
        "id_counter": items.count,
        "custom_size": false,
        "items": sceneItems
    ])
    var hotkeys: [String: Any] = ["OBSBasic.SelectScene": []]
    for index in 1...items.count {
        hotkeys["libobs.show_scene_item.\(index)"] = []
        hotkeys["libobs.hide_scene_item.\(index)"] = []
    }
    source["hotkeys"] = hotkeys
    source["canvas_uuid"] = "6c69626f-6273-4c00-9d88-c5136d61696e"
    return source
}

let countdownURL = URL(fileURLWithPath: countdownPath).absoluteString
let countdownBrowserUUID = uuid("29ea7e58-8b3d-4694-a5c1-a3c80ddf0a10")
let countdownSceneUUID = uuid("2e66dce2-4a5e-4d5d-a51d-f94e5c45d40a")
let presenterImageUUID = uuid("2ea7c677-f4c1-4f0c-94e6-1c4463b6799f")
let presenterSceneUUID = uuid("21566dc0-4ec6-4307-8780-d77ce678b8f1")
let thirteenCriImageUUID = uuid("91f4c08e-41ed-4a7d-9d8e-31cc63adf13c")
let thirteenCriSceneUUID = uuid("4fdf6573-5696-43e7-bf10-dc40b7777d7d")
let podcastLiveImageUUID = uuid("b9088a13-259c-49c9-a7c0-2b0bf5b296c8")
let podcastLiveSceneUUID = uuid("70e2595f-5abc-49e9-a9f3-a41dfd6bbec6")

let countdownBrowser = baseSource(
    name: "Zoom Countdown Browser",
    sourceUUID: countdownBrowserUUID,
    id: "browser_source",
    settings: [
        "url": countdownURL,
        "width": 1920,
        "height": 1080,
        "fps": 30,
        "shutdown": false,
        "restart_when_active": true,
        "reroute_audio": false,
        "css": ""
    ]
)

let presenterImage = baseSource(
    name: "Zoom Presenter Image",
    sourceUUID: presenterImageUUID,
    id: "image_source",
    settings: ["file": presenterPath]
)

let thirteenCriImage = baseSource(
    name: "13cri Image",
    sourceUUID: thirteenCriImageUUID,
    id: "image_source",
    settings: ["file": thirteenCriPath]
)

let podcastLiveImage = baseSource(
    name: "Podcast Live Presenter",
    sourceUUID: podcastLiveImageUUID,
    id: "image_source",
    settings: ["file": podcastLivePath]
)

let data = try Data(contentsOf: URL(fileURLWithPath: obsScenePath))
guard var root = try JSONSerialization.jsonObject(with: data, options: [.mutableContainers]) as? [String: Any] else {
    fatalError("Could not parse OBS scene JSON: \(obsScenePath)")
}

let countdownScene = sceneSource(
    name: "Zoom Countdown",
    sourceUUID: countdownSceneUUID,
    itemName: "Zoom Countdown Browser",
    itemSourceUUID: countdownBrowserUUID
)

let presenterScene = sceneSource(
    name: "Zoom Presenter",
    sourceUUID: presenterSceneUUID,
    itemName: "Zoom Presenter Image",
    itemSourceUUID: presenterImageUUID
)

let thirteenCriScene = sceneSource(
    name: "13cri",
    sourceUUID: thirteenCriSceneUUID,
    itemName: "13cri Image",
    itemSourceUUID: thirteenCriImageUUID
)

let podcastLiveScene = sceneSource(
    name: "Podcast Live",
    sourceUUID: podcastLiveSceneUUID,
    items: [
        ("Podcast Live Presenter", podcastLiveImageUUID)
    ]
)

try backupIfExists(obsScenePath)
var sources = root["sources"] as? [[String: Any]] ?? []
sources.removeAll { source in
    guard let name = source["name"] as? String else { return false }
    return name == "Podcast Live Audio"
}
func upsertSource(_ source: [String: Any]) {
    guard let name = source["name"] as? String else { return }
    if let existing = sources.firstIndex(where: { $0["name"] as? String == name }) {
        sources[existing] = source
    } else {
        sources.append(source)
    }
}

upsertSource(countdownBrowser)
upsertSource(presenterImage)
upsertSource(thirteenCriImage)
upsertSource(podcastLiveImage)
upsertSource(countdownScene)
upsertSource(presenterScene)
upsertSource(thirteenCriScene)
upsertSource(podcastLiveScene)
root["sources"] = sources

var sceneOrder = root["scene_order"] as? [[String: Any]] ?? []
for sceneName in ["Prayer Room", "Zoom Countdown", "Zoom Presenter", "13cri", "Podcast Live"] {
    if !sceneOrder.contains(where: { $0["name"] as? String == sceneName }) {
        sceneOrder.append(["name": sceneName])
    }
}
root["scene_order"] = sceneOrder

if let selectedScene {
    root["current_scene"] = selectedScene
    root["current_program_scene"] = selectedScene
    root["virtual-camera"] = ["type2": 3]
}

let output = try JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys])
try output.write(to: URL(fileURLWithPath: obsScenePath), options: .atomic)

print("Installed/updated OBS Zoom scenes.")
print("Countdown: \(countdownURL)")
print("Presenter: \(presenterPath)")
print("13cri: \(thirteenCriPath)")
print("Podcast Live: \(podcastLivePath)")
print("Podcast Live audio: global LC Program Record")
if let selectedScene {
    print("Selected scene: \(selectedScene)")
}
