#!/usr/bin/env bash
# If lessons_learned.md exists, validate machine-checkable structure (dated sections + required table fields).
# Usage: verify_lessons_learned.sh [project_root]
# Exit 0: file absent, or file valid. Exit 1: file present but invalid.
# Resolution order: $VERIFY_DIR/lessons_learned.md → $VERIFY_DIR/LESSONS_LEARNED.md →
#   $PROJECT_ROOT/document/lessons_learned.md → $PROJECT_ROOT/document/LESSONS_LEARNED.md →
#   $PROJECT_ROOT/lessons_learned.md → $PROJECT_ROOT/LESSONS_LEARNED.md
# Optional: export VERIFY_DIR=document/<feature> (see lib_verify_env.sh in repos that ship it).

set -e
PROJECT_ROOT="${1:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/lib_verify_env.sh" ]; then
  # shellcheck source=lib_verify_env.sh
  # shellcheck disable=SC1091
  source "$SCRIPT_DIR/lib_verify_env.sh"
fi
: "${VERIFY_DIR:=}"
TARGET=""
if [ -n "$VERIFY_DIR" ]; then
  LLv1="$VERIFY_DIR/lessons_learned.md"
  LLv2="$VERIFY_DIR/LESSONS_LEARNED.md"
  [ -f "$LLv1" ] && TARGET="$LLv1"
  [ -z "$TARGET" ] && [ -f "$LLv2" ] && TARGET="$LLv2"
fi
LLd1="$PROJECT_ROOT/document/lessons_learned.md"
LLd2="$PROJECT_ROOT/document/LESSONS_LEARNED.md"
LL2="$PROJECT_ROOT/lessons_learned.md"
LL2b="$PROJECT_ROOT/LESSONS_LEARNED.md"
[ -z "$TARGET" ] && [ -f "$LLd1" ] && TARGET="$LLd1"
[ -z "$TARGET" ] && [ -f "$LLd2" ] && TARGET="$LLd2"
[ -z "$TARGET" ] && [ -f "$LL2" ] && TARGET="$LL2"
[ -z "$TARGET" ] && [ -f "$LL2b" ] && TARGET="$LL2b"
if [ -z "$TARGET" ]; then
  exit 0
fi

python3 << PY
import re, sys
from pathlib import Path
p = Path("$TARGET")
text = p.read_text(encoding="utf-8").strip()
if not text:
    print(f"verify_lessons_learned: {p} is empty. FIX: Add a dated lesson section (## YYYY-MM-DD) to the file.", file=sys.stderr)
    sys.exit(1)
parts = re.split(r"^##\s+", text, flags=re.MULTILINE)
bodies = parts[1:] if len(parts) > 1 else []
if not bodies:
    print(f"verify_lessons_learned: No ## sections in {p}. FIX: Add a lesson starting with '## YYYY-MM-DD'.", file=sys.stderr)
    sys.exit(1)
kw = ("**Phase**", "**Symptom**", "**Root cause**", "**Actionable rule**")
for b in bodies:
    if not re.match(r"\d{4}-\d{2}-\d{2}", b):
        print(f"verify_lessons_learned: Section must start with YYYY-MM-DD. FIX: Update the heading to '## YYYY-MM-DD Topic'.", file=sys.stderr)
        sys.exit(1)
    for k in kw:
        if k not in b:
            print(f"verify_lessons_learned: missing {k}. FIX: Ensure each lesson contains '{k}'.", file=sys.stderr)
            sys.exit(1)
sys.exit(0)
PY
