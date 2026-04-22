#!/usr/bin/env bash
# Gate context_spec: Pattern Language + BDD + DBC.
# Usage: verify_context_spec.sh <feature> [project_root]
# Optional: VERIFY_CONTEXT_SPEC_TIME=1 — if spec mentions time-grouping keywords, require ZoneId / calendar-day wording.
set -e
GATE_ID="context_spec"
SCRIPT_NAME="verify_context_spec.sh"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Updates JSON gate: $GATE_ID"
  echo "  Optional env: VERIFY_CONTEXT_SPEC_TIME=1"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
DOC="$VERIFY_DIR/context_spec.md"

python3 << PY
import json
import os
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
    "detail": str(doc_path.name) if doc_path.exists() else f"context_spec.md not found under document/{feature}/"
})

low = content.lower()
has_pl = any(k in low for k in ("pattern language", "tech stack", "architecture", "architectural"))
checks.append({"id": "pattern_language", "passed": has_pl})

has_gherkin = "given" in low and "when" in low and "then" in low
has_scenario = bool(re.search(r"SC-\w+|\bscenario\b", content, re.I)) or "scenario" in low
checks.append({"id": "gherkin", "passed": has_gherkin and has_scenario})

has_contract = any(k in low for k in ("precondition", "postcondition", "contract", "require(", "check("))
checks.append({"id": "contract_table", "passed": has_contract})

has_uc = "use case" in low and ("orchestrat" in low or "repository" in low or "viewmodel" in low)
checks.append({"id": "use_case_ownership", "passed": has_uc})

if os.environ.get("VERIFY_CONTEXT_SPEC_TIME", "") == "1":
    time_keys = (
        "forecast", "aggregate", "daily", "3-hour", "3 h", "calendar day",
        "曆日", "group by day", "epochday", "localdate",
    )
    time_sensitive = any(k in low for k in time_keys)
    has_tz = (
        "zoneid" in low
        or "zone id" in low
        or "曆日" in content
        or "calendar day" in low
        or "local date" in low
        or "systemdefault" in low.replace(" ", "")
    )
    checks.append({
        "id": "calendar_time_contract",
        "passed": (not time_sensitive) or has_tz,
        "detail": "Time-grouping specs need ZoneId/calendar-day wording (VERIFY_CONTEXT_SPEC_TIME=1)",
    })

all_passed = all(c["passed"] for c in checks)
if not all_passed:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not doc_path.exists():
        print(f"  - file_exists: {doc_path} not found. FIX: Create the context_spec.md file in document/{feature}/.", file=sys.stderr)
    if not has_pl:
        print("  - pattern_language: Missing tech stack. FIX: Add a 'Pattern Language' or 'Architecture' section to context_spec.md.", file=sys.stderr)
    if not (has_gherkin and has_scenario):
        print("  - gherkin: Missing BDD scenarios. FIX: Add Gherkin scenarios (Given/When/Then) to context_spec.md.", file=sys.stderr)
    if not has_contract:
        print("  - contract_table: Missing DBC. FIX: Add a 'Precondition/Postcondition' or 'Contract' table to context_spec.md.", file=sys.stderr)
    if not has_uc:
        print("  - use_case_ownership: Missing Ownership. FIX: Define Use Case and Repository ownership in context_spec.md.", file=sys.stderr)
    if os.environ.get("VERIFY_CONTEXT_SPEC_TIME", "") == "1" and not checks[-1]["passed"]:
         print("  - calendar_time_contract: Time spec issue. FIX: Specify ZoneId/calendar-day handling in context_spec.md.", file=sys.stderr)

status = "passed" if all_passed else "failed"
timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
record = {"status": status, "timestamp": timestamp, "checks": checks, "command": script + " " + feature}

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
