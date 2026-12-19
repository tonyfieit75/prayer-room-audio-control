#!/bin/zsh
set -u

LOG_DIR="$HOME/Library/Logs/Le Cri Du Soir"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$LOG_DIR"

# The production readiness check owns startup order and forcibly reconnects
# both Audio Hijack sessions after every required Loopback device is attached.
"$SCRIPT_DIR/Ensure-Production-Audio.command"
/usr/bin/open -gj -a "/Applications/Farrago.app"
/usr/bin/open -gj -a "/Applications/Elgato Stream Deck.app"

printf '%s production audio applications requested\n' "$(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_DIR/production-audio-startup.log"

