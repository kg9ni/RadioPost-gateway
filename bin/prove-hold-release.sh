#!/usr/bin/env bash
# Manual hold → watch → release prove. Does NOT restart linbpq.
# Uses the live lease Aether on :8915. Run only when you can watch FLRig / the node.
set -euo pipefail

HOLD_PY=/home/kg9ni/AetherBench/radio-lease/hold_radio.py
WATCH_LOG=/home/kg9ni/AetherBench/radio-lease/watch-interlock.log

cat <<'EOF'
=== Prove: radio.hold parks linbpq scan, then release resumes it ===

This is the "business at hand" story WITHOUT an inbound RadioPost caller.

Before you continue:
  1. linbpq should be running and scanning as usual.
  2. Lease Aether should be on 8915/8900 (aetherd-lease-test).
  3. INTERLOCK watcher should be running (watch_radio_hold_interlock.py).
  4. You can see FLRig / RigControl.

What will happen:
  - This script calls radio.hold on the live control port.
  - Scan should pause (host PENDING); watcher should ATTACH PORT 5.
  - You press Enter → radio.release → scan should resume.

It does NOT open Gateway and does NOT answer calls.
EOF

if [[ ! -f "$HOLD_PY" ]]; then
  echo "Missing $HOLD_PY" >&2
  exit 1
fi

if ! pgrep -f 'aetherd-lease-test' >/dev/null; then
  echo "aetherd-lease-test is not running. Start the client lease stack first:" >&2
  echo "  /home/kg9ni/AetherBench/radio-lease/start-for-ernie.sh" >&2
  echo "(That script does not stop linbpq.)" >&2
  exit 1
fi

if ! pgrep -f 'watch_radio_hold_interlock.py' >/dev/null; then
  echo "WARN: INTERLOCK watcher is not running — Mercury could still ATT during a hold." >&2
  echo "You can still prove scan pause; prefer starting the watcher via start-for-ernie.sh." >&2
fi

echo
read -r -p "Type YES to take a live hold now: " ans
if [[ "$ans" != "YES" ]]; then
  echo "Aborted — nothing held."
  exit 0
fi

echo
echo "Watcher log (tail): $WATCH_LOG"
echo "Watch FLRig: dial steps should stop while held."
echo

exec python3 "$HOLD_PY" hold --live "gateway-project prove (no inbound)"
