#!/usr/bin/env bash
# Gate domain: domain layer unit tests PASS, no synthetic placeholder tests, task.md sync, optional notes.
# Usage: verify_domain.sh <feature> [project_root]
# Optional: document/<feature>/layer_test_scope.json → domain.tests for --tests
# Env: GRADLE_DOMAIN_TASK, STRICT_PHASE_TOKEN, EXPECTED_PHASE_TOKEN
set -e
GATE_ID="domain"
SCRIPT_NAME="verify_domain.sh"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Updates JSON gate: $GATE_ID"
  echo "  Env: GRADLE_DOMAIN_TASK, STRICT_PHASE_TOKEN, EXPECTED_PHASE_TOKEN"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
TASK_MD="$PROJECT_ROOT/task.md"
[ ! -f "$TASK_MD" ] && TASK_MD="$VERIFY_DIR/task.md"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_resolve_gradle_tasks.sh
source "$SCRIPT_DIR/lib_resolve_gradle_tasks.sh"
# shellcheck source=lib_layer_test_scope.sh
source "$SCRIPT_DIR/lib_layer_test_scope.sh"

SYNC_SCRIPT="$SCRIPT_DIR/verify_task_md_tdd_sync.sh"
[ -f "$PROJECT_ROOT/scripts/verify_task_md_tdd_sync.sh" ] && SYNC_SCRIPT="$PROJECT_ROOT/scripts/verify_task_md_tdd_sync.sh"

cd "$PROJECT_ROOT"
[ ! -f "./gradlew" ] && echo '{"gate":"domain","status":"failed","error":"gradlew not found"}' >&2 && exit 1

resolve_gradle_domain_task "$PROJECT_ROOT"
GRADLE_RUN_TASK="$RESOLVED_GRADLE_TASK"
G_TD="$GRADLE_TASK_SOURCE_DETAIL"

placeholder_ok=1
layer_placeholder_ban "$PROJECT_ROOT" domain || placeholder_ok=0

EXTRA=()
while IFS= read -r pat; do
  [ -n "$pat" ] && EXTRA+=(--tests "$pat")
done < <(layer_scope_list_tests "$PROJECT_ROOT" "$FEATURE" domain)

set +e
if [ "${#EXTRA[@]}" -gt 0 ]; then
  ./gradlew $GRADLE_RUN_TASK --no-daemon "${EXTRA[@]}" -q 2>&1
else
  ./gradlew $GRADLE_RUN_TASK --no-daemon -q 2>&1
fi
test_exit=$?
set -e
test_passed=0
[ "$test_exit" = "0" ] && test_passed=1

notes_ok=0
[ -f "$TASK_MD" ] && grep -qE "GREEN verified|Done verified" "$TASK_MD" 2>/dev/null && grep -q "PASSED" "$TASK_MD" 2>/dev/null && notes_ok=1
strict_ok=$(check_strict_phase_token "$TASK_MD")

task_md_sync=0
task_md_sync_skip=0
if [ ! -f "$SYNC_SCRIPT" ]; then
  task_md_sync_skip=1
  task_md_sync=1
elif [ -f "$TASK_MD" ] && bash "$SYNC_SCRIPT" "$TASK_MD" domain; then
  task_md_sync=1
fi

tdd_files_ok=0
TDD_FILES_SCRIPT="$PROJECT_ROOT/scripts/verify_tdd_files.sh"
if [ ! -f "$TDD_FILES_SCRIPT" ]; then
  # Fallback to skills directory if project script doesn't exist
  TDD_FILES_SCRIPT="$SCRIPT_DIR/../../../scripts/verify_tdd_files.sh"
fi

if [ -f "$TDD_FILES_SCRIPT" ] && [ -f "$TASK_MD" ]; then
  if bash "$TDD_FILES_SCRIPT" "$TASK_MD" domain "$PROJECT_ROOT"; then
    tdd_files_ok=1
  fi
else
  tdd_files_ok=1 # Skip if script missing
fi

python3 << PY
import json
import os
import sys
from pathlib import Path
from datetime import datetime, timezone

gate = "$GATE_ID"
script = "$SCRIPT_NAME"
feature = "$FEATURE"
verify_file = Path("$VERIFY_FILE")
verify_dir = Path("$VERIFY_DIR")
placeholder_ok = int("$placeholder_ok")
test_passed = int("$test_passed")
notes_ok = int("$notes_ok")
strict_ok = int("$strict_ok")
task_md_sync = int("$task_md_sync")
task_md_sync_skip = int("$task_md_sync_skip")
tdd_files_ok = int("$tdd_files_ok")
g_td = """$G_TD"""
_tmd = "skipped: verify_task_md_tdd_sync.sh missing" if task_md_sync_skip else "Domain rows: Done ☑ or Waiver: in Notes"

checks = [
    {"id": "no_synthetic_placeholder", "passed": bool(placeholder_ok), "detail": "no fail(\"RED gate…\") / *RedGatePlaceholder* in domain tests"},
    {"id": "test_passed", "passed": bool(test_passed), "detail": "domain Gradle task tests PASSED"},
    {"id": "notes_green", "passed": bool(notes_ok), "detail": "task.md: Done verified + PASSED (legacy: GREEN verified)"},
    {"id": "task_md_domain_sync", "passed": bool(task_md_sync), "detail": _tmd},
    {"id": "tdd_files_check", "passed": bool(tdd_files_ok), "detail": "Every Done ☑ component has a corresponding *Test.kt file"},
    {"id": "gradle_task_resolution", "passed": True, "detail": g_td},
]
if os.environ.get("STRICT_PHASE_TOKEN", "0") == "1" and os.environ.get("EXPECTED_PHASE_TOKEN"):
    checks.append({
        "id": "strict_phase_token",
        "passed": bool(strict_ok),
        "detail": "EXPECTED_PHASE_TOKEN must appear in task.md",
    })

all_passed = all(c["passed"] for c in checks)
if not all_passed:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not placeholder_ok:
        print("  - no_synthetic_placeholder: Found synthetic RED tests. FIX: Remove 'fail(\"RED gate...\")' or placeholders from domain tests.", file=sys.stderr)
    if not test_passed:
        print(f"  - test_passed: Gradle tests failed. FIX: Debug and pass the domain tests via {GRADLE_RUN_TASK}.", file=sys.stderr)
    if not notes_ok:
        print("  - notes_green: Missing verification notes. FIX: Add 'Done verified' and 'PASSED' keywords to the task.md notes column.", file=sys.stderr)
    if not task_md_sync:
        print("  - task_md_domain_sync: task.md sync failed. FIX: Mark domain rows as Done ☑ or add a 'Waiver: Reason' in task.md.", file=sys.stderr)
    if not tdd_files_ok:
        print("  - tdd_files_check: Missing test files. FIX: Ensure every 'Done ☑' component in task.md has a corresponding *Test.kt file.", file=sys.stderr)
    if os.environ.get("STRICT_PHASE_TOKEN", "0") == "1" and not strict_ok:
        print("  - strict_phase_token: Token mismatch. FIX: Ensure the exact EXPECTED_PHASE_TOKEN is present in task.md.", file=sys.stderr)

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
