#!/usr/bin/env bash
# EVERYDAY dual-waiter path (2026-12-06 live PASS with KK4ODA → KG9NI-2).
# Does NOT restart linbpq. Does NOT start the interim listen-hold sidecar.
#
# Ensures:
#   - lease-capable Aether (aetherd-lease-test) on 8900/8915
#   - INTERLOCK watcher (ATTACH PORT 5 while radio.hold / session lease)
# Then opens the Gateway AppImage.
#
# You: Modem ws://127.0.0.1:8915/v1, callsign KG9NI-2, Answer-on-open OFF,
# Gateway scan OFF. Click Start when ready. Idle Listening should leave linbpq
# scanning; inbound to KG9NI-2 should park then release (lease modem).
#
# Interim whole-Listening hold (old stopgap): bin/start-gateway-coexist.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEASE_DIR="${HOME}/AetherBench/radio-lease"
STATION_BIN="${HOME}/RadioPost/station-kg9ni/bin"
INTERLOCK_PY="${LEASE_DIR}/watch_radio_hold_interlock.py"
INTERLOCK_LOG="${LEASE_DIR}/watch-interlock.log"

mkdir -p "${ROOT}/logs"

cat <<'EOF'
=== Gateway everyday — dual waiter (lease Aether) ===
linbpq is NOT restarted.
No interim listen-hold sidecar (scan should keep stepping while idle Listening).

Modem:  ws://127.0.0.1:8915/v1
Callsign: KG9NI-2
See: STATION-EVERYDAY.md  TARGET.md  PROVE.md
EOF

if ! pgrep -f '/linbpq/linbpq64|/linbpq64' >/dev/null; then
  echo "WARN: linbpq64 does not look running — start the node yourself if needed." >&2
  echo "      This script will not start or restart it." >&2
fi

# If the old interim sidecar is still running, say so (do not kill unless Ernie asks)
if pgrep -f 'watch_gateway_hold.py' >/dev/null; then
  echo "WARN: watch_gateway_hold.py is running — that parks scan for whole Listening." >&2
  echo "      Everyday path does not need it. Stop it yourself if you want idle scan:" >&2
  echo "      pkill -f watch_gateway_hold.py" >&2
fi

echo
echo "=== 1. Lease-capable Aether on 8900/8915 ==="
if pgrep -f 'aetherd-lease-test --config' >/dev/null; then
  echo "   already running"
else
  if [[ -x "${LEASE_DIR}/swap-in.sh" ]]; then
    echo "   running swap-in.sh (same ports; does not stop linbpq)"
    bash "${LEASE_DIR}/swap-in.sh"
  else
    echo "ERROR: need aetherd-lease-test or ${LEASE_DIR}/swap-in.sh" >&2
    exit 1
  fi
fi

echo
echo "=== 2. INTERLOCK watcher (PORT 5 ATTACH while hold) ==="
if pgrep -f 'watch_radio_hold_interlock.py' >/dev/null; then
  echo "   already running"
else
  nohup python3 "$INTERLOCK_PY" >>"$INTERLOCK_LOG" 2>&1 &
  sleep 0.4
  echo "   started pid=$! → $INTERLOCK_LOG"
fi

echo
echo "=== 3. Open Gateway window ==="
echo "Leave Answer-on-open OFF. No Gateway scan."
echo "Click Start when ready to Listen as KG9NI-2."
exec "${STATION_BIN}/start-radiopost-gateway.sh" "$@"
