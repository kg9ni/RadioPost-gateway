#!/usr/bin/env bash
# Desktop wrapper: everyday Gateway dual-waiter (visible terminal).
# Does NOT restart linbpq.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EVERYDAY="${ROOT}/bin/start-gateway-everyday.sh"
STATION_BIN="${HOME}/RadioPost/station-kg9ni/bin"
APP="${STATION_BIN}/../apps/RadioPost.Gateway_0.1.0-beta.51_amd64.AppImage"
# Resolve AppImage the same way as start-radiopost-gateway.sh
if [[ ! -x "$APP" ]]; then
  APP="${HOME}/RadioPost/station-kg9ni/apps/RadioPost.Gateway_0.1.0-beta.51_amd64.AppImage"
fi

echo "=============================================="
echo "  RadioPost Gateway — EVERYDAY dual waiter"
echo "=============================================="
echo "Lease Aether + INTERLOCK (if needed) + Gateway window."
echo "No interim listen-hold sidecar."
echo "linbpq is NOT restarted."
echo
echo "In Gateway: callsign KG9NI-2, modem ws://127.0.0.1:8915/v1"
echo "Answer-on-open OFF, Gateway scan OFF, then click Start."
echo

if [[ ! -x "$EVERYDAY" ]]; then
  echo "ERROR: missing $EVERYDAY" >&2
  echo "Press Enter to close…"
  read -r _
  exit 1
fi

# Run everyday up to (but not) exec of the AppImage — start pieces, then launch AppImage ourselves
# so this terminal stays open with instructions.
LEASE_DIR="${HOME}/AetherBench/radio-lease"
INTERLOCK_PY="${LEASE_DIR}/watch_radio_hold_interlock.py"
INTERLOCK_LOG="${LEASE_DIR}/watch-interlock.log"

if ! pgrep -f '/linbpq/linbpq64|/linbpq64' >/dev/null; then
  echo "WARN: linbpq does not look running. Start Desktop → linbpq64 first." >&2
fi

if pgrep -f 'watch_gateway_hold.py' >/dev/null; then
  echo "NOTE: interim watch_gateway_hold.py is running (parks scan while Listening)."
  echo "      Everyday path does not need it. Optional: pkill -f watch_gateway_hold.py"
  echo
fi

echo "=== 1. Lease Aether on 8900/8915 ==="
if pgrep -f 'aetherd-lease-test --config' >/dev/null; then
  echo "   already running"
else
  if [[ -x "${LEASE_DIR}/swap-in.sh" ]]; then
    bash "${LEASE_DIR}/swap-in.sh"
  else
    echo "ERROR: need Aether HF Lease Start / swap-in.sh" >&2
    echo "Press Enter to close…"
    read -r _
    exit 1
  fi
fi

echo "=== 2. INTERLOCK watcher ==="
if pgrep -f 'watch_radio_hold_interlock.py' >/dev/null; then
  echo "   already running"
else
  nohup python3 "$INTERLOCK_PY" >>"$INTERLOCK_LOG" 2>&1 &
  sleep 0.4
  echo "   started → $INTERLOCK_LOG"
fi

echo "=== 3. Gateway window ==="
if [[ ! -x "$APP" ]]; then
  echo "ERROR: missing Gateway AppImage: $APP" >&2
  echo "Press Enter to close…"
  read -r _
  exit 1
fi

if ss -ltn 2>/dev/null | grep -q ':8621 '; then
  echo "   Gateway already listening on 8621 — not starting a second copy."
else
  "$APP" >/tmp/radiopost-gateway-everyday.log 2>&1 &
  echo "   started Gateway AppImage"
fi

echo
echo "OK — everyday stack ready."
echo "Click Start in Gateway when you want Listening as KG9NI-2."
echo "How-to: ${ROOT}/STATION-EVERYDAY.md"
echo
echo "Press Enter to close this helper window (Gateway stays open)…"
read -r _
