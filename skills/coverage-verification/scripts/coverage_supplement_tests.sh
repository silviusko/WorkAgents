#!/usr/bin/env bash
# Between coverage threshold attempts (see verify_verification.sh):
# Re-run the full unit-test aggregate and refresh Kover XML so a second threshold
# attempt reflects new tests or a clean re-run. Intended to run once after attempt 1 fails.
# Usage: coverage_supplement_tests.sh <feature> [project_root]
set -euo pipefail
FEATURE="${1:?Usage: coverage_supplement_tests.sh <feature> [project_root]}"
ROOT="${2:-.}"
cd "$ROOT"
if [ ! -f "./gradlew" ]; then
  echo "[coverage_supplement_tests] gradlew not found in $ROOT" >&2
  exit 1
fi
./gradlew test --no-daemon -q
./gradlew koverXmlReport --no-daemon -q
echo "[coverage_supplement_tests] OK feature=$FEATURE"
