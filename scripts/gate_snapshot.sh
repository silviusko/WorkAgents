#!/usr/bin/env bash
# scripts/gate_snapshot.sh
# Creates a Git snapshot before a gate to allow easy rollback.
# Usage: gate_snapshot.sh <gate_id> [project_root]

set -e

GATE_ID="${1:?Usage: gate_snapshot.sh <gate_id> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"

cd "$PROJECT_ROOT"

if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "[INFO] Not a git repository. Skipping snapshot."
    exit 0
fi

# Ensure no uncommitted changes that might get lost (or just snapshot HEAD)
# Actually, the snapshot is of the current HEAD.
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
SNAPSHOT_TAG="gate-snapshot-$GATE_ID-$TIMESTAMP"

# We also maintain a 'last-stable' tag for easy reference
git tag -f "last-stable" HEAD > /dev/null 2>&1 || true
git tag "$SNAPSHOT_TAG" HEAD

echo "[INFO] Created snapshot tag: $SNAPSHOT_TAG (and updated 'last-stable')"
