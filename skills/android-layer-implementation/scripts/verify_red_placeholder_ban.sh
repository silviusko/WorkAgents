#!/usr/bin/env bash
# Reject synthetic RED placeholder tests in Kotlin sources (entire project test trees).
# Usage: verify_red_placeholder_ban.sh [project_root]
# Exit: 0 if no violation; 1 if banned pattern found.
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-.}"
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: verify_red_placeholder_ban.sh [project_root]"
  exit 0
fi
# shellcheck source=lib_red_test_scope.sh
source "$SCRIPT_DIR/lib_red_test_scope.sh"
bad=0
for layer in domain data presentation; do
  red_layer_placeholder_ban "$ROOT" "$layer" || bad=1
done
if [ "$bad" != "0" ]; then
  echo "verify_red_placeholder_ban: FAILED. FIX: Remove all 'fail(\"RED gate...\")' or placeholders from tests." >&2
fi
exit "$bad"
