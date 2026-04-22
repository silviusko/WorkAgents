#!/usr/bin/env bash
# Gate code_review: document/<feature>/code_review.md + presentation passed.
# Usage: verify_code_review.sh <feature> [project_root]
set -e
GATE_ID="code_review"
SCRIPT_NAME="verify_code_review.sh"
DEP_GATE="presentation"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $SCRIPT_NAME <feature> [project_root]"
  echo "  Requires phases.$DEP_GATE.status == passed"
  echo "  Requires document/<feature>/code_review.md with ## ANR/Crash* and ## *Clean Architecture* sections"
  echo "  Env: VERIFY_CODE_REVIEW_STRICT — default 0; set 1 to require CODEREVIEW_PASS=1 in artifact"
  echo "       VERIFY_CODE_REVIEW_CHECKLIST — default 0; set 1 to require a Markdown pipe table row in each Tier 1 section (ANR/crash, Clean Architecture)"
  exit 0
fi
FEATURE="${1:?Usage: $SCRIPT_NAME <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib_verify_env.sh
source "$SCRIPT_DIR/lib_verify_env.sh"
VERIFY_FILE="$VERIFY_DIR/phase_verification.json"
ARTIFACT="$VERIFY_DIR/code_review.md"
MIN_CHARS="${VERIFY_CODE_REVIEW_MIN_CHARS:-200}"

cd "$PROJECT_ROOT"

dep_passed=0
if [ -f "$VERIFY_FILE" ]; then
  dep_passed=$(python3 -c "import json; d=json.load(open('$VERIFY_FILE')); print(1 if d.get('phases',{}).get('$DEP_GATE',{}).get('status')=='passed' else 0)" 2>/dev/null || echo 0)
fi

artifact_exists=0
artifact_len=0
if [ -f "$ARTIFACT" ] && [ -s "$ARTIFACT" ]; then
  artifact_exists=1
  artifact_len=$(wc -c < "$ARTIFACT" | tr -d ' \n')
fi

# Artifact must declare ANR/crash review block (## … ANR … or Null Safety / Crash / NPE in heading)
has_anr_crash=0
if [ -f "$ARTIFACT" ]; then
  grep -qiE '^##[[:space:]]+.*(ANR|Null Safety|[Cc]rash|NPE)' "$ARTIFACT" 2>/dev/null && has_anr_crash=1 || true
fi

has_ca=0
if [ -f "$ARTIFACT" ]; then
  grep -qiE '^##[[:space:]]+.*[Cc]lean[[:space:]]+[Aa]rchitecture' "$ARTIFACT" 2>/dev/null && has_ca=1 || true
fi

sections_ok=0
[ "$has_anr_crash" = "1" ] && [ "$has_ca" = "1" ] && sections_ok=1

len_ok=0
[ "${artifact_len:-0}" -ge "$MIN_CHARS" ] && len_ok=1

export _VERIFY_CODE_REVIEW_ALEN="${artifact_len:-0}"
export _VERIFY_CODE_REVIEW_MINC="${MIN_CHARS:-200}"

CURRENT_GIT_HEAD=$(git rev-parse HEAD 2>/dev/null || echo "none")
export CURRENT_GIT_HEAD

strict_ok=1
if [ "${VERIFY_CODE_REVIEW_STRICT:-0}" = "1" ]; then
  strict_ok=0
  if [ -f "$ARTIFACT" ] && grep -qE '^[[:space:]]*CODEREVIEW_PASS=1[[:space:]]*$' "$ARTIFACT" 2>/dev/null; then
    strict_ok=1
  fi
fi

checklist_ok=1
if [ "${VERIFY_CODE_REVIEW_CHECKLIST:-0}" = "1" ] && [ -f "$ARTIFACT" ]; then
  checklist_ok=$(VERIFY_ARTIFACT="$ARTIFACT" python3 << 'PY'
import os, re, sys
path = os.environ.get("VERIFY_ARTIFACT", "")
try:
    text = open(path, encoding="utf-8").read()
except OSError:
    print(0)
    sys.exit(0)

def body_after_heading(pat):
    m = pat.search(text)
    if not m:
        return None
    rest = text[m.end() :]
    nxt = re.search(r"^##\s", rest, re.M)
    return rest[: nxt.start()] if nxt else rest

anr_pat = re.compile(r"^##\s+.*(ANR|Null Safety|Crash|NPE)", re.I | re.M)
ca_pat = re.compile(r"^##\s+.*Clean\s+Architecture", re.I | re.M)

def has_pipe_table(body: str) -> bool:
    if not body:
        return False
    for line in body.splitlines():
        s = line.strip()
        if s.startswith("|") and s.count("|") >= 3:
            return True
    return False

b1 = body_after_heading(anr_pat)
b2 = body_after_heading(ca_pat)
ok = 1 if (b1 is not None and b2 is not None and has_pipe_table(b1) and has_pipe_table(b2)) else 0
print(ok)
PY
)
fi

export _VERIFY_CODE_REVIEW_CHECKLIST_OK="$checklist_ok"

arch_drift_ok=1
if [ -f "$PROJECT_ROOT/scripts/arch_drift_check.sh" ]; then
  if ! bash "$PROJECT_ROOT/scripts/arch_drift_check.sh" "$PROJECT_ROOT"; then
    arch_drift_ok=0
  fi
fi
export _ARCH_DRIFT_OK=$arch_drift_ok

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
art=Path("$ARTIFACT")
dp=int("$dep_passed")
ae=int("$artifact_exists")
so=int("$sections_ok")
lk=int("$len_ok")
st=int("$strict_ok")
chk=int(os.environ.get("_VERIFY_CODE_REVIEW_CHECKLIST_OK","1"))
alen=int(os.environ.get("_VERIFY_CODE_REVIEW_ALEN","0"))
minc=int(os.environ.get("_VERIFY_CODE_REVIEW_MINC","200"))
curr_head=os.environ.get("CURRENT_GIT_HEAD", "none").strip()
arch_drift_ok=int(os.environ.get("_ARCH_DRIFT_OK","1"))

sha_ok = 0
try:
    text = art.read_text(encoding="utf-8")
    import re
    m = re.search(r"^\s*REVIEWED_HEAD_SHA=([a-f0-9]+)", text, re.M)
    if m:
        rhs = m.group(1).strip()
        if curr_head != "none" and curr_head.startswith(rhs):
            sha_ok = 1
except Exception:
    pass

c=[
    {"id":"dep_presentation_passed","passed":bool(dp),"detail":dep+" gate passed"},
    {"id":"artifact_exists","passed":bool(ae),"detail":str(art)},
    {"id":"sections_anr_crash_and_clean_arch","passed":bool(so),"detail":"headings: ANR/crash + Clean Architecture"},
    {"id":"artifact_min_length","passed":bool(lk),"detail":"chars>=%s actual=%s"%(minc, alen)},
    {"id":"strict_signoff","passed":bool(st),"detail":"VERIFY_CODE_REVIEW_STRICT=1 requires CODEREVIEW_PASS=1"},
    {"id":"checklist_tables","passed":bool(chk),"detail":"VERIFY_CODE_REVIEW_CHECKLIST=1 requires a pipe table row in each Tier 1 section (ANR/crash, Clean Architecture)"},
    {"id":"sha_discipline_match","passed":bool(sha_ok),"detail":"REVIEWED_HEAD_SHA must exactly match the current git HEAD"},
    {"id":"architecture_drift_purity","passed":bool(arch_drift_ok),"detail":"Domain layer must not have illegal outward dependencies"}
]
ok=all(x["passed"] for x in c)
if not ok:
    print(f"FAILED {gate} gate. See FIX suggestions below:", file=sys.stderr)
    if not dp:
        print(f"  - dep_{dep}_passed: Previous gate failed. FIX: Verify and pass the {dep} gate first.", file=sys.stderr)
    if not ae:
        print(f"  - artifact_exists: {art} missing. FIX: Create code_review.md in document/{f}/.", file=sys.stderr)
    if not so:
        print("  - sections_anr_crash_and_clean_arch: Missing sections. FIX: Add ## ANR/Crash and ## Clean Architecture segments.", file=sys.stderr)
    if not lk:
        print(f"  - artifact_min_length: Too short ({alen} chars). FIX: Write a more detailed review of at least {minc} chars.", file=sys.stderr)
    if not st:
        print("  - strict_signoff: Signoff missing. FIX: Append 'CODEREVIEW_PASS=1' to code_review.md.", file=sys.stderr)
    if not chk:
        print("  - checklist_tables: Missing tables. FIX: Add a Markdown pipe table to both required sections.", file=sys.stderr)
    if not sha_ok:
        print(f"  - sha_discipline_match: Git SHA mismatch. FIX: Update code_review.md with 'REVIEWED_HEAD_SHA={curr_head}'. Do not approve unreviewed Commits.", file=sys.stderr)
    if not arch_drift_ok:
        print("  - architecture_drift_purity: Illegal imports in Domain. FIX: Move implementation details (data/ui/di) out of Domain layer.", file=sys.stderr)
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
