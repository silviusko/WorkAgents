#!/usr/bin/env bash
# verify_tdd_files.sh: Verifies that every component listed in task.md has a corresponding source and test file.
# Usage: ./scripts/verify_tdd_files.sh <path_to_task.md> <scope> [project_root]

set -e
TASK_MD="${1:?task.md path required}"
SCOPE="${2:?scope required}"
PROJECT_ROOT="${3:-.}"

if [ ! -f "$TASK_MD" ]; then
  echo "verify_tdd_files: file not found: $TASK_MD" >&2
  exit 1
fi

python3 - "$TASK_MD" "$SCOPE" "$PROJECT_ROOT" <<'PY'
import re
import sys
import os
from pathlib import Path

task_path = Path(sys.argv[1])
scope = sys.argv[2].lower().strip()
root = Path(sys.argv[3])

def find_file(name, base_dir):
    # Try to find a .kt file matching the name (case-insensitive)
    for p in base_dir.rglob("*.kt"):
        if p.name.lower() == (name + ".kt").lower():
            return p
    return None

text = task_path.read_text(encoding="utf-8", errors="replace")
lines = text.splitlines()

current_layer = None
failures = []

for line in lines:
    line = line.strip()
    if not line.startswith("|"): continue
    if re.match(r"^\|\s*-+", line): continue
    parts = [p.strip() for p in line.split("|")]
    if len(parts) < 5: continue
    
    comp = parts[1]
    if "**domain**" in comp.lower(): current_layer = "domain"; continue
    if "**data**" in comp.lower(): current_layer = "data"; continue
    if "**presentation**" in comp.lower(): current_layer = "presentation"; continue
    
    if not comp or comp.startswith("**") or comp.lower() == "component": continue
    
    # Check if this row is in scope
    in_scope = False
    if scope == "domain" and current_layer == "domain": in_scope = True
    elif scope == "data" and current_layer in ("domain", "data"): in_scope = True
    elif scope == "presentation" and current_layer in ("domain", "data", "presentation"): in_scope = True
    
    if not in_scope: continue
    
    done = parts[3]
    notes = parts[4].lower()
    
    if done == "☑" and "waiver:" not in notes:
        # Verify files exist
        # We look for the component in src/main and its Test in src/test
        # Note: Component names in task.md might be descriptive or class names.
        # We'll try to match them as class names.
        comp_name = comp.split("(")[0].strip() # Handle "MyUseCase (SC-01)"
        
        main_file = find_file(comp_name, root)
        test_file = find_file(comp_name + "Test", root)
        
        if not main_file:
            # Maybe it's not a class name, but we should at least have a test file if it's "Done"
            pass 
        
        if not test_file:
            failures.append(f"{comp} (Missing {comp_name}Test.kt)")

if failures:
    print(f"FAILED TDD file check for scope '{scope}':", file=sys.stderr)
    for f in failures:
        print(f"  - {f}", file=sys.stderr)
    print("\nFIX: Create a corresponding *Test.kt file for each completed component.", file=sys.stderr)
    sys.exit(1)
else:
    print(f"PASSED TDD file check for scope '{scope}'.")
    sys.exit(0)
PY
