#!/usr/bin/env bash
# Enforce: verification_matrix_<feature>.md has no Type=Manual; Waiver rows contain Owner/Expiry/Reason.
# Optional: MATRIX_VERIFY_TEST_CLASS=1 — Auto rows' Test column must match a *Test.kt / *Tests.kt class name under project_root.
# Usage: verify_verification_matrix_auto.sh <feature> [project_root]
# Exit: 0 if passed, 1 if failed.

set -e
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: verify_verification_matrix_auto.sh <feature> [project_root]"
  echo "  Optional env: MATRIX_VERIFY_TEST_CLASS=1"
  exit 0
fi
FEATURE="${1:?feature required}"
PROJECT_ROOT="${2:-.}"
MATRIX="$PROJECT_ROOT/document/${FEATURE}/verification_matrix.md"

if [ ! -f "$MATRIX" ]; then
  echo "verify_verification_matrix_auto: matrix not found for feature=$FEATURE" >&2
  exit 1
fi

python3 - "$MATRIX" "$PROJECT_ROOT" <<'PY'
import os
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
root = Path(sys.argv[2])
text = path.read_text(encoding="utf-8", errors="replace")
lines = text.splitlines()
errors = []

def class_declared(simple: str) -> bool:
    if not simple or simple in ("—", "-", "n/a", "na"):
        return True
    safe = re.escape(simple)
    pat = re.compile(r"\bclass\s+" + safe + r"\b")
    for pattern in ("*Test.kt", "*Tests.kt"):
        for p in root.rglob(pattern):
            if p.is_dir():
                continue
            try:
                body = p.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue
            if pat.search(body):
                return True
    return False

verify_class = os.environ.get("MATRIX_VERIFY_TEST_CLASS", "") == "1"

for i, line in enumerate(lines, 1):
    if "|" not in line or line.strip().startswith("|---"):
        continue
    parts = [p.strip() for p in line.split("|")]
    if len(parts) < 6:
        continue
    h = parts[1].lower()
    if h in ("bdd id", "component", "") or h.startswith("**"):
        continue
    typ = parts[4].lower() if len(parts) > 4 else ""
    if typ == "manual" or " manual " in f"|{typ}|":
        errors.append(f"line {i}: Type must not be Manual (use Auto + test id or Waiver with Owner/Expiry/Reason): {line[:120]}")

    if "waiver" in typ:
        row = line.lower()
        for key in ("owner", "expiry", "reason"):
            if key not in row:
                errors.append(f"line {i}: Waiver row missing '{key}' in same table row: {line[:120]}")

    if verify_class and "auto" in typ and "waiver" not in typ:
        test_col = parts[3] if len(parts) > 3 else ""
        simple = test_col.split("#", 1)[0].strip().split(".")[-1].strip("` ")
        if simple and not class_declared(simple):
            errors.append(
                f"line {i}: Auto row Test '{simple}' not found as class in *Test.kt under project (MATRIX_VERIFY_TEST_CLASS=1): {line[:120]}"
            )

if errors:
    print(f"FAILED {path.name} policy check. See FIX suggestions below:", file=sys.stderr)
    for e in errors:
        if "Manual" in e:
             print(f"  - {e}. FIX: Change Type to 'Auto' + Test class, or 'Waiver' with Owner/Expiry/Reason.", file=sys.stderr)
        elif "Waiver" in e:
             print(f"  - {e}. FIX: Add the missing 'Owner', 'Expiry', or 'Reason' token to the Waiver row.", file=sys.stderr)
        elif "Test" in e:
             print(f"  - {e}. FIX: Ensure the class name in the Test column matches a real *Test.kt file.", file=sys.stderr)
        else:
             print(f"  - {e}", file=sys.stderr)
    sys.exit(1)
sys.exit(0)
PY
