#!/bin/zsh
set -u

LOG_DIR="$HOME/Library/Logs/Le Cri Du Soir"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$LOG_DIR"

/usr/bin/open -gj -a "/Applications/Loopback.app"

# Wait for the Loopback virtual device before Audio Hijack opens. Otherwise
# its auto-run sessions can detach and show repeated missing-device alerts.
for attempt in {1..20}; do
  if /usr/sbin/system_profiler SPAudioDataType 2>/dev/null | /usr/bin/grep -q "LC Music Input"; then
    break
  fi
  /bin/sleep 1
done

/usr/bin/open -gj -a "/Applications/Audio Hijack.app"
/bin/sleep 2
/usr/bin/open -g -a "/Applications/Audio Hijack.app" "$SCRIPT_DIR/voice_clean.ahcommand"
/bin/sleep 1
/usr/bin/open -gj -a "/Applications/Farrago.app"
/usr/bin/open -gj -a "/Applications/Elgato Stream Deck.app"

printf '%s production audio applications requested\n' "$(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_DIR/production-audio-startup.log"

