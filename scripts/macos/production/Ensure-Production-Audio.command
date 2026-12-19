#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="$HOME/Library/Logs/Le Cri Du Soir"
mkdir -p "$LOG_DIR"

if ! /usr/bin/ruby "$ROOT/validate_production_loopback.rb"; then
  /usr/bin/osascript -e 'display notification "Service audio validation failed. Zoom was not started." with title "Le Cri Du Soir" subtitle "AUDIO ROUTING ERROR"' >/dev/null 2>&1 || true
  exit 2
fi

/usr/bin/open -gj -a "/Applications/Loopback.app"
DEVICES_READY=0
for attempt in {1..30}; do
  AUDIO_REPORT="$(/usr/sbin/system_profiler SPAudioDataType 2>/dev/null || true)"
  if printf '%s\n' "$AUDIO_REPORT" | /usr/bin/grep -q "LC Music Input" && \
     printf '%s\n' "$AUDIO_REPORT" | /usr/bin/grep -q "LC Processed Mic" && \
     printf '%s\n' "$AUDIO_REPORT" | /usr/bin/grep -q "LC Ducked Music" && \
     printf '%s\n' "$AUDIO_REPORT" | /usr/bin/grep -q "LC Service Send"; then
    DEVICES_READY=1
    break
  fi
  /bin/sleep 1
done
if [[ "$DEVICES_READY" -ne 1 ]]; then
  echo "Required Loopback devices did not attach" >&2
  exit 3
fi

/usr/bin/open -gj -a "/Applications/Audio Hijack.app"
/bin/sleep 2
/bin/rm -f /tmp/lecri-production-audio-reconnect.txt /tmp/lecri-production-audio-health.txt
/usr/bin/open -g -a "/Applications/Audio Hijack.app" "$ROOT/reconnect_production_audio.ahcommand"
/bin/sleep 2
/usr/bin/open -g -a "/Applications/Audio Hijack.app" "$ROOT/voice_clean.ahcommand"
/bin/sleep 1

if [[ ! -f /tmp/lecri-production-audio-reconnect.txt ]] || ! /usr/bin/grep -q 'voice=true|ducking=true' /tmp/lecri-production-audio-reconnect.txt || \
   [[ ! -f /tmp/lecri-production-audio-health.txt ]] || ! /usr/bin/grep -q 'voice=true|ducking=true' /tmp/lecri-production-audio-health.txt; then
  echo "Production audio health check failed" >&2
  exit 1
fi

printf '%s devices=attached %s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$(cat /tmp/lecri-production-audio-reconnect.txt)" "$(cat /tmp/lecri-production-audio-health.txt)" >> "$LOG_DIR/production-audio-health.log"
echo "Production audio ready: clean voice, ducking running."

