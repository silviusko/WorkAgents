#!/usr/bin/env bash
# Gate qa: test_case_register + (default) androidTest Compose UI tests + instrumented Gradle run.
# - Compose UI tests: *.kt under androidTest with createComposeRule|ComposeTestRule|createAndroidComposeRule
# - qa_closure automated (default): always attempt instrumented task when VERIFY_QA_INSTRUMENTED=1 (full androidTest).
# - qa_closure manual: skip instrumented; use MANUAL_QA_ALL_PASSED=1 per android-qa.
# - VERIFY_QA_INSTRUMENTED=0 + register sign-off: CI ran instrumented elsewhere (COMPOSE_UI_TESTS_PASSED=1 or INSTRUMENTED_SUITE_PASSED=1).
# Usage: verify_qa.sh <feature> [project_root]
set -e
GATE_ID="qa"
SCRIPT_NAME="verify_qa.sh"
DEP_GATE="code_review"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Requires phases.$DEP_GATE.status == passed"
  echo "  Requires document/<feature>/test_case_register.md (Business rules / Edge / Critical path sections)"
  echo "  Env: VERIFY_QA_INSTRUMENTED — default 1; runs instrumented task; set 0 + sign-off lines in register if CI ran tests elsewhere"
  echo "       VERIFY_QA_ALWAYS_RUN_INSTRUMENTED — legacy; automated closure already runs instrumented (see qa_config qa_closure)"
  echo "       GRADLE_QA_INSTRUMENTED_TASK — e.g. :app:connectedDebugAndroidTest"
  echo "  Optional: document/<feature>/qa_config.json — {\"qa_closure\":\"automated|manual\", \"pure_compose\": true|false, \"instrumented_task\": \"...\"}"
  echo "    qa_closure default: automated (always try connected when VERIFY_QA_INSTRUMENTED=1). manual: skip instrumented, require MANUAL_QA_ALL_PASSED=1"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
REGISTER="$VERIFY_DIR/test_case_register.md"
QA_CONFIG_JSON="$VERIFY_DIR/qa_config.json"

cd "$PROJECT_ROOT"

dep_passed=0
if [ -f "$VERIFY_FILE" ]; then
  dep_passed=$(python3 -c "import json; d=json.load(open('$VERIFY_FILE')); print(1 if d.get('phases',{}).get('$DEP_GATE',{}).get('status')=='passed' else 0)" 2>/dev/null || echo 0)
fi

register_ok=0
[ -f "$REGISTER" ] && [ -s "$REGISTER" ] && register_ok=1

has_br=0
has_edge=0
has_crit=0
if [ -f "$REGISTER" ]; then
  grep -qiE '^##[[:space:]]+.*[Bb]usiness' "$REGISTER" 2>/dev/null && has_br=1 || true
  grep -qiE '^##[[:space:]]+.*[Ee]dge' "$REGISTER" 2>/dev/null && has_edge=1 || true
  grep -qiE '^##[[:space:]]+.*[Cc]ritical' "$REGISTER" 2>/dev/null && has_crit=1 || true
fi
sections_ok=0
[ "$has_br" = "1" ] && [ "$has_edge" = "1" ] && [ "$has_crit" = "1" ] && sections_ok=1

compose_detected=0
while IFS= read -r -d '' f; do
  if grep -qE 'createComposeRule|ComposeTestRule|createAndroidComposeRule' "$f" 2>/dev/null; then
    compose_detected=1
    break
  fi
done < <(find "$PROJECT_ROOT" \( -path '*/build/*' -o -path '*/.gradle/*' \) -prune -o -path '*/androidTest/*' -name '*.kt' -print0 2>/dev/null)

# qa_closure: manual => no instrumented run (manual sign-off). automated (default) => run instrumented path when VERIFY_QA_INSTRUMENTED=1.
QA_CLOSURE_NORM="automated"
if [ -f "$QA_CONFIG_JSON" ]; then
  QA_CLOSURE_NORM=$(python3 << PY
import json
from pathlib import Path
p = Path("$QA_CONFIG_JSON")
try:
    d = json.loads(p.read_text(encoding="utf-8"))
    v = d.get("qa_closure", "automated")
    if isinstance(v, str) and v.strip().lower() == "manual":
        print("manual")
    else:
        print("automated")
except Exception:
    print("automated")
PY
)
fi

run_instr=0
if [ "$QA_CLOSURE_NORM" = "manual" ]; then
  run_instr=0
else
  # automated (default): always attempt the instrumented Gradle path (actual run vs CI sign-off decided below)
  run_instr=1
fi
export _QA_RUN_INSTR="$run_instr"

export _QA_PURE_COMPOSE_JSON="$QA_CONFIG_JSON"
export _QA_COMPOSE_DETECTED="$compose_detected"
pure_compose=$(python3 << 'PY'
import json, os
from pathlib import Path
p = Path(os.environ.get("_QA_PURE_COMPOSE_JSON", ""))
if not p.exists():
    print("0")
else:
    try:
        d = json.loads(p.read_text(encoding="utf-8"))
        print("1" if d.get("pure_compose") is True else "0")
    except Exception:
        print("0")
PY
)

pure_violation=0
[ "$pure_compose" = "1" ] && [ "$compose_detected" != "1" ] && pure_violation=1

instrumented_ok=0
instrumented_skip=0
instr_detail="qa instrumented path"
VERIFY_INST="${VERIFY_QA_INSTRUMENTED:-1}"

if [ "$run_instr" = "1" ]; then
  if [ "$VERIFY_INST" = "1" ]; then
    TASK="${GRADLE_QA_INSTRUMENTED_TASK:-}"
    if [ -z "$TASK" ] && [ -f "$QA_CONFIG_JSON" ]; then
      TASK=$(python3 -c "import json; print(json.load(open('$QA_CONFIG_JSON')).get('instrumented_task') or '')" 2>/dev/null || echo "")
    fi
    if [ -z "$TASK" ]; then
      TASK=":app:connectedDebugAndroidTest"
    fi
    set +e
    ./gradlew "$TASK" --no-daemon -q 2>&1
    gx=$?
    set -e
    if [ "$gx" = "0" ]; then
      instrumented_ok=1
      if [ "$compose_detected" = "1" ]; then
        instr_detail="gradle $TASK exit=0 (instrumented suite; includes Compose UI tests from androidTest)"
      else
        instr_detail="gradle $TASK exit=0 (instrumented androidTest)"
      fi
    else
      instrumented_ok=0
      instr_detail="gradle $TASK exit=$gx"
    fi
  else
    instrumented_skip=1
    ci_compose=0
    ci_instr=0
    grep -qE '^[[:space:]]*COMPOSE_UI_TESTS_PASSED=1[[:space:]]*$' "$REGISTER" 2>/dev/null && ci_compose=1 || true
    grep -qE '^[[:space:]]*INSTRUMENTED_SUITE_PASSED=1[[:space:]]*$' "$REGISTER" 2>/dev/null && ci_instr=1 || true
    if [ "$ci_compose" = "1" ] || [ "$ci_instr" = "1" ]; then
      instrumented_ok=1
    fi
    instr_detail="VERIFY_QA_INSTRUMENTED=0; COMPOSE_UI_TESTS_PASSED=1 or INSTRUMENTED_SUITE_PASSED=1 in register when CI ran instrumented elsewhere"
  fi
else
  instrumented_ok=1
  instrumented_skip=1
  instr_detail="qa_closure manual; use MANUAL_QA_ALL_PASSED=1 (no local connected task)"
fi

manual_ok=0
if [ "$run_instr" != "1" ]; then
  grep -qE '^[[:space:]]*MANUAL_QA_ALL_PASSED=1[[:space:]]*$' "$REGISTER" 2>/dev/null && manual_ok=1 || true
else
  manual_ok=1
fi

signoff_ok=0
if [ "$pure_violation" = "1" ]; then
  signoff_ok=0
elif [ "$run_instr" = "1" ]; then
  [ "$instrumented_ok" = "1" ] && signoff_ok=1 || signoff_ok=0
else
  [ "$manual_ok" = "1" ] && signoff_ok=1 || signoff_ok=0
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
ro=int("$register_ok")
so=int("$sections_ok")
pc=int("$pure_compose")
cd=int(os.environ.get("_QA_COMPOSE_DETECTED","0"))
pv=int("$pure_violation")
mo=int("$manual_ok")
sg=int("$signoff_ok")
ri=int(os.environ.get("_QA_RUN_INSTR","0"))
instr_detail = """$instr_detail"""
c=[
    {"id":"dep_code_review_passed","passed":bool(dp),"detail":dep+" gate passed"},
    {"id":"register_exists","passed":bool(ro),"detail":str(Path("$REGISTER"))},
    {"id":"register_sections_br_edge_critical","passed":bool(so),"detail":"## Business + Edge + Critical"},
    {"id":"pure_compose_has_compose_tests","passed":not bool(pv),"detail":"pure_compose requires createComposeRule in androidTest"},
    {"id":"compose_instrumented_or_signoff","passed":bool(sg),"detail":instr_detail},
    {"id":"manual_all_passed_when_no_compose","passed": (bool(mo) if ri==0 else True), "detail":"MANUAL_QA_ALL_PASSED=1 when qa_closure manual (run_instr=0)"},
]
ok=all(x["passed"] for x in c)
if not ok:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not dp:
        print(f"  - dep_{dep}_passed: Previous gate failed. FIX: Pass the {dep} gate before QA.", file=sys.stderr)
    if not ro:
        print(f"  - register_exists: {Path('$REGISTER')} missing. FIX: Create test_case_register.md in document/{f}/.", file=sys.stderr)
    if not so:
        print("  - register_sections_br_edge_critical: Missing sections. FIX: Add ## Business rules, ## Edge cases, and ## Critical path to the register.", file=sys.stderr)
    if pv:
        print("  - pure_compose_has_compose_tests: No Compose tests found. FIX: Add createComposeRule() to androidTest Kotlin files.", file=sys.stderr)
    if not sg:
        print(f"  - compose_instrumented_or_signoff: {instr_detail}. FIX: Pass the instrumented tasks or add sign-off lines to test_case_register.md.", file=sys.stderr)
    if ri == 0 and not mo:
        print("  - manual_all_passed_when_no_compose: Missing manual sign-off. FIX: Add 'MANUAL_QA_ALL_PASSED=1' to test_case_register.md.", file=sys.stderr)

s="passed" if ok else "failed"
p={"status":s,"timestamp":datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),"checks":c,"command":script+" "+f}
vd.mkdir(parents=True,exist_ok=True)
d=json.loads(vf.read_text(encoding="utf-8")) if vf.exists() else {"feature":f,"phases":{}}
d.setdefault("phases",{})[gate]=p
vf.write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding="utf-8")
print(json.dumps({"gate":gate,"status":s,"checks":[x["id"] for x in c]}))
sys.exit(0 if ok else 1)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
