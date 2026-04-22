#!/usr/bin/env bash
# Gate presentation: presentation layer tests PASS; requires data gate passed.
# Usage: verify_presentation.sh <feature> [project_root]
set -e
GATE_ID="presentation"
SCRIPT_NAME="verify_presentation.sh"
DEP_GATE="data"
[ "$1" = "--help" ] || [ "$1" = "-h" ] && {
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Requires phases.$DEP_GATE.status == passed"
  echo "  Env: GRADLE_PRES_TASK — pin for multi-module Android (see task.md Gate trace)"
  exit 0
}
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
source "$SCRIPT_DIR/lib_resolve_gradle_tasks.sh"
source "$SCRIPT_DIR/lib_layer_test_scope.sh"
SYNC_SCRIPT="$SCRIPT_DIR/verify_task_md_tdd_sync.sh"
[ -f "$PROJECT_ROOT/scripts/verify_task_md_tdd_sync.sh" ] && SYNC_SCRIPT="$PROJECT_ROOT/scripts/verify_task_md_tdd_sync.sh"

cd "$PROJECT_ROOT"
resolve_gradle_presentation_task "$PROJECT_ROOT"
GRADLE_RUN_TASK="$RESOLVED_GRADLE_TASK"
G_TD="$GRADLE_TASK_SOURCE_DETAIL"

placeholder_ok=1
layer_placeholder_ban "$PROJECT_ROOT" presentation || placeholder_ok=0

dep_passed=$(python3 -c "import json; d=json.load(open('$VERIFY_FILE')); print(1 if d.get('phases',{}).get('$DEP_GATE',{}).get('status')=='passed' else 0)" 2>/dev/null || echo 0)

EXTRA=()
while IFS= read -r pat; do
  [ -n "$pat" ] && EXTRA+=(--tests "$pat")
done < <(layer_scope_list_tests "$PROJECT_ROOT" "$FEATURE" presentation)

if [ "${#EXTRA[@]}" -gt 0 ] && [ "$GRADLE_RUN_TASK" = "test" ]; then
  echo "$SCRIPT_NAME: scoped --tests require a layer-specific Gradle task; resolved task is \"test\"." >&2
  echo "Set GRADLE_PRES_TASK (e.g. :feature:foo:testDebugUnitTest) and re-run." >&2
  exit 1
fi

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
elif [ -f "$TASK_MD" ] && bash "$SYNC_SCRIPT" "$TASK_MD" presentation; then
  task_md_sync=1
fi

tdd_files_ok=0
TDD_FILES_SCRIPT="$PROJECT_ROOT/scripts/verify_tdd_files.sh"
if [ ! -f "$TDD_FILES_SCRIPT" ]; then
  # Fallback to skills directory if project script doesn't exist
  TDD_FILES_SCRIPT="$SCRIPT_DIR/../../../scripts/verify_tdd_files.sh"
fi

if [ -f "$TDD_FILES_SCRIPT" ] && [ -f "$TASK_MD" ]; then
  if bash "$TDD_FILES_SCRIPT" "$TASK_MD" presentation "$PROJECT_ROOT"; then
    tdd_files_ok=1
  fi
else
  tdd_files_ok=1 # Skip if script missing
fi

python3 << PY
import json, os, sys
from pathlib import Path
from datetime import datetime, timezone
gate="$GATE_ID"
script="$SCRIPT_NAME"
dep="$DEP_GATE"
f="$FEATURE"
vf=Path("$VERIFY_FILE")
vd=Path("$VERIFY_DIR")
dp=int("$dep_passed")
tp=int("$test_passed")
no=int("$notes_ok")
tms=int("$task_md_sync")
tmsk=int("$task_md_sync_skip")
ph=int("$placeholder_ok")
tdd_files_ok=int("$tdd_files_ok")
strict_ok = int("$strict_ok")
g_td = """$G_TD"""
_d = "skipped: sync script missing" if tmsk else "All layers: Green ☑ or Waiver:"
c=[
    {"id":"dep_data_passed","passed":bool(dp),"detail":dep+" gate passed"},
    {"id":"no_synthetic_placeholder","passed":bool(ph)},
    {"id":"test_passed","passed":bool(tp)},
    {"id":"notes_green","passed":bool(no)},
    {"id":"task_md_full_sync","passed":bool(tms),"detail":_d},
    {"id":"tdd_files_check", "passed": bool(tdd_files_ok), "detail": "Every Done ☑ component has a corresponding *Test.kt file"},
    {"id": "gradle_task_resolution", "passed": True, "detail": g_td},
]
if os.environ.get("STRICT_PHASE_TOKEN", "0") == "1" and os.environ.get("EXPECTED_PHASE_TOKEN"):
    c.append({
        "id": "strict_phase_token",
        "passed": bool(strict_ok),
        "detail": "EXPECTED_PHASE_TOKEN must appear in task.md",
    })
ok=all(x["passed"] for x in c)
if not ok:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not dp:
        print(f"  - dep_{dep}_passed: Previous gate failed. FIX: Verify and pass the {dep} gate before implementing presentation.", file=sys.stderr)
    if not ph:
        print("  - no_synthetic_placeholder: Found synthetic tests. FIX: Remove 'fail(\"RED gate...\")' from presentation tests.", file=sys.stderr)
    if not tp:
        print(f"  - test_passed: Gradle tests failed. FIX: Debug and pass the presentation layer tests via {GRADLE_RUN_TASK}.", file=sys.stderr)
    if not no:
        print("  - notes_green: Missing notes. FIX: Add 'Done verified' and 'PASSED' to the task.md notes column.", file=sys.stderr)
    if not tms:
        print("  - task_md_full_sync: task.md sync failed. FIX: Ensure all (Domain, Data, Presentation) rows in task.md are marked Done ☑.", file=sys.stderr)
    if not tdd_files_ok:
        print("  - tdd_files_check: Missing test files. FIX: Ensure every 'Done ☑' component in task.md has a corresponding *Test.kt file.", file=sys.stderr)

p={"status":"passed" if ok else "failed","timestamp":datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),"checks":c,"command":script+" "+f}
vd.mkdir(parents=True,exist_ok=True)
d=json.loads(vf.read_text(encoding="utf-8")) if vf.exists() else {"feature":f,"phases":{}}
d.setdefault("phases",{})[gate]=p
vf.write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding="utf-8")
print(json.dumps({"gate":gate,"status":p["status"],"checks":[x["id"] for x in c]}))
sys.exit(0 if ok else 1)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
