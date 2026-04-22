#!/usr/bin/env bash
# Enforce: walkthrough.md is machine-oriented only — CI command block, no human QA sections.
# Usage: verify_walkthrough_auto.sh <feature> [project_root]
# Checks:
#   - walkthrough exists under document/<feature>/walkthrough.md (or legacy fallbacks)
#   - contains a fenced block with ./gradlew
#   - does NOT contain forbidden human-QA markers (手動驗證 / Manual steps / §2 — SC)
# Exit: 0 pass, 1 fail

set -e
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: verify_walkthrough_auto.sh <feature> [project_root]"
  exit 0
fi
FEATURE="${1:?feature required}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
WALK="$PROJECT_ROOT/document/${FEATURE}/walkthrough.md"
[ ! -f "$WALK" ] && WALK="$PROJECT_ROOT/walkthrough.md"
[ ! -f "$WALK" ] && WALK="$PROJECT_ROOT/document/walkthrough.md"

if [ ! -f "$WALK" ] || [ ! -s "$WALK" ]; then
  echo "verify_walkthrough_auto: walkthrough.md missing or empty" >&2
  exit 1
fi

python3 - "$WALK" <<'PY'
import re
import sys
from pathlib import Path

p = Path(sys.argv[1])
t = p.read_text(encoding="utf-8", errors="replace")
err = []

if not re.search(r"```[a-z]*\s*\n[\s\S]*?\./gradlew", t, re.IGNORECASE):
    err.append("Missing fenced code block containing ./gradlew (CI command)")

forbidden = [
    (r"手動驗證步驟", "手動驗證步驟"),
    (r"Manual steps", "Manual steps"),
    (r"在裝置", "在裝置/模擬器手動"),
    (r"點擊返回", "點擊返回（請改用自動化測試描述）"),
    (r"解除安裝", "解除安裝（請改用自動化測試或 Waiver）"),
]
for pat, msg in forbidden:
    if re.search(pat, t, re.IGNORECASE):
        err.append(f"Forbidden human-QA marker: {msg}")

if err:
    print(f"FAILED {p.name} policy check. See FIX suggestions below:", file=sys.stderr)
    for e in err:
        if "gradlew" in e:
            print(f"  - {e}. FIX: Add a fenced code block with your CI command (e.g. ./gradlew test).", file=sys.stderr)
        elif "human-QA" in e:
            print(f"  - {e}. FIX: Remove manual/human instructions. Focus on automated evidence.", file=sys.stderr)
        else:
            print(f"  - {e}", file=sys.stderr)
    sys.exit(1)
sys.exit(0)
PY
auto_commit_if_passed "$GATE_ID" "$FEATURE" $?
exit $?
