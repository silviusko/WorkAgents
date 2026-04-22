#!/usr/bin/env bash
# verify_commits.sh: Checks if all "passed" gates in phase_verification.json have corresponding git commits.
# Usage: ./scripts/verify_commits.sh [feature_slug]

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

if [ -n "$1" ]; then
  JSON_FILES="document/$1/phase_verification.json"
else
  JSON_FILES=$(find document -name "phase_verification.json")
fi

if [ -z "$JSON_FILES" ]; then
  echo "No phase_verification.json found."
  exit 0
fi

FAILED=0
for json in $JSON_FILES; do
  FEATURE=$(basename "$(dirname "$json")")
  echo "Checking feature: $FEATURE"
  
  # Get passed gates from JSON using python
  PASSED_GATES=$(python3 -c "import json, sys; d=json.load(open('$json')); print(' '.join([g for g, r in d.get('phases', {}).items() if r.get('status') == 'passed']))")
  
  for gate in $PASSED_GATES; do
    # Check if a commit exists with the expected message
    # Pattern: complete <gate> gate
    if ! git log --oneline --grep="complete $gate gate" | grep -q "$gate"; then
      echo "  [FAIL] Gate '$gate' is marked passed in JSON but no corresponding commit was found in git log."
      FAILED=1
    else
      echo "  [PASS] Gate '$gate' has a corresponding commit."
    fi
  done
done

if [ $FAILED -eq 1 ]; then
  echo "Verification FAILED: Some passed gates are missing commits."
  exit 1
else
  echo "Verification PASSED: All passed gates have corresponding commits."
  exit 0
fi
