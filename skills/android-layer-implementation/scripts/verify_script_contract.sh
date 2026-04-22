#!/usr/bin/env bash
# Meta-check: layer gate scripts must not swallow gradlew failures (e.g. || true after ./gradlew).
# Optional: second arg = project root — runs verify_red_placeholder_ban.sh on test sources.
# Usage: verify_script_contract.sh [scripts_dir] [project_root]
# Default scripts_dir: directory containing this script.
# Exit: 0 if all checks pass; 1 otherwise.

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DIR="${1:-$SCRIPT_DIR}"
PROJ_ROOT="${2:-}"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: verify_script_contract.sh [scripts_dir] [project_root]"
  echo "  project_root optional: runs verify_red_placeholder_ban.sh when present"
  exit 0
fi

bad=0
for name in verify_domain.sh verify_data.sh verify_presentation.sh; do
  f="$DIR/$name"
  [ -f "$f" ] || continue
  if grep -nE '\./gradlew.*\|\|[[:space:]]*true' "$f" >/dev/null 2>&1; then
    echo "verify_script_contract: forbidden '|| true' after gradlew in $f" >&2
    bad=1
  fi
done

if [ -n "$PROJ_ROOT" ] && [ -f "$DIR/verify_red_placeholder_ban.sh" ]; then
  if ! bash "$DIR/verify_red_placeholder_ban.sh" "$PROJ_ROOT"; then
    echo "verify_script_contract: verify_red_placeholder_ban failed for $PROJ_ROOT" >&2
    bad=1
  fi
fi

if [ "$bad" != "0" ]; then
  echo "verify_script_contract: FAILED. FIX: Remove forbidden '|| true' after gradlew in verification scripts." >&2
  exit 1
fi
exit 0
