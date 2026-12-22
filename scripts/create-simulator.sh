#!/usr/bin/env bash
# Creates a fresh simulator whose device type name matches a pattern, on the newest iOS runtime,
# and prints its id. Usage: scripts/create-simulator.sh "<regex>" <name>
# Example: scripts/create-simulator.sh '^iPhone 17 Pro$' AppStoreiPhone
set -euo pipefail
PATTERN="$1"
NAME="$2"
read -r TYPE RUNTIME < <(
  { xcrun simctl list devicetypes -j; echo '@@'; xcrun simctl list runtimes -j; } | python3 -c '
import json, re, sys
raw = sys.stdin.read().split("@@")
types = json.loads(raw[0])["devicetypes"]
runtimes = [r for r in json.loads(raw[1])["runtimes"] if r["isAvailable"] and r["platform"] == "iOS"]
pattern = re.compile(sys.argv[1])
runtimes.sort(key=lambda r: [int(x) for x in r["version"].split(".")], reverse=True)
for runtime in runtimes:
    supported = {t["identifier"] for t in runtime.get("supportedDeviceTypes", [])}
    matches = [t for t in types if pattern.search(t["name"]) and (not supported or t["identifier"] in supported)]
    if matches:
        print(matches[-1]["identifier"], runtime["identifier"]); sys.exit(0)
sys.exit("No simulator type matches " + sys.argv[1])
' "$PATTERN"
)
xcrun simctl create "$NAME" "$TYPE" "$RUNTIME"
