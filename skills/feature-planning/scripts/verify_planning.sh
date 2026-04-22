#!/usr/bin/env bash
# Gate planning: implementation_plan + task.md.
# Usage: verify_planning.sh <feature> [project_root]
set -e
GATE_ID="planning"
SCRIPT_NAME="verify_planning.sh"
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
IMPL_PLAN="$VERIFY_DIR/implementation_plan.md"
TASK_MD="$VERIFY_DIR/task.md"
[ ! -f "$TASK_MD" ] && TASK_MD="$PROJECT_ROOT/task.md"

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
impl_path = Path("$IMPL_PLAN")
task_path = Path("$TASK_MD")
verify_file = Path("$VERIFY_FILE")
verify_dir = Path("$VERIFY_DIR")

impl_content = impl_path.read_text(encoding="utf-8", errors="replace") if impl_path.exists() else ""
task_content = task_path.read_text(encoding="utf-8", errors="replace") if task_path.exists() else ""

checks = []
checks.append({
    "id": "impl_plan_exists",
    "passed": impl_path.exists(),
    "detail": impl_path.name if impl_path.exists() else "implementation_plan not found"
})
checks.append({
    "id": "task_md_exists",
    "passed": task_path.exists(),
    "detail": "task.md" if task_path.exists() else "task.md not found"
})

task_lower = task_content.lower()
table_ok = sum(1 for h in ["component", "bdd", "done", "notes"] if h in task_lower) >= 3 and ("|" in task_content or "---" in task_content)
checks.append({"id": "task_has_table", "passed": table_ok})

has_bdd = bool(re.search(r"SC-\w+", impl_content)) or "bdd" in impl_content.lower()
checks.append({"id": "plan_has_bdd_ref", "passed": has_bdd})

has_layers = "domain" in task_lower and ("data" in task_lower or "presentation" in task_lower)
checks.append({"id": "layer_order", "passed": has_layers})

if os.environ.get("VERIFY_PLANNING_STRICT", "") == "1":
    has_gate_trace = "## gate trace" in task_lower
    has_phase_token = "phase_token=" in task_lower
    checks.append({
        "id": "gate_trace",
        "passed": bool(has_gate_trace and has_phase_token),
        "detail": "VERIFY_PLANNING_STRICT=1 requires ## Gate trace and PHASE_TOKEN= line",
    })

if os.environ.get("VERIFY_PLANNING_STRICT", "") == "2":
    proj_root = Path("$PROJECT_ROOT")
    settings = proj_root / "settings.gradle.kts"
    if not settings.exists():
        settings = proj_root / "settings.gradle"
    multi = False
    if settings.exists():
        stg = settings.read_text(encoding="utf-8", errors="replace")
        if ":core:domain" in stg and (":core:data" in stg or ":feature:" in stg):
            multi = True
    pins_ok = all(k in task_content for k in ("GRADLE_DOMAIN_TASK", "GRADLE_DATA_TASK", "GRADLE_PRES_TASK"))
    checks.append({
        "id": "gradle_pins_in_task_md",
        "passed": (not multi) or pins_ok,
        "detail": "VERIFY_PLANNING_STRICT=2 requires GRADLE_DOMAIN_TASK, GRADLE_DATA_TASK, GRADLE_PRES_TASK in task.md when :core:domain and (:core:data or :feature:) detected in settings",
    })

all_passed = all(c["passed"] for c in checks)
if not all_passed:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not impl_path.exists():
        print(f"  - impl_plan_exists: {impl_path} not found. FIX: Create implementation_plan.md in document/{feature}/.", file=sys.stderr)
    if not task_path.exists():
        print(f"  - task_md_exists: {task_path} not found. FIX: Create task.md in project root or document/{feature}/.", file=sys.stderr)
    if not table_ok:
        print("  - task_has_table: Missing task table. FIX: Add a table with Component, BDD, Done, Notes to task.md.", file=sys.stderr)
    if not has_bdd:
        print("  - plan_has_bdd_ref: Missing BDD link. FIX: Reference SC-ID (e.g. SC-01) in implementation_plan.md.", file=sys.stderr)
    if not has_layers:
        print("  - layer_order: Missing Clean Architecture layers. FIX: Ensure task.md contains Domain, Data, and Presentation rows.", file=sys.stderr)

status = "passed" if all_passed else "failed"
timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
record = {"status": status, "timestamp": timestamp, "checks": checks, "command": script + " " + feature}

verify_dir.mkdir(parents=True, exist_ok=True)
data = json.loads(verify_file.read_text(encoding="utf-8")) if verify_file.exists() else {"feature": feature, "phases": {}}
if "phases" not in data:
    data["phases"] = {}
data["phases"][gate] = record
verify_file.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")

print(json.dumps({"gate": gate, "status": status, "checks": [c["id"] for c in checks]}))
sys.exit(0 if all_passed else 1)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
