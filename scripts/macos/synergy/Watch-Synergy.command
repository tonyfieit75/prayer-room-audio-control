#!/usr/bin/env bash
set -euo pipefail

LABEL="com.symless.synergy3"
PLIST="${HOME}/Library/LaunchAgents/${LABEL}.plist"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/synergy"
DISABLED_FILE="${STATE_DIR}/disabled"
MISSES_FILE="${STATE_DIR}/watchdog-misses"

mkdir -p "$STATE_DIR"
[ ! -f "$DISABLED_FILE" ] || exit 0
[ -x /Applications/Synergy.app/Contents/MacOS/synergy-service ] || exit 1

# Do not compete with Synergy's own login-time installer/recovery sequence.
# Require two consecutive failed checks (10 minutes at the configured interval)
# before attempting recovery. A healthy check immediately clears the counter.
if pgrep -x synergy-service >/dev/null 2>&1 && pgrep -x synergy-core >/dev/null 2>&1; then
  rm -f "$MISSES_FILE"
  exit 0
fi

MISSES=0
if [ -f "$MISSES_FILE" ]; then
  MISSES="$(cat "$MISSES_FILE" 2>/dev/null || echo 0)"
fi
case "$MISSES" in
  ''|*[!0-9]*) MISSES=0 ;;
esac
MISSES=$((MISSES + 1))
printf '%s\n' "$MISSES" > "$MISSES_FILE"
[ "$MISSES" -ge 2 ] || exit 0
rm -f "$MISSES_FILE"

if ! launchctl print "gui/$(id -u)/${LABEL}" >/dev/null 2>&1; then
  [ -f "$PLIST" ] && launchctl bootstrap "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
fi
if ! pgrep -x synergy-service >/dev/null 2>&1; then
  launchctl kickstart "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 || true
fi

if ! pgrep -x synergy-core >/dev/null 2>&1; then
  sleep 3
fi
if ! pgrep -x synergy-core >/dev/null 2>&1; then
  open -gja /Applications/Synergy.app >/dev/null 2>&1 || true
fi

