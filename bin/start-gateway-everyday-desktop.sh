#!/usr/bin/env bash
# Desktop wrapper: everyday Gateway dual-waiter (visible terminal).
# Does NOT restart linbpq.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EVERYDAY="${ROOT}/bin/start-gateway-everyday.sh"
STATION_BIN="${HOME}/RadioPost/station-kg9ni/bin"
APPS_DIR="${HOME}/RadioPost/station-kg9ni/apps"
# Newest Gateway AppImage (same rule as start-radiopost-gateway.sh / AppImage UPD8).
APP="$(ls -1 "$APPS_DIR"/RadioPost.Gateway_*_amd64.AppImage 2>/dev/null | sort -V | tail -n1 || true)"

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

# Exact port 8621 only — never match clerk RPMI :18621 (substring trap).
gateway_up() {
  ss -H -ltn 'sport = :8621' 2>/dev/null | grep -q .
}

if gateway_up; then
  echo "   Gateway already listening on 8621 — not starting a second copy."
else
  : >/tmp/radiopost-gateway-everyday.log
  # Detach from this helper terminal so Enter / X does not kill Gateway (SIGHUP).
  # setsid = new session; nohup ignores hangup from the helper.
  setsid nohup "$APP" >>/tmp/radiopost-gateway-everyday.log 2>&1 </dev/null &
  disown $! 2>/dev/null || true
  echo "   started Gateway AppImage (detached)"
  # Confirm the window/process actually came up (AppImage can exit quietly).
  up=0
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    if gateway_up || pgrep -f 'radiopost-gateway-app' >/dev/null; then
      up=1
      break
    fi
    sleep 0.3
  done
  if [[ "$up" -eq 1 ]]; then
    echo "   OK — Gateway is up (panel http://127.0.0.1:8621/)"
  else
    echo "   ERROR: Gateway did not stay running. Last log lines:" >&2
    tail -n 30 /tmp/radiopost-gateway-everyday.log 2>/dev/null | sed 's/^/     /' >&2 || true
    echo "   Press Enter to close…"
    read -r _
    exit 1
  fi
fi

echo
echo "OK — everyday stack ready."
echo "Click Start in Gateway when you want Listening as KG9NI-2."
echo "How-to: ${ROOT}/STATION-EVERYDAY.md"
echo
echo "Press Enter to close this helper window (Gateway stays open)…"
read -r _
