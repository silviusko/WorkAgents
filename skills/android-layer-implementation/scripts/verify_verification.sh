#!/usr/bin/env bash
# Gate verification: matrix, walkthrough, coverage, task sync, etc.
# Usage: verify_verification.sh <feature> [project_root]
set -e
GATE_ID="verification"
SCRIPT_NAME="verify_verification.sh"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Updates JSON gate: $GATE_ID"
  echo "  Env: VERIFY_COVERAGE_THRESHOLD — default 1 (enforce Kover); set 0 only to explicitly waive merged Kover gate"
  echo "       COVERAGE_THRESHOLD_MAX_ATTEMPTS — default 2 (attempt 1, supplement, attempt 2)"
  echo "       COVERAGE_SUPPLEMENT_SCRIPT — hook before attempt 2 (default: scripts/coverage_supplement_tests.sh)"
  echo "       COVERAGE_THRESHOLD_SOFT=1 — soft-pass after failed attempts (recorded in log)"
  echo "       GRADLE_COVERAGE_TASK / GRADLE_KOVER_TASK — coverage refresh order when set"
  echo "       KOVER_EXCLUDE_PACKAGE_PREFIXES — passed to verify_kover_threshold.sh"
  echo "       VERIFY_VERIFICATION_REQUIRES_CODE_REVIEW — default 0; set 1 to require phases.code_review passed"
  echo "       VERIFY_VERIFICATION_REQUIRES_QA — default 0; set 1 to require phases.qa passed"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
MATRIX="$VERIFY_DIR/verification_matrix.md"
WALK="$VERIFY_DIR/walkthrough.md"
[ ! -f "$WALK" ] && WALK="$PROJECT_ROOT/walkthrough.md"
TASK_MD="$VERIFY_DIR/task.md"
[ ! -f "$TASK_MD" ] && TASK_MD="$PROJECT_ROOT/task.md"
SKILLS_ROOT="${SKILLS_ROOT:-$HOME/.agents/skills}"
IMPL_SYNC="$SKILLS_ROOT/android-layer-implementation/scripts/verify_task_md_tdd_sync.sh"
PROJ_SYNC="$PROJECT_ROOT/scripts/verify_task_md_tdd_sync.sh"
SYNC_SCRIPT=""
[ -f "$PROJ_SYNC" ] && SYNC_SCRIPT="$PROJ_SYNC"
[ -z "$SYNC_SCRIPT" ] && [ -f "$IMPL_SYNC" ] && SYNC_SCRIPT="$IMPL_SYNC"
V_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_MATRIX_AUTO="$PROJECT_ROOT/scripts/verify_verification_matrix_auto.sh"
PROJ_WALK_AUTO="$PROJECT_ROOT/scripts/verify_walkthrough_auto.sh"
PROJ_LESSONS="$PROJECT_ROOT/scripts/verify_lessons_learned.sh"
MATRIX_AUTO_SCRIPT="$V_DIR/verify_verification_matrix_auto.sh"
WALK_AUTO_SCRIPT="$V_DIR/verify_walkthrough_auto.sh"
LESSONS_SCRIPT="$V_DIR/verify_lessons_learned.sh"
[ -f "$PROJ_MATRIX_AUTO" ] && MATRIX_AUTO_SCRIPT="$PROJ_MATRIX_AUTO"
[ -f "$PROJ_WALK_AUTO" ] && WALK_AUTO_SCRIPT="$PROJ_WALK_AUTO"
[ -f "$PROJ_LESSONS" ] && LESSONS_SCRIPT="$PROJ_LESSONS"
PROJ_KOVER_THR="$PROJECT_ROOT/scripts/verify_kover_threshold.sh"
KOVER_THR_SCRIPT="$V_DIR/verify_kover_threshold.sh"
[ -f "$PROJ_KOVER_THR" ] && KOVER_THR_SCRIPT="$PROJ_KOVER_THR"
THR_SCRIPT=""
if [ -f "$KOVER_THR_SCRIPT" ]; then
  THR_SCRIPT="$KOVER_THR_SCRIPT"
fi

cd "$PROJECT_ROOT"

if [ "${VERIFY_VERIFICATION_REQUIRES_CODE_REVIEW:-0}" = "1" ]; then
  cr_ok=0
  if [ -f "$VERIFY_FILE" ]; then
    cr_ok=$(python3 -c "import json; d=json.load(open('$VERIFY_FILE')); print(1 if d.get('phases',{}).get('code_review',{}).get('status')=='passed' else 0)" 2>/dev/null || echo 0)
  fi
  if [ "$cr_ok" != "1" ]; then
    echo '{"gate":"verification","status":"failed","error":"code_review gate not passed (set VERIFY_VERIFICATION_REQUIRES_CODE_REVIEW=0 to skip)"}' >&2
    exit 1
  fi
fi

if [ "${VERIFY_VERIFICATION_REQUIRES_QA:-0}" = "1" ]; then
  qa_ok=0
  if [ -f "$VERIFY_FILE" ]; then
    qa_ok=$(python3 -c "import json; d=json.load(open('$VERIFY_FILE')); print(1 if d.get('phases',{}).get('qa',{}).get('status')=='passed' else 0)" 2>/dev/null || echo 0)
  fi
  if [ "$qa_ok" != "1" ]; then
    echo '{"gate":"verification","status":"failed","error":"qa gate not passed (set VERIFY_VERIFICATION_REQUIRES_QA=0 to skip)"}' >&2
    exit 1
  fi
fi

run_coverage_reports() {
  if [ -n "${GRADLE_COVERAGE_TASK:-}" ]; then
    ./gradlew "$GRADLE_COVERAGE_TASK" --no-daemon -q && return 0
    return 1
  fi
  if [ -n "${GRADLE_KOVER_TASK:-}" ]; then
    ./gradlew "$GRADLE_KOVER_TASK" --no-daemon -q && return 0
    return 1
  fi
  if ./gradlew koverXmlReport --no-daemon -q; then return 0; fi
  if ./gradlew koverDomainDataReport --no-daemon -q; then return 0; fi
  return 1
}

task_md_sync=0
task_md_sync_skip=0
if [ -z "$SYNC_SCRIPT" ]; then
  task_md_sync_skip=1
  task_md_sync=1
elif [ -f "$TASK_MD" ] && bash "$SYNC_SCRIPT" "$TASK_MD" presentation; then
  task_md_sync=1
fi
./gradlew test --no-daemon -q 2>/dev/null && run1=1 || run1=0
./gradlew test --no-daemon -q 2>/dev/null && run2=1 || run2=0
tests_twice=0
[ "$run1" = "1" ] && [ "$run2" = "1" ] && tests_twice=1
matrix_exists=0
[ -f "$MATRIX" ] && matrix_exists=1
matrix_columns=0
if [ -f "$MATRIX" ]; then
  content=$(cat "$MATRIX")
  echo "$content" | grep -qi "BDD ID" && echo "$content" | grep -qi "Type" && matrix_columns=1
fi
walkthrough_exists=0
[ -f "$WALK" ] && [ -s "$WALK" ] && walkthrough_exists=1
coverage_done=0
if run_coverage_reports 2>/dev/null; then
  coverage_done=1
fi

coverage_threshold_pass=0
coverage_threshold_skip=0
jt_soft_used=0
jt_attempts_done=0
JT_LOG="$VERIFY_DIR/coverage_threshold_runs.md"
export JT_LOG_PATH="$JT_LOG"
export JT_SOFT_USED="0"
export JT_ATTEMPTS="0"

COV_VERIFY="${VERIFY_COVERAGE_THRESHOLD:-1}"

if [ "$COV_VERIFY" = "0" ]; then
  coverage_threshold_skip=1
  coverage_threshold_pass=1
elif [ -z "$THR_SCRIPT" ] || [ ! -f "$THR_SCRIPT" ]; then
  coverage_threshold_skip=1
  coverage_threshold_pass=0
  mkdir -p "$VERIFY_DIR"
  {
    echo "# Kover coverage threshold — $FEATURE"
    echo ""
    echo "FAIL: \`verify_kover_threshold.sh\` not found under \`scripts/\`. Restore the script or set \`VERIFY_COVERAGE_THRESHOLD=0\` to explicitly waive the merged Kover gate."
  } > "$JT_LOG"
elif [ "$coverage_done" != "1" ]; then
  coverage_threshold_pass=0
  {
    echo "# Kover coverage threshold — $FEATURE"
    echo "Skipped: initial coverage task failed (see coverage_done check)."
  } > "$JT_LOG"
  export JT_ATTEMPTS="0"
else
  MAX_ATTEMPTS="${COVERAGE_THRESHOLD_MAX_ATTEMPTS:-2}"
  _default_supplement="$PROJECT_ROOT/scripts/coverage_supplement_tests.sh"
  [ ! -f "$_default_supplement" ] && _default_supplement="$V_DIR/coverage_supplement_tests.sh"
  SUPPLEMENT="${COVERAGE_SUPPLEMENT_SCRIPT:-$_default_supplement}"
  mkdir -p "$VERIFY_DIR"
  {
    echo "# Kover coverage threshold attempts — $FEATURE"
    echo ""
    echo "- **max_attempts**: $MAX_ATTEMPTS (\`COVERAGE_THRESHOLD_MAX_ATTEMPTS\`)"
    echo "- **VERIFY_COVERAGE_THRESHOLD**: ${VERIFY_COVERAGE_THRESHOLD:-1}"
    echo "- **threshold script**: \`$THR_SCRIPT\`"
    echo "- **supplement**: \`$SUPPLEMENT\` (executable runs once before attempt 2 when MAX_ATTEMPTS=2)"
    echo "- **COVERAGE_THRESHOLD_SOFT**: ${COVERAGE_THRESHOLD_SOFT:-0}"
    echo ""
  } > "$JT_LOG"

  if [[ "$(basename "$THR_SCRIPT")" == verify_kover_threshold.sh ]]; then
    export KOVER_EXCLUDE_PACKAGE_PREFIXES="${KOVER_EXCLUDE_PACKAGE_PREFIXES:-}"
    export KOVER_MIN_LINE="${KOVER_MIN_LINE:-80}"
    export KOVER_MIN_BRANCH="${KOVER_MIN_BRANCH:-80}"
  fi

  for ((a = 1; a <= MAX_ATTEMPTS; a++)); do
    {
      echo "## Attempt $a / $MAX_ATTEMPTS"
      echo '```text'
    } >> "$JT_LOG"
    set +e
    bash "$THR_SCRIPT" "$FEATURE" "$PROJECT_ROOT" >> "$JT_LOG" 2>&1
    thr_rc=$?
    set -e
    echo '```' >> "$JT_LOG"
    echo "" >> "$JT_LOG"
    jt_attempts_done=$a
    export JT_ATTEMPTS="$jt_attempts_done"
    if [ "$thr_rc" -eq 0 ]; then
      echo "**Outcome**: PASS at attempt $a" >> "$JT_LOG"
      coverage_threshold_pass=1
      break
    fi
    echo "**Outcome**: FAIL (exit $thr_rc)" >> "$JT_LOG"
    if [ "$a" -lt "$MAX_ATTEMPTS" ]; then
      echo "### Supplement + refresh coverage" >> "$JT_LOG"
      echo '```text' >> "$JT_LOG"
      set +e
      if [ -f "$SUPPLEMENT" ] && [ -x "$SUPPLEMENT" ]; then
        bash "$SUPPLEMENT" "$FEATURE" "$PROJECT_ROOT" >> "$JT_LOG" 2>&1
      else
        echo "[skip] not executable: $SUPPLEMENT" >> "$JT_LOG"
      fi
      if run_coverage_reports >> "$JT_LOG" 2>&1; then
        coverage_done=1
      fi
      set -e
      echo '```' >> "$JT_LOG"
      echo "" >> "$JT_LOG"
    fi
  done

  SOFT="${COVERAGE_THRESHOLD_SOFT:-0}"
  if [ "$coverage_threshold_pass" != "1" ] && [ "$SOFT" = "1" ]; then
    coverage_threshold_pass=1
    jt_soft_used=1
    export JT_SOFT_USED="1"
    echo "" >> "$JT_LOG"
    echo "**SOFT PASS**: \`COVERAGE_THRESHOLD_SOFT=1\` — gate continues after $jt_attempts_done failed attempt(s)." >> "$JT_LOG"
  fi
fi

export JT_SOFT_USED="$jt_soft_used"
export JT_ATTEMPTS="$jt_attempts_done"

matrix_auto=0
walk_auto=0
lessons_auto=0
set +e
if [ -f "$MATRIX_AUTO_SCRIPT" ]; then
  bash "$MATRIX_AUTO_SCRIPT" "$FEATURE" "$PROJECT_ROOT" && matrix_auto=1
fi
if [ -f "$WALK_AUTO_SCRIPT" ]; then
  bash "$WALK_AUTO_SCRIPT" "$FEATURE" "$PROJECT_ROOT" && walk_auto=1
fi
if [ -f "$LESSONS_SCRIPT" ]; then
  export VERIFY_DIR
  bash "$LESSONS_SCRIPT" "$PROJECT_ROOT" && lessons_auto=1
else
  lessons_auto=1
fi
set -e

python3 << PY
import json, os, sys
from pathlib import Path
from datetime import datetime,timezone
gate="$GATE_ID"
script="$SCRIPT_NAME"
f="$FEATURE"; vf=Path("$VERIFY_FILE"); vd=Path("$VERIFY_DIR")
tw=int("$tests_twice"); me=int("$matrix_exists"); mc=int("$matrix_columns"); we=int("$walkthrough_exists"); cd=int("$coverage_done"); tms=int("$task_md_sync"); tmskip=int("$task_md_sync_skip")
ma=int("$matrix_auto"); wa=int("$walk_auto"); la=int("$lessons_auto"); ctp=int("$coverage_threshold_pass"); ctskip=int("$coverage_threshold_skip")
jtsoft=int(os.environ.get("JT_SOFT_USED", "0"))
jtatt=os.environ.get("JT_ATTEMPTS", "0")
jtlog=os.environ.get("JT_LOG_PATH", "")
_detail = "skipped: verify_task_md_tdd_sync.sh not found next to android-layer-implementation" if tmskip else "task.md all TDD rows Done ☑ or Waiver:"
if ctskip:
    _jt_detail = "skipped: VERIFY_COVERAGE_THRESHOLD=0 or verify_kover_threshold.sh not found"
else:
    _jt_detail = "kover_coverage_report.md + Kover threshold; attempts=" + jtatt + "; log=" + jtlog
    if jtsoft:
        _jt_detail += "; SOFT_PASS(COVERAGE_THRESHOLD_SOFT)"
c=[
    {"id":"tests_twice","passed":bool(tw)},
    {"id":"matrix_exists","passed":bool(me)},
    {"id":"matrix_columns","passed":bool(mc)},
    {"id":"walkthrough_exists","passed":bool(we)},
    {"id":"coverage_done","passed":bool(cd)},
    {"id":"coverage_threshold","passed":bool(ctp),"detail":_jt_detail},
    {"id":"task_md_tdd_sync","passed":bool(tms),"detail":_detail},
    {"id":"verification_matrix_auto","passed":bool(ma),"detail":"No Manual type; Waiver has Owner/Expiry/Reason"},
    {"id":"walkthrough_auto","passed":bool(wa),"detail":"CI ./gradlew block; no human QA markers"},
    {"id":"lessons_learned_auto","passed":bool(la),"detail":"If lessons_learned.md (or legacy LESSONS_LEARNED.md) exists: dated ## sections + Phase/Symptom/Root cause/Actionable rule"}
]
ok=all(x["passed"] for x in c)
if not ok:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not tw:
        print("  - tests_twice: Flaky or failed tests. FIX: Ensure './gradlew test' passes twice consistently.", file=sys.stderr)
    if not me:
        print(f"  - matrix_exists: {MATRIX} missing. FIX: Create verification_matrix.md in document/{f}/.", file=sys.stderr)
    if not mc:
        print("  - matrix_columns: Invalid matrix. FIX: Ensure verification_matrix.md has 'BDD ID' and 'Type' columns.", file=sys.stderr)
    if not we:
        print(f"  - walkthrough_exists: {WALK} missing. FIX: Create a non-empty walkthrough.md file.", file=sys.stderr)
    if not cd:
        print("  - coverage_done: Coverage refresh failed. FIX: Check 'koverXmlReport' or 'GRADLE_KOVER_TASK'.", file=sys.stderr)
    if not ctp:
        print("  - coverage_threshold: Failed threshold. FIX: Meet the 80% Kover threshold or add a Waiver/ADR.", file=sys.stderr)
    if not tms:
        print("  - task_md_tdd_sync: sync failed. FIX: Mark all Domain, Data, Presentation rows as Done ☑ in task.md.", file=sys.stderr)
    if not ma:
        print("  - verification_matrix_auto: Matrix policy fail. FIX: Remove 'Manual' type and check Waiver substrings.", file=sys.stderr)

s="passed" if ok else "failed"
timestamp=datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
p={"status":s,"timestamp":timestamp,"checks":c,"command":script+" "+f}
vd.mkdir(parents=True,exist_ok=True)
d=json.loads(vf.read_text(encoding="utf-8")) if vf.exists() else {"feature":f,"phases":{}}
d.setdefault("phases",{})[gate]=p
vf.write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding="utf-8")
print(json.dumps({"gate":gate,"status":s,"checks":[x["id"] for x in c]}))
sys.exit(0 if ok else 1)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
