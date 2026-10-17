#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
export REPO_ROOT

osascript -e 'tell application "Stream Deck" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "Elgato Stream Deck" to quit' >/dev/null 2>&1 || true
sleep 2

python3 <<'PY'
import json
import os
import re
import shutil
import shlex
import subprocess
import uuid
from datetime import datetime
from pathlib import Path

repo_root = Path(os.environ["REPO_ROOT"]).resolve()
launcher_root = repo_root / "local-generated/streamdeck-apps"
launcher_root.mkdir(parents=True, exist_ok=True)
stream_deck_root = Path.home() / "Library/Application Support/com.elgato.StreamDeck/ProfilesV3"
profile_manifests = sorted(stream_deck_root.glob("*.sdProfile/manifest.json"))

if not profile_manifests:
    raise SystemExit("No Stream Deck profile was found. Open Stream Deck once, then run this again.")

profile_manifest = profile_manifests[0]
profile_root = profile_manifest.parent
backup_root = profile_root.with_name(
    f"{profile_root.name}.backup-zoom-test-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
)
shutil.copytree(profile_root, backup_root)

with profile_manifest.open("r", encoding="utf-8") as f:
    root = json.load(f)

current_page_uuid = root.get("Pages", {}).get("Current") or root.get("Pages", {}).get("Default")
if not current_page_uuid:
    raise SystemExit("Stream Deck profile has no current/default page.")

profiles_dir = profile_root / "Profiles"
current_page_dir = profiles_dir / current_page_uuid.upper()
current_manifest = current_page_dir / "manifest.json"
if not current_manifest.exists():
    current_page_dir = profiles_dir / current_page_uuid
    current_manifest = current_page_dir / "manifest.json"
if not current_manifest.exists():
    raise SystemExit(f"Current Stream Deck page was not found: {current_page_uuid}")

with current_manifest.open("r", encoding="utf-8") as f:
    current_page = json.load(f)

def keypad_actions(page):
    controllers = page.setdefault("Controllers", [{"Type": "Keypad", "Actions": {}}])
    for controller in controllers:
        if controller.get("Type") == "Keypad":
            return controller.setdefault("Actions", {})
    controllers.append({"Type": "Keypad", "Actions": {}})
    return controllers[-1]["Actions"]

def title_state(title, color="#ffffff", image=None):
    state = {
        "FontFamily": "",
        "FontSize": 11,
        "FontStyle": "",
        "FontUnderline": False,
        "OutlineThickness": 2,
        "ShowTitle": True,
        "Title": title,
        "TitleAlignment": "bottom",
        "TitleColor": color,
    }
    if image:
        state["Image"] = image
    return state

def action_uuid():
    return str(uuid.uuid4())

def launcher_for_script(script_name):
    script_path = repo_root / "scripts/macos" / script_name
    if not script_path.exists():
        raise SystemExit(f"Missing Stream Deck target script: {script_path}")

    app_stem = re.sub(r"[^A-Za-z0-9._-]+", "-", script_path.stem).strip("-")
    app_path = launcher_root / f"{app_stem}.app"
    log_path = Path("/tmp") / f"lecri-{app_stem}.log"

    if app_path.exists():
        shutil.rmtree(app_path)

    shell_command = f"nohup {shlex.quote(str(script_path))} > {shlex.quote(str(log_path))} 2>&1 &"
    apple_script = f'''
on run
  do shell script {json.dumps(shell_command)}
end run
'''
    subprocess.run(["osacompile", "-o", str(app_path), "-e", apple_script], check=True)
    return app_path

def open_action(title, script_name, color="#ffffff"):
    launcher_path = launcher_for_script(script_name)
    return {
        "ActionID": action_uuid(),
        "LinkedTitle": True,
        "Name": "Open",
        "Resources": None,
        "Settings": {"path": f'"{launcher_path}"'},
        "State": 0,
        "States": [title_state(title, color)],
        "UUID": "com.elgato.streamdeck.system.open",
    }

def back_action():
    return {
        "ActionID": action_uuid(),
        "LinkedTitle": True,
        "Name": "Parent Folder",
        "Resources": None,
        "Settings": {},
        "State": 0,
        "States": [{}],
        "UUID": "com.elgato.streamdeck.profile.backtoparent",
    }

def normalized_title(title):
    return title.replace("\n", "").replace(" ", "").lower()

def openchild_action(child_uuid, title):
    return {
        "ActionID": action_uuid(),
        "LinkedTitle": True,
        "Name": "Create Folder",
        "Plugin": {
            "Name": "Create Folder",
            "UUID": "com.elgato.streamdeck.profile.openchild",
            "Version": "1.0",
        },
        "Resources": None,
        "Settings": {"ProfileUUID": child_uuid.lower()},
        "State": 0,
        "States": [title_state(title, "#ffffff")],
        "UUID": "com.elgato.streamdeck.profile.openchild",
    }

def find_folder_uuid(actions, button_title, page_name):
    wanted = normalized_title(button_title)
    for action in actions.values():
        if action.get("UUID") != "com.elgato.streamdeck.profile.openchild":
            continue
        title = (action.get("States") or [{}])[0].get("Title", "")
        if normalized_title(title) == wanted:
            profile_uuid = action.get("Settings", {}).get("ProfileUUID")
            if profile_uuid:
                return profile_uuid.upper()
    for manifest in profiles_dir.glob("*/manifest.json"):
        try:
            with manifest.open("r", encoding="utf-8") as f:
                page = json.load(f)
        except Exception:
            continue
        if page.get("Name") == page_name:
            return manifest.parent.name.upper()
    return str(uuid.uuid4()).upper()

current_actions = keypad_actions(current_page)
zoom_folder_uuid = find_folder_uuid(current_actions, "Zoom\n\n\n\nTest", "Zoom Test")
play_room_folder_uuid = find_folder_uuid(current_actions, "Play\n\n\n\nRoom 1", "Play Room 1")
music_folder_uuid = find_folder_uuid(current_actions, "Music", "Music")
live_radio_folder_uuid = find_folder_uuid(current_actions, "Live\n\n\n\nRadio", "Live Radio")
synergy_folder_uuid = find_folder_uuid(current_actions, "Synergy", "Synergy")
zoom_folder_dir = profiles_dir / zoom_folder_uuid
play_room_folder_dir = profiles_dir / play_room_folder_uuid
music_folder_dir = profiles_dir / music_folder_uuid
live_radio_folder_dir = profiles_dir / live_radio_folder_uuid
synergy_folder_dir = profiles_dir / synergy_folder_uuid
zoom_folder_dir.mkdir(parents=True, exist_ok=True)
play_room_folder_dir.mkdir(parents=True, exist_ok=True)
music_folder_dir.mkdir(parents=True, exist_ok=True)
live_radio_folder_dir.mkdir(parents=True, exist_ok=True)
synergy_folder_dir.mkdir(parents=True, exist_ok=True)

for key, action in list(current_actions.items()):
    title = (action.get("States") or [{}])[0].get("Title", "")
    if normalized_title(title) in ("zoomtest", "playroom1", "music", "liveradio"):
        del current_actions[key]

preferred_positions = [f"{x},{y}" for y in range(3) for x in range(5)]
folder_position = next((pos for pos in preferred_positions if pos not in current_actions), None)
if folder_position is None:
    raise SystemExit("The current Stream Deck page has no empty key for Zoom Test.")
current_actions[folder_position] = openchild_action(zoom_folder_uuid, "Zoom\n\n\n\nTest")

play_room_position = next((pos for pos in preferred_positions if pos not in current_actions), None)
if play_room_position is None:
    raise SystemExit("The current Stream Deck page has no empty key for Play Room 1.")
current_actions[play_room_position] = openchild_action(play_room_folder_uuid, "Play\n\n\n\nRoom 1")

music_position = next((pos for pos in preferred_positions if pos not in current_actions), None)
if music_position is None:
    raise SystemExit("The current Stream Deck page has no empty key for Music.")
current_actions[music_position] = openchild_action(music_folder_uuid, "Music")

live_radio_position = next((pos for pos in preferred_positions if pos not in current_actions), None)
if live_radio_position is None:
    raise SystemExit("The current Stream Deck page has no empty key for Live Radio.")
current_actions[live_radio_position] = openchild_action(live_radio_folder_uuid, "Live\n\n\n\nRadio")

zoom_actions = {
    "0,0": back_action(),
    "1,0": open_action("Zoom\nReady", "ZoomTest-Zoom-Ready.command", "#2d8cff"),
    "2,0": open_action("Open\nZoom", "ZoomTest-Open-Zoom.command", "#8ecae6"),
    "3,0": open_action("Open\nOBS", "ZoomTest-Open-OBS.command", "#ff595e"),
    "4,0": open_action("VCam\nOn", "ZoomTest-VCam-On.command", "#80ed99"),
    "0,1": open_action("Count\ndown", "ZoomTest-Countdown.command", "#00aaff"),
    "1,1": open_action("Presenter", "ZoomTest-Presenter.command", "#ffd166"),
    "2,1": open_action("Fix\nRouting", "ZoomTest-Fix-Routing.command", "#ffd166"),
    "3,1": open_action("OBS\nStart", "ZoomTest-OBS-Start.command", "#ff595e"),
    "4,1": open_action("OBS\nStop", "ZoomTest-OBS-Stop.command", "#ffb3c1"),
    "0,2": open_action("Full\nTest", "ZoomTest-Full-Test.command", "#32d26f"),
    "1,2": open_action("REAPER\nRec", "ZoomTest-REAPER-Rec.command", "#ff595e"),
    "2,2": open_action("REAPER\nStop", "ZoomTest-REAPER-Stop.command", "#80ed99"),
    "3,2": open_action("VCam\nOff", "ZoomTest-VCam-Off.command", "#ef476f"),
    "4,2": open_action("Clean\nReset", "ZoomTest-Clean-Reset.command", "#ff9f1c"),
}

zoom_page = {
    "Controllers": [{"Actions": zoom_actions, "Type": "Keypad"}],
    "Icon": "",
    "Name": "Zoom Test",
}

play_room_actions = {
    "0,0": back_action(),
    "0,1": openchild_action(synergy_folder_uuid, "Synergy"),
    "0,2": open_action("KRK\nStereo", "ZoomTest-Monitor-KRK-Stereo.command", "#c77dff"),
    "1,0": open_action("Music\nOn", "ZoomTest-Music-On.command", "#32d26f"),
    "2,0": open_action("Music\nLow", "ZoomTest-Music-Low.command", "#80ed99"),
    "3,0": open_action("Music\nHigh", "ZoomTest-Music-High.command", "#ffd166"),
    "4,0": open_action("Music\nOff", "ZoomTest-Music-Off.command", "#ef476f"),
    "1,1": open_action("Phones", "ZoomTest-Monitor-Headphones.command", "#8ecae6"),
    "2,1": open_action("KRK\nMono", "ZoomTest-Monitor-KRK.command", "#ffd166"),
    "3,1": open_action("Close\nZoom", "Close-Zoom-After-Service.command", "#ef476f"),
    "4,1": open_action("13cri", "ZoomTest-13Cri.command", "#2d8cff"),
    "1,2": open_action("Cut\nClean", "Prepare-Meditation-Recording.command", "#80ed99"),
    "2,2": open_action("Full\nClean", "Clean-Full-Service-Recording.command", "#8ecae6"),
    "3,2": open_action("Mic\nMute", "ZoomTest-Mic-Mute.command", "#ef476f"),
    "4,2": open_action("Mic\nLive", "ZoomTest-Mic-Live.command", "#80ed99"),
}

play_room_page = {
    "Controllers": [{"Actions": play_room_actions, "Type": "Keypad"}],
    "Icon": "",
    "Name": "Play Room 1",
}

synergy_actions = {
    "0,0": back_action(),
    "1,0": open_action("Open\nSynergy", "synergy/Open-Synergy.command", "#8ecae6"),
    "2,0": open_action("Restart\nService", "synergy/Restart-Synergy.command", "#32d26f"),
    "3,0": open_action("Stop\nService", "synergy/Stop-Synergy.command", "#ef476f"),
}

synergy_page = {
    "Controllers": [{"Actions": synergy_actions, "Type": "Keypad"}],
    "Icon": "",
    "Name": "Synergy",
}

music_actions = {
    "0,0": back_action(),
    "1,0": open_action("April\nCantik", "ZoomTest-April-Cantik.command", "#32d26f"),
    "2,0": open_action("Worship", "ZoomTest-Worship.command", "#c77dff"),
    "3,0": open_action("Music\nLow", "ZoomTest-Music-Low.command", "#80ed99"),
    "4,0": open_action("Music\nHigh", "ZoomTest-Music-High.command", "#ffd166"),
    "1,1": open_action("Music\nOn", "ZoomTest-Music-On.command", "#32d26f"),
    "2,1": open_action("Music\nOff", "ZoomTest-Music-Off.command", "#ef476f"),
    "3,1": open_action("Chrome\nRec", "ZoomTest-Chrome-Record.command", "#8ecae6"),
    "4,1": open_action("Brahy", "ZoomTest-Brahy.command", "#f4a261"),
}

music_page = {
    "Controllers": [{"Actions": music_actions, "Type": "Keypad"}],
    "Icon": "",
    "Name": "Music",
}

live_radio_actions = {
    "0,0": back_action(),
    "1,0": open_action("Pastor\nMartelly", "LiveRadio-Pastor-Martelly.command", "#32d26f"),
    "2,0": open_action("Stop\nAudio", "LiveRadio-Pastor-Martelly-Stop.command", "#ef476f"),
    "3,0": open_action("Audio\nLow", "LiveRadio-Pastor-Martelly-Low.command", "#80ed99"),
    "4,0": open_action("Audio\nMed", "LiveRadio-Pastor-Martelly-Medium.command", "#ffd166"),
    "1,1": open_action("Audio\nHigh", "LiveRadio-Pastor-Martelly-High.command", "#f4a261"),
    "2,1": open_action("Podcast\nLive", "ZoomTest-PodcastLive.command", "#2d8cff"),
}

live_radio_page = {
    "Controllers": [{"Actions": live_radio_actions, "Type": "Keypad"}],
    "Icon": "",
    "Name": "Live Radio",
}

with current_manifest.open("w", encoding="utf-8") as f:
    json.dump(current_page, f, separators=(",", ":"))

with (zoom_folder_dir / "manifest.json").open("w", encoding="utf-8") as f:
    json.dump(zoom_page, f, separators=(",", ":"))

with (play_room_folder_dir / "manifest.json").open("w", encoding="utf-8") as f:
    json.dump(play_room_page, f, separators=(",", ":"))

with (synergy_folder_dir / "manifest.json").open("w", encoding="utf-8") as f:
    json.dump(synergy_page, f, separators=(",", ":"))

with (music_folder_dir / "manifest.json").open("w", encoding="utf-8") as f:
    json.dump(music_page, f, separators=(",", ":"))

with (live_radio_folder_dir / "manifest.json").open("w", encoding="utf-8") as f:
    json.dump(live_radio_page, f, separators=(",", ":"))

print(f"Backed up Stream Deck profile to: {backup_root}")
print(f"Installed Zoom Test folder at position {folder_position}.")
print(f"Zoom Test folder UUID: {zoom_folder_uuid}")
print(f"Installed Play Room 1 folder at position {play_room_position}.")
print(f"Play Room 1 folder UUID: {play_room_folder_uuid}")
print(f"Installed Music folder at position {music_position}.")
print(f"Music folder UUID: {music_folder_uuid}")
print(f"Installed Live Radio folder at position {live_radio_position}.")
print(f"Live Radio folder UUID: {live_radio_folder_uuid}")
print(f"Generated launcher apps in: {launcher_root}")
PY

open -a "Elgato Stream Deck" >/dev/null 2>&1 || open -a "Stream Deck" >/dev/null 2>&1 || true

echo
echo "Stream Deck Zoom Test folder installed."
echo "If the Stream Deck window was already open, wait a few seconds for it to reload."
