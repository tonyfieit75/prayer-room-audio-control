#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/spots"

# The weekday 7:00 PM workflow and manual launchers can run the controller as
# named launchd jobs. Remove those owners first for a real stop request;
# Start-Spots sets SPOTS_PRESERVE_LAUNCHD_JOB while cleaning an older session so
# it cannot accidentally terminate its own newly submitted 7:00 PM job.
if [ "${SPOTS_PRESERVE_LAUNCHD_JOB:-0}" != "1" ]; then
  launchctl remove org.lecridusoir.spots.service >/dev/null 2>&1 || true
  launchctl remove org.lecridusoir.spots.manual >/dev/null 2>&1 || true
fi

stop_pid_file() {
  local path="$1"
  local signal="${2:-TERM}"
  local pid
  [ -f "$path" ] || return 0
  while IFS= read -r pid; do
    case "$pid" in
      ''|*[!0-9]*) continue ;;
    esac
    if [ "$pid" != "$$" ] && kill -0 "$pid" >/dev/null 2>&1; then
      kill -"$signal" "$pid" >/dev/null 2>&1 || true
    fi
  done < "$path"
}

# Children first, then the controller, so audio stops immediately.
stop_pid_file "${STATE_DIR}/spot.pid"
stop_pid_file "${STATE_DIR}/background.pid"
stop_pid_file "${STATE_DIR}/fin-service.pid"
stop_pid_file "${STATE_DIR}/start-service.pid"
stop_pid_file "${STATE_DIR}/controller.pid"

# Stop older Le Cri music sessions too, so starting Spots always owns the program bed.
stop_pid_file "/tmp/lc-zoom-background-music.pid"
stop_pid_file "/tmp/lc-live-radio-pastor-martelly.pid"
sleep 0.5
stop_pid_file "${STATE_DIR}/spot.pid" KILL
stop_pid_file "${STATE_DIR}/background.pid" KILL
stop_pid_file "${STATE_DIR}/fin-service.pid" KILL
stop_pid_file "${STATE_DIR}/start-service.pid" KILL
stop_pid_file "${STATE_DIR}/controller.pid" KILL
stop_pid_file "/tmp/lc-zoom-background-music.pid" KILL
stop_pid_file "/tmp/lc-live-radio-pastor-martelly.pid" KILL

rm -f \
  "${STATE_DIR}/spot.pid" \
  "${STATE_DIR}/background.pid" \
  "${STATE_DIR}/fin-service.pid" \
  "${STATE_DIR}/start-service.pid" \
  "${STATE_DIR}/controller.pid" \
  "${STATE_DIR}/status" \
  "/tmp/lc-zoom-background-music.pid" \
  "/tmp/lc-live-radio-pastor-martelly.pid"

# Stream Deck launches .command files as transient application jobs. A Fin Service
# controller can otherwise survive after its PID state has been cleared and keep
# its worship bed alive. Remove those jobs and any orphaned controllers explicitly.
while IFS= read -r job_label; do
  [ -n "$job_label" ] || continue
  launchctl remove "$job_label" >/dev/null 2>&1 || true
done < <(launchctl list 2>/dev/null | awk '/application\.org\.lecridusoir\.spots\.fin-service/ {print $3}')

while IFS= read -r orphan_pid; do
  case "$orphan_pid" in
    ''|*[!0-9]*) continue ;;
  esac
  [ "$orphan_pid" = "$$" ] || kill "$orphan_pid" >/dev/null 2>&1 || true
done < <(pgrep -f "/Le Cri Du Soir/Spots Runtime/Play-Fin-Service.command" 2>/dev/null || true)

while IFS= read -r orphan_pid; do
  case "$orphan_pid" in
    ''|*[!0-9]*) continue ;;
  esac
  [ "$orphan_pid" = "$$" ] || kill "$orphan_pid" >/dev/null 2>&1 || true
done < <(pgrep -f "/Le Cri Du Soir/Spots Runtime/Start-Spots.command" 2>/dev/null || true)

# Also stop any older Le Cri background session before the Spots system was installed.
LEGACY_STOP="${SCRIPT_DIR}/../Stop-BackgroundMusic.command"
if [ -x "$LEGACY_STOP" ]; then
  "$LEGACY_STOP" >/dev/null 2>&1 || true
fi

echo "Spots and worship background music stopped."
