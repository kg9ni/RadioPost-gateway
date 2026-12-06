#!/usr/bin/env bash
# INTERIM ONLY: Gateway answering-window hold beside linbpq.
# Does NOT restart, stop, or reconnect linbpq.
#
# Everyday path (preferred after 2026-12-06 live PASS): start-gateway-everyday.sh
# — lease Aether parks on real KG9NI-2 traffic; idle Listening leaves scan free.
# See STATION-EVERYDAY.md and TARGET.md.
#
# This script's interim behavior: when Gateway is Started/Listening, the sidecar
# takes radio.hold so scan parks for that whole window; Stop releases.

#
# Ensures (if missing):
#   - lease-capable Aether on 8900/8915 (swap-in — linbpq stays up)
#   - INTERLOCK watcher (ATTACH PORT 5 while radio.hold)
#   - answering-window hold sidecar (watch_gateway_hold.py)
# Then opens the Gateway AppImage (keep answer_at_start off).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEASE_DIR="${HOME}/AetherBench/radio-lease"
STATION_BIN="${HOME}/RadioPost/station-kg9ni/bin"
WATCH_HOLD="${ROOT}/bin/watch_gateway_hold.py"
WATCH_LOG="${ROOT}/logs/watch-gateway-hold.log"
INTERLOCK_PY="${LEASE_DIR}/watch_radio_hold_interlock.py"
INTERLOCK_LOG="${LEASE_DIR}/watch-interlock.log"

mkdir -p "${ROOT}/logs"

cat <<'EOF'
=== Gateway coexist — INTERIM answering-window hold ===
linbpq is NOT restarted.

Target: Listening + linbpq scanning together; hold only on KG9NI-2 traffic.
Interim today: Start/Listening → radio.hold (scan parks); Stop → release.

See: TARGET.md and advocacy/feature-request-gateway-early-hold.md
EOF

if ! pgrep -f '/linbpq/linbpq64|/linbpq64' >/dev/null; then
  echo "WARN: linbpq64 does not look running — start the node yourself if needed." >&2
  echo "      This script will not start or restart it." >&2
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
echo "=== 3. Interim answering-window hold sidecar ==="
if pgrep -f 'watch_gateway_hold.py' >/dev/null; then
  echo "   already running"
else
  nohup python3 "$WATCH_HOLD" >>"$WATCH_LOG" 2>&1 &
  sleep 0.4
  echo "   started pid=$! → $WATCH_LOG"
fi
echo "   INTERIM: hold on Listening (scan parks); release on Stop."
echo "   Not the target always-on dual-waiter model."

echo
echo "=== 4. Open Gateway window ==="
echo "Modem: ws://127.0.0.1:8915/v1  |  Callsign: KG9NI-2"
echo "Leave Answer-on-open OFF. No Gateway scan."
echo "Click Start only when you accept parked scan for that window (or are watching)."
exec "${STATION_BIN}/start-radiopost-gateway.sh" "$@"
