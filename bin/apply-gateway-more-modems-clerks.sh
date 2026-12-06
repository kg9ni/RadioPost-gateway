#!/usr/bin/env bash
# Point Gateway more_modems at RPMI adapters on clerk RP faces.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)/linbpq-coexist"
# if layout differs:
ADAPT="/home/kg9ni/linbpq-coexist/bin/start-clerk-rpmi-adapters.sh"
[[ -x "$ADAPT" ]] && "$ADAPT" || true
python3 - <<'PY'
import json
from pathlib import Path
p = Path.home() / ".radiopost-gateway" / "gateway.json"
data = json.loads(p.read_text())
data["more_modems"] = [
    "127.0.0.1:8620",
    "127.0.0.1:8621",
    "127.0.0.1:8622",
    "127.0.0.1:8623",
]
data["operator_checks_rules"] = True
p.write_text(json.dumps(data, indent=2) + "\n")
print("more_modems:", *data["more_modems"], sep="\n  ")
print("Stop then Start Gateway Listening after adapters are up.")
PY
