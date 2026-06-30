#!/usr/bin/env bash
set -euo pipefail

REAPER_DIR="${HOME}/Library/Application Support/REAPER"
INI_FILE="${REAPER_DIR}/reaper.ini"
BACKUP_DIR="${HOME}/Movies/Le Cri Du Soir REAPER Backups"
PROJECT_FILE="${BACKUP_DIR}/Le Cri Du Soir Backup.RPP"

mkdir -p "$REAPER_DIR" "$BACKUP_DIR"

if [ -f "$INI_FILE" ]; then
  cp "$INI_FILE" "${INI_FILE}.home-office-backup-$(date +%s)"
else
  printf '[reaper]\n' > "$INI_FILE"
fi

python3 - "$INI_FILE" "$PROJECT_FILE" "$BACKUP_DIR" <<'PY'
import configparser
import pathlib
import sys
import time
import uuid

ini_path = pathlib.Path(sys.argv[1])
project_path = pathlib.Path(sys.argv[2])
backup_dir = pathlib.Path(sys.argv[3])

config = configparser.ConfigParser()
config.optionxform = str
config.read(ini_path)
if not config.has_section("reaper"):
    config.add_section("reaper")

settings = {
    "coreaudioindevnew": "LC Program Record",
    "coreaudiooutdevnew": "Scarlett Solo 4th Gen",
    "coreaudiosrate": "48000",
    "coreaudiosrateuse": "1",
    "coreaudiobs": "512",
    "coreaudiobsuse": "1",
    "lastproject": str(project_path),
}
for key, value in settings.items():
    config.set("reaper", key, value)

with ini_path.open("w") as f:
    config.write(f, space_around_delimiters=False)

track_guid = "{" + str(uuid.uuid4()).upper() + "}"
project_guid = "{" + str(uuid.uuid4()).upper() + "}"
now = int(time.time())

project = f'''<REAPER_PROJECT 0.1 "7.0" {now}
  RIPPLE 0
  GROUPOVERRIDE 0 0 0
  AUTOXFADE 1
  ENVATTACH 1
  POOLEDENVATTACH 0
  MIXERUIFLAGS 11 48
  PEAKGAIN 1
  FEEDBACK 0
  PANLAW 1
  PROJOFFS 0 0 0
  MAXPROJLEN 0 600
  GRID 3199 8 1 8 1 0 0 0
  TIMEMODE 1 5 -1 30 0 0 -1
  VIDEO_CONFIG 0 0 256
  PANMODE 3
  CURSOR 0
  ZOOM 100 0 0
  VZOOMEX 6 0
  USE_REC_CFG 0
  RECMODE 1
  RECORD_PATH "{backup_dir}" ""
  RENDER_FILE "{backup_dir}"
  RENDER_PATTERN "Le Cri Du Soir Backup-$year$month$day-$hour$minute"
  PROJECT_SRATE 48000 1 0
  GUID {project_guid}
  <TRACK {track_guid}
    NAME "LC Program Record Backup"
    PEAKCOL 16576
    BEAT -1
    AUTOMODE 0
    VOLPAN 1 0 -1 -1 1
    MUTESOLO 0 0 0
    IPHASE 0
    PLAYOFFS 0 1
    ISBUS 0 0
    BUSCOMP 0 0 0 0 0
    SHOWINMIX 1 0.6667 0.5 1 0.5 0 0 0
    FREEMODE 0
    SEL 1
    REC 1 0 1 0 0 0 0 0
    VU 2
    TRACKHEIGHT 0 0 0 0 0 0
    INQ 0 0 0 0.5 100 0 0 100
    NCHAN 2
    FX 1
    TRACKID {track_guid}
    PERF 0
    MIDIOUT -1
    MAINSEND 1 0
  >
>
'''
project_path.write_text(project)

print(f"Configured REAPER CoreAudio input: LC Program Record")
print(f"Configured REAPER CoreAudio output: Scarlett Solo 4th Gen")
print(f"REAPER backup project: {project_path}")
print(f"REAPER backup folder: {backup_dir}")
PY
