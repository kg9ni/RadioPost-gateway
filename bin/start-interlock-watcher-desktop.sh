#!/usr/bin/env bash
# Desktop helper: INTERLOCK watcher only (PORT 5 attach while radio.hold / lease).
# Does NOT restart linbpq or Aether.
set -euo pipefail

LEASE_DIR="${HOME}/AetherBench/radio-lease"
INTERLOCK_PY="${LEASE_DIR}/watch_radio_hold_interlock.py"
INTERLOCK_LOG="${LEASE_DIR}/watch-interlock.log"

echo "=============================================="
echo "  INTERLOCK watcher (PORT 5)"
echo "=============================================="
echo "While Aether holds the radio, this keeps linbpq"
echo "from ATTACHing PORT 5 in a fighty way."
echo "linbpq / Aether are NOT restarted."
echo

if [[ ! -f "$INTERLOCK_PY" ]]; then
  echo "ERROR: missing $INTERLOCK_PY" >&2
  echo "Press Enter to close…"
  read -r _
  exit 1
fi

if pgrep -f 'watch_radio_hold_interlock.py' >/dev/null; then
  echo "Already running."
  pgrep -af 'watch_radio_hold_interlock.py' | head -3
else
  mkdir -p "$(dirname "$INTERLOCK_LOG")"
  nohup python3 "$INTERLOCK_PY" >>"$INTERLOCK_LOG" 2>&1 &
  sleep 0.4
  echo "Started. Log: $INTERLOCK_LOG"
fi

echo
echo "Press Enter to close…"
read -r _
