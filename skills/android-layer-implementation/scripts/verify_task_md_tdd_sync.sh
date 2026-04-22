#!/usr/bin/env bash
# task.md TDD table sync — layer gates: Done ☑ means layer completed for that row.
# Usage: verify_task_md_tdd_sync.sh <path_to_task.md> <scope>
#
# Scopes:
#   domain        — **Domain** rows: Done must be ☑ (or Waiver: in Notes).
#   data          — **Domain** + **Data** rows: Done ☑ or Waiver:
#   presentation  — **Domain** + **Data** + **Presentation** rows: Done ☑ or Waiver:
#
# Exit: 0 if pass, 1 if fail. Prints failing component names to stderr.

set -e
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: verify_task_md_tdd_sync.sh <path_to_task.md> <scope>"
  echo "  scope: domain | data | presentation"
  exit 0
fi
TASK_MD="${1:?task.md path required}"
SCOPE="${2:?scope required}"

if [ ! -f "$TASK_MD" ]; then
  echo "verify_task_md_tdd_sync: file not found: $TASK_MD" >&2
  exit 1
fi

python3 - "$TASK_MD" "$SCOPE" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
scope = sys.argv[2].lower().strip()

VALID = frozenset({"domain", "data", "presentation"})
if scope not in VALID:
    print(f"scope must be one of: {sorted(VALID)}", file=sys.stderr)
    sys.exit(2)

text = path.read_text(encoding="utf-8", errors="replace")
lines = text.splitlines()

state = None  # 'domain' | 'data' | 'presentation'


def is_section_row(comp: str) -> bool:
    c = comp.strip()
    if not c.startswith("**"):
        return False
    return bool(re.match(r"^\*\*[^*]+\*\*$", c))


def scope_includes(st: str) -> bool:
    if st is None:
        return False
    if scope == "domain":
        return st == "domain"
    if scope == "data":
        return st in ("domain", "data")
    if scope == "presentation":
        return st in ("domain", "data", "presentation")
    return False


failures = []

for line in lines:
    line = line.strip()
    if not line.startswith("|"):
        continue
    if re.match(r"^\|\s*-+", line):
        continue
    parts = [p.strip() for p in line.split("|")]
    if len(parts) < 5:
        continue
    comp = parts[1] if len(parts) > 1 else ""
    if comp.lower() == "component" and "bdd" in line.lower():
        continue
    if "**domain**" in line.lower() and comp.startswith("**"):
        state = "domain"
        continue
    if "**data**" in line.lower() and comp.startswith("**"):
        state = "data"
        continue
    if "**presentation**" in line.lower() and comp.startswith("**"):
        state = "presentation"
        continue
    if not comp or is_section_row(comp):
        continue

    done = parts[3] if len(parts) > 3 else ""
    notes = parts[4] if len(parts) > 4 else ""
    notes_l = notes.lower()

    if not scope_includes(state):
        continue
    if "waiver:" in notes_l:
        continue
    if done == "☐":
        failures.append(comp)

if failures:
    msg = (
        "task.md TDD sync failed: Done column still ☐ without 'Waiver:' in Notes "
        f"(scope={scope}). FIX: Mark checked rows as Done ☑ or add 'Waiver: Reason' in Notes."
    )
    print(msg, file=sys.stderr)
    for f in failures:
        print(f"  - {f}", file=sys.stderr)
    sys.exit(1)
sys.exit(0)
PY
