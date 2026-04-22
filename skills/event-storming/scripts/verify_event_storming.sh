#!/usr/bin/env bash
# Gate event_storming: Event Storming artifact.
# Usage: verify_event_storming.sh <feature> [project_root]
set -e
GATE_ID="event_storming"
SCRIPT_NAME="verify_event_storming.sh"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Updates JSON gate: $GATE_ID"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
DOC="$VERIFY_DIR/event_storming.md"

python3 << PY
import json
import re
import sys
from pathlib import Path
from datetime import datetime, timezone

gate = "$GATE_ID"
script = "$SCRIPT_NAME"
feature = "$FEATURE"
doc_path = Path("$DOC")
verify_file = Path("$VERIFY_FILE")
verify_dir = Path("$VERIFY_DIR")

checks = []
content = ""
if doc_path.exists():
    content = doc_path.read_text(encoding="utf-8", errors="replace")

checks.append({
    "id": "file_exists",
    "passed": doc_path.exists(),
    "detail": str(doc_path.name) if doc_path.exists() else f"event_storming.md not found under document/{feature}/"
})

event_count = 0
if content:
    event_count = len(re.findall(
        r"Domain Event|Event\s*[:\|]|\b[A-Z][a-z]+(?:ed|ified|loaded|shown|updated)\b",
        content, re.MULTILINE
    ))
    if event_count < 1:
        event_count = len(re.findall(r"-\s+[A-Za-z]+ed[A-Za-z]*", content))
checks.append({
    "id": "domain_events_present",
    "passed": event_count >= 1,
    "detail": f"count={event_count}"
})

has_cmd = "command" in content.lower() and ("actor" in content.lower() or "|" in content)
checks.append({"id": "command_table", "passed": bool(has_cmd)})

has_sticky = "sticky" in content.lower() or "android mapping" in content.lower() or "mapping" in content.lower()
checks.append({"id": "sticky_mapping", "passed": has_sticky})

has_bc = "bounded context" in content.lower()
checks.append({"id": "bounded_context", "passed": has_bc})

has_compensation = "compensation" in content.lower() or "revert" in content.lower()
checks.append({"id": "compensation_column", "passed": has_compensation, "detail": "Command table must include a Compensation column"})

all_passed = all(c["passed"] for c in checks)
if not all_passed:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not doc_path.exists():
        print(f"  - file_exists: {doc_path} not found. FIX: Create the event_storming.md file in document/{feature}/.", file=sys.stderr)
    elif event_count < 1:
        print("  - domain_events_present: No past-tense events found. FIX: Add past-tense events (e.g. ItemCreated) to event_storming.md.", file=sys.stderr)
    if not has_cmd:
        print("  - command_table: Missing commands. FIX: Add a 'Command' or 'Actor | Command' section to event_storming.md.", file=sys.stderr)
    if not has_sticky:
        print("  - sticky_mapping: Missing mapping. FIX: Add an 'Android Mapping' or 'Sticky Note' section to event_storming.md.", file=sys.stderr)
    if not has_bc:
        print("  - bounded_context: Missing context. FIX: Define the 'Bounded Context' name in event_storming.md.", file=sys.stderr)
    if not has_compensation:
        print("  - compensation_column: Missing compensation. FIX: Add a 'Compensation / Revert' column to the Command table.", file=sys.stderr)

status = "passed" if all_passed else "failed"
timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
record = {
    "status": status,
    "timestamp": timestamp,
    "checks": checks,
    "command": script + " " + feature
}

verify_dir.mkdir(parents=True, exist_ok=True)
if verify_file.exists():
    data = json.loads(verify_file.read_text(encoding="utf-8"))
else:
    data = {"feature": feature, "phases": {}}
if "phases" not in data:
    data["phases"] = {}
data["phases"][gate] = record
verify_file.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")

print(json.dumps({"gate": gate, "status": status, "checks": [c["id"] for c in checks]}))
sys.exit(0 if all_passed else 1)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
