#!/usr/bin/env bash
# Read-only health check for Gateway + linbpq coexistence.
# Does NOT start, stop, or restart linbpq, aetherd, Gateway, or adapters.
set -euo pipefail

ok=0
warn=0

say() { printf '%s\n' "$*"; }
pass() { say "  OK  $*"; ok=$((ok + 1)); }
fail() { say "  --  $*"; warn=$((warn + 1)); }

say "=== RadioPost Gateway stack check (read-only) ==="
say ""

say "linbpq"
if pgrep -f '/linbpq/linbpq64|/linbpq64' >/dev/null; then
  pass "linbpq64 is running"
else
  fail "linbpq64 not found in process list"
fi

say ""
say "Aether control / host"
if ss -tln 2>/dev/null | grep -q '127.0.0.1:8915'; then
  pass "control listening on 127.0.0.1:8915"
else
  fail "nothing listening on 127.0.0.1:8915"
fi
if ss -tln 2>/dev/null | grep -q '127.0.0.1:8900'; then
  pass "host listening on 127.0.0.1:8900 (linbpq PORT 5 door)"
else
  fail "nothing listening on 127.0.0.1:8900"
fi
if pgrep -f 'aetherd-lease-test' >/dev/null; then
  pass "aetherd-lease-test is up (lease-capable Aether)"
elif pgrep -f '[a]etherd' >/dev/null; then
  pass "aetherd is up (check whether this build supports radio.hold)"
else
  fail "no aetherd process found"
fi

say ""
say "Lease helpers (hold scan for sessions; linbpq never restarted by these)"
if ss -tln 2>/dev/null | grep -q '127.0.0.1:8615'; then
  pass "radiopost-aether listening on 127.0.0.1:8615 (client path; Gateway uses 8915)"
else
  fail "no adapter on 8615 (ok — Gateway pass 1 uses raw 8915)"
fi
if pgrep -f 'watch_radio_hold_interlock.py' >/dev/null; then
  pass "INTERLOCK watcher is running"
else
  fail "INTERLOCK watcher not running (needed when using radio.hold)"
fi
if pgrep -f 'watch_gateway_hold.py' >/dev/null; then
  pass "interim answering-window hold sidecar is running (not target early-hold)"
else
  fail "interim hold sidecar not running (optional unless using start-gateway-coexist.sh)"
fi

say ""
say "FLRig"
if ss -tln 2>/dev/null | grep -q ':12345'; then
  pass "flrig port 12345 is listening"
else
  fail "flrig not listening on 12345"
fi

say ""
say "Gateway config (~/.radiopost-gateway/gateway.json)"
GW_JSON="${HOME}/.radiopost-gateway/gateway.json"
if [[ -f "$GW_JSON" ]]; then
  python3 - "$GW_JSON" <<'PY'
import json, sys
from pathlib import Path
d = json.loads(Path(sys.argv[1]).read_text())
cs = d.get("callsign")
modem = d.get("modem")
answer = d.get("answer_at_start")
rules = d.get("operator_checks_rules")
print(f"  callsign={cs}")
print(f"  modem={modem}")
print(f"  answer_at_start={answer}")
print(f"  operator_checks_rules={rules}")
bad = []
if cs != "KG9NI-2":
    bad.append("callsign should be KG9NI-2 (BBS keeps KG9NI-1)")
if modem != "ws://127.0.0.1:8915/v1":
    bad.append("modem should be ws://127.0.0.1:8915/v1 for pass 1")
if answer is True:
    bad.append("answer_at_start is on — clear it until you can watch")
if rules is not True:
    bad.append("operator_checks_rules should be true on this station")
for b in bad:
    print(f"  WARN {b}")
sys.exit(1 if bad else 0)
PY
  if [[ $? -eq 0 ]]; then
    pass "gateway.json looks safe for pass 1"
  else
    fail "gateway.json needs attention (see WARN lines above)"
  fi
  if [[ -f "${HOME}/.radiopost-gateway/record.json" ]]; then
    pass "registration record present (record.json)"
  else
    fail "no record.json — register with the post office before answering"
  fi
else
  fail "gateway.json missing — open Gateway Setup once"
fi

say ""
say "Gateway window"
if pgrep -f 'RadioPost.Gateway_.*AppImage|RadioPost Gateway' >/dev/null; then
  pass "a Gateway process appears to be running"
else
  say "  ..  Gateway window not running (start it when you are ready to watch)"
fi

say ""
say "Summary: ${ok} ok, ${warn} gaps/warnings"
say "This check changed nothing. Next: see PROVE.md"
exit 0
