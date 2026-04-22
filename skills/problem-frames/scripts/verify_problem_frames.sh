#!/usr/bin/env bash
# Gate problem_frames: Problem Frames + RBF artifact.
# Usage: verify_problem_frames.sh <feature> [project_root]
# Exit: 0 if all checks pass. Writes phase_verification.json phases.problem_frames.
# --help: print usage.

set -e
GATE_ID="problem_frames"
SCRIPT_NAME="verify_problem_frames.sh"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  feature      Required. Phase 0 slug; artifact document/<feature>/problem_frames.md"
  echo "  project_root Optional. Default: current directory."
  echo "Exit: 0 if DoD passed. Updates JSON gate: $GATE_ID"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
DOC="$VERIFY_DIR/problem_frames.md"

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
low = content.lower()

checks.append({
    "id": "file_exists",
    "passed": doc_path.exists(),
    "detail": str(doc_path.name) if doc_path.exists() else f"problem_frames.md not found under document/{feature}/"
})

# RBF / required behavior section
has_rbf = bool(re.search(r"\bRBF\b|required behavior|requirement behavior|需求行為", content, re.I))
checks.append({"id": "rbf_section", "passed": has_rbf, "detail": "RBF or required behavior wording"})

# Shared phenomena / interface
has_phen = any(k in low for k in ("shared phenomenon", "phenomena", "介面", "interface", "共享"))
checks.append({"id": "phenomena_or_interface", "passed": has_phen})

# Machine vs domain / world
has_machine = "machine" in low or "機器" in content
has_domain = "domain" in low or "問題世界" in content or "環境" in content
checks.append({
    "id": "machine_and_context",
    "passed": has_machine and has_domain,
    "detail": "machine + domain/world/context"
})

all_passed = all(c["passed"] for c in checks)
if not all_passed:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not doc_path.exists():
        print(f"  - file_exists: {doc_path} not found. FIX: Create the problem_frames.md file in document/{feature}/.", file=sys.stderr)
    if not has_rbf:
        print("  - rbf_section: Missing RBF. FIX: Add an 'RBF' or 'Required Behavior' section to problem_frames.md.", file=sys.stderr)
    if not has_phen:
        print("  - phenomena_or_interface: Missing phenomena. FIX: Define 'Shared Phenomena' or 'Interfaces' in problem_frames.md.", file=sys.stderr)
    if not (has_machine and has_domain):
        print("  - machine_and_context: Incomplete context. FIX: Identify both 'Machine' and 'Domain' in problem_frames.md.", file=sys.stderr)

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
