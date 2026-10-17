#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
RUNTIME_ROOT="${HOME}/Library/Application Support/Le Cri Du Soir/Spots Runtime"
RUNTIME_AUDIO="${RUNTIME_ROOT}/audio"
SOURCE_AUDIO="${HOME}/Documents/Music/spots/V3"
if [ ! -d "$SOURCE_AUDIO" ]; then
  SOURCE_AUDIO="${HOME}/Documents/Music/sports/V3"
fi

mkdir -p "$RUNTIME_AUDIO"
cp -f "${SCRIPT_DIR}/Start-Spots.command" "${RUNTIME_ROOT}/Start-Spots.command"
cp -f "${SCRIPT_DIR}/Stop-Spots.command" "${RUNTIME_ROOT}/Stop-Spots.command"
cp -f "${SCRIPT_DIR}/Play-Fin-Service.command" "${RUNTIME_ROOT}/Play-Fin-Service.command"
cp -f "${SCRIPT_DIR}/Play-Start-Service.command" "${RUNTIME_ROOT}/Play-Start-Service.command"
chmod +x "${RUNTIME_ROOT}/Start-Spots.command" "${RUNTIME_ROOT}/Stop-Spots.command" "${RUNTIME_ROOT}/Play-Fin-Service.command" "${RUNTIME_ROOT}/Play-Start-Service.command"
cp -f "${HOME}/Documents/Music/worship sounds.mp3" "${RUNTIME_AUDIO}/worship sounds.mp3"
cp -f "${SOURCE_AUDIO}/Ali-Lundi-Louage_V3_Monday.mp3" "$RUNTIME_AUDIO/"
cp -f "${SOURCE_AUDIO}/Ali-Mardi - Louange_V3_Tuesday.mp3" "$RUNTIME_AUDIO/"
if [ -f "${SOURCE_AUDIO}/Ali_Impossible_possble_V3_Wednesday.mp3" ]; then
  cp -f "${SOURCE_AUDIO}/Ali_Impossible_possble_V3_Wednesday.mp3" "$RUNTIME_AUDIO/"
else
  cp -f "${SOURCE_AUDIO}/Ali_Impossible_possble_V3_Wednesday_clean.mp3" "$RUNTIME_AUDIO/"
fi
cp -f "${SOURCE_AUDIO}/Ali-Jeudi-Loaunge_v3_Thursday.mp3" "$RUNTIME_AUDIO/"
cp -f "${SOURCE_AUDIO}/Ali-Reflection_day_v3_Friday.mp3" "$RUNTIME_AUDIO/"
cp -f "${SOURCE_AUDIO}/Ali-impossible-possble_v3.mp3" "$RUNTIME_AUDIO/"
cp -f "${SOURCE_AUDIO}/Fin Service/Monday_Fin_Service.mp3" "$RUNTIME_AUDIO/"
cp -f "${SOURCE_AUDIO}/startServiceAudio.mp3" "$RUNTIME_AUDIO/"

export REPO_ROOT SCRIPT_DIR RUNTIME_ROOT RUNTIME_AUDIO

osascript -e 'tell application "Stream Deck" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "Elgato Stream Deck" to quit' >/dev/null 2>&1 || true
sleep 2

python3 <<'PY'
import json
import os
import plistlib
import re
import shlex
import shutil
import uuid
from datetime import datetime
from pathlib import Path

repo_root = Path(os.environ["REPO_ROOT"]).resolve()
script_dir = Path(os.environ["SCRIPT_DIR"]).resolve()
runtime_root = Path(os.environ["RUNTIME_ROOT"]).resolve()
runtime_audio = Path(os.environ["RUNTIME_AUDIO"]).resolve()
launcher_root = repo_root / "local-generated/streamdeck-apps/spots"
launcher_root.mkdir(parents=True, exist_ok=True)

profiles_root = Path.home() / "Library/Application Support/com.elgato.StreamDeck/ProfilesV3"
profile_manifests = sorted(profiles_root.glob("*.sdProfile/manifest.json"))
if not profile_manifests:
    raise SystemExit("No Stream Deck profile was found. Open Stream Deck once, then run this installer again.")

profile_manifest = profile_manifests[0]
profile_root = profile_manifest.parent
backup_root = profile_root.with_name(
    f"{profile_root.name}.backup-spots-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
)
shutil.copytree(profile_root, backup_root)

root = json.loads(profile_manifest.read_text(encoding="utf-8"))
page_uuid = root.get("Pages", {}).get("Current") or root.get("Pages", {}).get("Default")
profiles_dir = profile_root / "Profiles"
main_dir = profiles_dir / page_uuid.upper()
if not main_dir.exists():
    main_dir = profiles_dir / page_uuid
main_manifest = main_dir / "manifest.json"
main_page = json.loads(main_manifest.read_text(encoding="utf-8"))

def actions_for(page):
    controllers = page.setdefault("Controllers", [{"Actions": {}, "Type": "Keypad"}])
    controller = next((item for item in controllers if item.get("Type") == "Keypad"), controllers[0])
    return controller.setdefault("Actions", {})

def state(title, color):
    return {
        "FontFamily": "", "FontSize": 11, "FontStyle": "", "FontUnderline": False,
        "OutlineThickness": 2, "ShowTitle": True, "Title": title,
        "TitleAlignment": "bottom", "TitleColor": color,
    }

def normalized(title):
    return re.sub(r"\s+", "", title or "").lower()

def launcher(name, argument=None, script_name=None):
    app_path = launcher_root / f"{name}.app"
    if app_path.exists():
        shutil.rmtree(app_path)
    target = runtime_root / (script_name or ("Stop-Spots.command" if argument is None else "Start-Spots.command"))
    command = [str(target)] + ([] if argument is None else [argument])
    executable_dir = app_path / "Contents/MacOS"
    executable_dir.mkdir(parents=True)
    executable = executable_dir / "launch"
    log_path = "/tmp/lecri-spots-" + name.lower() + ".log"
    environment = ""
    if script_name == "Play-Fin-Service.command":
        environment = (
            "env "
            + "FIN_SERVICE_FILE=" + shlex.quote(str(runtime_audio / "Monday_Fin_Service.mp3")) + " "
            + "SPOTS_BACKGROUND_FILE=" + shlex.quote(str(runtime_audio / "worship sounds.mp3")) + " "
        )
    elif argument is not None:
        environment = (
            "env "
            + "SPOTS_AUDIO_DIR=" + shlex.quote(str(runtime_audio)) + " "
            + "SPOTS_BACKGROUND_FILE=" + shlex.quote(str(runtime_audio / "worship sounds.mp3")) + " "
        )
    shell_command = "exec " + environment + " ".join(shlex.quote(value) for value in command)
    shell_command += f" > {shlex.quote(log_path)} 2>&1"
    executable.write_text(f"#!/bin/bash\n{shell_command}\n", encoding="utf-8")
    executable.chmod(0o755)
    info = {
        "CFBundleDevelopmentRegion": "en",
        "CFBundleExecutable": "launch",
        "CFBundleIdentifier": f"org.lecridusoir.spots.{name.lower()}",
        "CFBundleInfoDictionaryVersion": "6.0",
        "CFBundleName": name,
        "CFBundlePackageType": "APPL",
        "CFBundleShortVersionString": "1.0",
        "LSBackgroundOnly": True,
    }
    (app_path / "Contents/Info.plist").write_bytes(plistlib.dumps(info))
    return app_path

def open_action(title, name, argument, color, script_name=None):
    app_path = launcher(name, argument, script_name)
    return {
        "ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Open", "Resources": None,
        "Settings": {"path": f'"{app_path}"'}, "State": 0, "States": [state(title, color)],
        "UUID": "com.elgato.streamdeck.system.open",
    }

def folder_action(folder_uuid):
    return {
        "ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Create Folder",
        "Plugin": {"Name": "Create Folder", "UUID": "com.elgato.streamdeck.profile.openchild", "Version": "1.0"},
        "Resources": None, "Settings": {"ProfileUUID": folder_uuid.lower()}, "State": 0,
        "States": [state("Spots", "#ffd166")], "UUID": "com.elgato.streamdeck.profile.openchild",
    }

main_actions = actions_for(main_page)
spots_uuid = None
spots_position = None
for position, action in list(main_actions.items()):
    title = (action.get("States") or [{}])[0].get("Title", "")
    if normalized(title) == "spots" and action.get("UUID") == "com.elgato.streamdeck.profile.openchild":
        spots_uuid = action.get("Settings", {}).get("ProfileUUID", "").upper()
        spots_position = position
        del main_actions[position]
        break

if not spots_uuid:
    for manifest in profiles_dir.glob("*/manifest.json"):
        try:
            page = json.loads(manifest.read_text(encoding="utf-8"))
        except Exception:
            continue
        if page.get("Name") == "Spots":
            spots_uuid = manifest.parent.name.upper()
            break
if not spots_uuid:
    spots_uuid = str(uuid.uuid4()).upper()

if not spots_position or spots_position in main_actions:
    preferred = ["3,2"] + [f"{x},{y}" for y in range(3) for x in range(5)]
    spots_position = next((position for position in preferred if position not in main_actions), None)
if spots_position is None:
    raise SystemExit("The current Stream Deck page has no empty key for the Spots folder.")
main_actions[spots_position] = folder_action(spots_uuid)

spot_actions = {
    "0,0": {"ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Parent Folder", "Resources": None,
            "Settings": {}, "State": 0, "States": [{}], "UUID": "com.elgato.streamdeck.profile.backtoparent"},
    "1,0": open_action("Spot\nToday", "Spot-Today", "today", "#ffd166"),
    "2,0": open_action("Lundi", "Spot-Lundi", "lundi", "#80ed99"),
    "3,0": open_action("Mardi", "Spot-Mardi", "mardi", "#80ed99"),
    "4,0": open_action("Mercredi", "Spot-Mercredi", "mercredi", "#80ed99"),
    "1,1": open_action("Jeudi", "Spot-Jeudi", "jeudi", "#80ed99"),
    "2,1": open_action("Vendredi", "Spot-Vendredi", "vendredi", "#80ed99"),
    "3,1": open_action("IEP", "Spot-IEP", "iep", "#2d8cff"),
    "4,1": open_action("Spots\nOff", "Spots-Off", None, "#ef476f"),
    "1,2": open_action("Fin\nService", "Fin-Service", None, "#f4a261", "Play-Fin-Service.command"),
}
spots_page = {"Controllers": [{"Actions": spot_actions, "Type": "Keypad"}], "Icon": "", "Name": "Spots"}
spots_dir = profiles_dir / spots_uuid
spots_dir.mkdir(parents=True, exist_ok=True)

main_manifest.write_text(json.dumps(main_page, separators=(",", ":")), encoding="utf-8")
(spots_dir / "manifest.json").write_text(json.dumps(spots_page, separators=(",", ":")), encoding="utf-8")

print(f"Backup: {backup_root}")
print(f"Installed Spots folder at key {spots_position}")
print(f"Spots profile UUID: {spots_uuid}")
print(f"Launchers: {launcher_root}")
PY

open -a "Elgato Stream Deck" >/dev/null 2>&1 || open -a "Stream Deck" >/dev/null 2>&1 || true
echo "Stream Deck Spots folder installed."
