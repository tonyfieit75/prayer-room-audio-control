import Foundation

let home = FileManager.default.homeDirectoryForCurrentUser.path
let obsRoot = "\(home)/Library/Application Support/obs-studio"
let profileDir = "\(obsRoot)/basic/profiles/Prayer Room"
let sceneDir = "\(obsRoot)/basic/scenes"
let scenePath = "\(sceneDir)/Prayer Room.json"
let userIniPath = "\(obsRoot)/user.ini"
let recordingPath = "\(home)/Movies/Prayer Room Recordings"
let repoRoot = FileManager.default.currentDirectoryPath
let presenterImage = "\(repoRoot)/assets/presenters/lundi.png"
let scarlettUID = "AppleUSBAudioEngine:Focusrite:Scarlett 4i4 USB:D8GF8AE050E7CC:1,2"

func backupIfExists(_ path: String) throws {
    guard FileManager.default.fileExists(atPath: path) else { return }
    let backup = "\(path).backup-\(Int(Date().timeIntervalSince1970))"
    try FileManager.default.copyItem(atPath: path, toPath: backup)
    print("Backup: \(backup)")
}

func writeText(_ text: String, to path: String) throws {
    try text.write(toFile: path, atomically: true, encoding: .utf8)
}

func uuid(_ fixed: String) -> String { fixed }

try FileManager.default.createDirectory(atPath: profileDir, withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: sceneDir, withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: recordingPath, withIntermediateDirectories: true)

let basicIni = """
[General]
Name=Prayer Room

[Output]
Mode=Simple

[SimpleOutput]
FilePath=\(recordingPath)
RecFormat2=mkv
VBitrate=2500
ABitrate=160
RecEncoder=x264
RecQuality=Stream
FileNameWithoutSpace=false

[Video]
BaseCX=1920
BaseCY=1080
OutputCX=1280
OutputCY=720
FPSType=0
FPSCommon=30

[Audio]
SampleRate=48000
ChannelSetup=Stereo

"""

let scene: [String: Any] = [
    "name": "Prayer Room",
    "AuxAudioDevice1": [
        "prev_ver": 536936450,
        "name": "Scarlett 4i4 USB",
        "uuid": uuid("0fd226c0-33bf-4e0c-929a-d22a351cd701"),
        "id": "coreaudio_input_capture",
        "versioned_id": "coreaudio_input_capture",
        "settings": ["device_id": scarlettUID],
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
                "name": "SM58 Gain +15 dB",
                "uuid": uuid("5f31b2f6-54e2-4e4e-a5e2-8c635cb1777b"),
                "id": "gain_filter",
                "versioned_id": "gain_filter",
                "settings": ["db": 15.0],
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
    ],
    "sources": [
        [
            "prev_ver": 536936450,
            "name": "Presenter Welcome Image",
            "uuid": uuid("397a8892-8cae-4b03-bbe6-5a7f264ab67a"),
            "id": "image_source",
            "versioned_id": "image_source",
            "settings": ["file": presenterImage],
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
        ],
        [
            "prev_ver": 536936450,
            "name": "Prayer Room Label",
            "uuid": uuid("187a938b-7f0f-4d9d-95c3-721b3b98d208"),
            "id": "text_ft2_source",
            "versioned_id": "text_ft2_source",
            "settings": [
                "text": "Le Cri du Soir - Prayer Room",
                "font": ["face": "Arial", "style": "Bold", "size": 48],
                "color1": 4294967295,
                "color2": 4294967295,
                "outline": true,
                "outline_size": 3,
                "outline_color": 4278190080
            ],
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
        ],
        [
            "prev_ver": 536936450,
            "name": "Prayer Room",
            "uuid": uuid("8ff05a51-eee9-4e3b-9e35-bb9e375a7730"),
            "id": "scene",
            "versioned_id": "scene",
            "settings": [
                "id_counter": 2,
                "custom_size": false,
                "items": [
                    [
                        "name": "Presenter Welcome Image",
                        "source_uuid": uuid("397a8892-8cae-4b03-bbe6-5a7f264ab67a"),
                        "visible": true,
                        "locked": false,
                        "rot": 0.0,
                        "scale_ref": ["x": 1920.0, "y": 1080.0],
                        "align": 5,
                        "bounds_type": 0,
                        "bounds_align": 0,
                        "bounds_crop": false,
                        "crop_left": 0,
                        "crop_top": 0,
                        "crop_right": 0,
                        "crop_bottom": 0,
                        "id": 1,
                        "group_item_backup": false,
                        "pos": ["x": 0.0, "y": 0.0],
                        "scale": ["x": 1.0, "y": 1.0],
                        "bounds": ["x": 0.0, "y": 0.0],
                        "scale_filter": "lanczos",
                        "blend_method": "default",
                        "blend_type": "normal",
                        "show_transition": ["duration": 0],
                        "hide_transition": ["duration": 0],
                        "private_settings": [:]
                    ],
                    [
                        "name": "Prayer Room Label",
                        "source_uuid": uuid("187a938b-7f0f-4d9d-95c3-721b3b98d208"),
                        "visible": false,
                        "locked": false,
                        "rot": 0.0,
                        "scale_ref": ["x": 1920.0, "y": 1080.0],
                        "align": 5,
                        "bounds_type": 0,
                        "bounds_align": 0,
                        "bounds_crop": false,
                        "crop_left": 0,
                        "crop_top": 0,
                        "crop_right": 0,
                        "crop_bottom": 0,
                        "id": 2,
                        "group_item_backup": false,
                        "pos": ["x": 60.0, "y": 60.0],
                        "scale": ["x": 1.0, "y": 1.0],
                        "bounds": ["x": 0.0, "y": 0.0],
                        "scale_filter": "disable",
                        "blend_method": "default",
                        "blend_type": "normal",
                        "show_transition": ["duration": 0],
                        "hide_transition": ["duration": 0],
                        "private_settings": [:]
                    ]
                ]
            ],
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
            "hotkeys": ["OBSBasic.SelectScene": []],
            "deinterlace_mode": 0,
            "deinterlace_field_order": 0,
            "monitoring_type": 0,
            "canvas_uuid": "6c69626f-6273-4c00-9d88-c5136d61696e",
            "private_settings": [:]
        ]
    ],
    "groups": [],
    "scene_order": [["name": "Prayer Room"]],
    "current_scene": "Prayer Room",
    "current_program_scene": "Prayer Room",
    "canvases": [],
    "current_transition": "Fade",
    "transition_duration": 300,
    "transitions": [],
    "quick_transitions": [
        ["name": "Cut", "duration": 300, "hotkeys": [], "id": 1, "fade_to_black": false],
        ["name": "Fade", "duration": 300, "hotkeys": [], "id": 2, "fade_to_black": false]
    ],
    "saved_projectors": [],
    "preview_locked": false,
    "scaling_enabled": false,
    "scaling_level": -12,
    "scaling_off_x": 0.0,
    "scaling_off_y": 0.0,
    "virtual-camera": ["type2": 3],
    "modules": [
        "scripts-tool": [],
        "output-timer": [
            "streamTimerHours": 0,
            "streamTimerMinutes": 0,
            "streamTimerSeconds": 0,
            "recordTimerHours": 0,
            "recordTimerMinutes": 0,
            "recordTimerSeconds": 0,
            "autoStartStreamTimer": false,
            "autoStartRecordTimer": false,
            "pauseRecordTimer": false
        ],
        "auto-scene-switcher": [
            "interval": 300,
            "non_matching_scene": "",
            "switch_if_not_matching": false,
            "active": false,
            "switches": []
        ]
    ],
    "resolution": ["x": 1920, "y": 1080],
    "migration_resolution": ["x": 1920, "y": 1080],
    "version": 2
]

try backupIfExists("\(profileDir)/basic.ini")
try backupIfExists(scenePath)
try backupIfExists(userIniPath)

try writeText(basicIni, to: "\(profileDir)/basic.ini")

let sceneData = try JSONSerialization.data(withJSONObject: scene, options: [.prettyPrinted, .sortedKeys])
try sceneData.write(to: URL(fileURLWithPath: scenePath), options: .atomic)

var userIni = try String(contentsOfFile: userIniPath, encoding: .utf8)
if let range = userIni.range(of: #"(?s)\[Basic\]\n.*?(?=\n\[|\z)"#, options: .regularExpression) {
    userIni.replaceSubrange(range, with: """
[Basic]
Profile=Prayer Room
ProfileDir=Prayer Room
SceneCollection=Prayer Room
SceneCollectionFile=Prayer Room.json
ConfigOnNewProfile=true
""")
} else {
    userIni += """

[Basic]
Profile=Prayer Room
ProfileDir=Prayer Room
SceneCollection=Prayer Room
SceneCollectionFile=Prayer Room.json
ConfigOnNewProfile=true
"""
}
try writeText(userIni, to: userIniPath)

print("Installed OBS Prayer Room profile and scene.")
print("Recording path: \(recordingPath)")
print("Audio input: Scarlett 4i4 USB")
print("Presenter image: \(presenterImage)")
