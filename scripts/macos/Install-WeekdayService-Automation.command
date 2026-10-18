#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUNTIME_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/Weekday Service Runtime"
LAUNCH_AGENT="${HOME}/Library/LaunchAgents/org.lecridusoir.weekday-service.plist"
LABEL="org.lecridusoir.weekday-service"
USER_ID="$(id -u)"

mkdir -p "$(dirname "$LAUNCH_AGENT")" "$RUNTIME_DIR"

# launchd is not allowed to execute scripts from Documents on current macOS.
# Install a private runtime copy under Application Support instead.
find "$SCRIPT_DIR" -maxdepth 1 -type f \( -name '*.command' -o -name '*.swift' \) -exec cp -f {} "$RUNTIME_DIR"/ \;
chmod +x "$RUNTIME_DIR"/*.command

cat > "$LAUNCH_AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>${RUNTIME_DIR}/Run-WeekdayService-Automation.command</string>
  </array>
  <key>StartCalendarInterval</key>
  <array>
    <dict><key>Weekday</key><integer>2</integer><key>Hour</key><integer>19</integer><key>Minute</key><integer>0</integer></dict>
    <dict><key>Weekday</key><integer>3</integer><key>Hour</key><integer>19</integer><key>Minute</key><integer>0</integer></dict>
    <dict><key>Weekday</key><integer>4</integer><key>Hour</key><integer>19</integer><key>Minute</key><integer>0</integer></dict>
    <dict><key>Weekday</key><integer>5</integer><key>Hour</key><integer>19</integer><key>Minute</key><integer>0</integer></dict>
    <dict><key>Weekday</key><integer>6</integer><key>Hour</key><integer>19</integer><key>Minute</key><integer>0</integer></dict>
  </array>
  <key>StandardOutPath</key>
  <string>/tmp/lc-weekday-service.log</string>
  <key>StandardErrorPath</key>
  <string>/tmp/lc-weekday-service-error.log</string>
</dict>
</plist>
PLIST

plutil -lint "$LAUNCH_AGENT"
launchctl bootout "gui/${USER_ID}/${LABEL}" >/dev/null 2>&1 || true
launchctl bootstrap "gui/${USER_ID}" "$LAUNCH_AGENT"

echo "Installed weekday service automation for Monday-Friday at 7:00 PM local Mac time."
