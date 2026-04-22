#!/usr/bin/env bash
# Run verify_<gate>.sh for Android DDD orchestrator gates 1–10 in order. Exits on first failure.
# Script resolution: $PROJECT_ROOT/scripts/verify_<gate>.sh if present, else
# $SKILLS_ROOT/android-ddd-<skill>/scripts/verify_<gate>.sh (same as workflow-orchestrator SKILL.md).
#
# Usage: run_all_gates.sh <feature> [project_root]
# Env: SKILLS_ROOT — directory containing android-ddd-* skill folders (default: grandparent of this script's dir, i.e. the "skills" folder next to workflow-orchestrator).
#
set -euo pipefail

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  echo "Usage: run_all_gates.sh <feature> [project_root]"
  echo "  Runs verify_problem_frames … verify_verification in orchestrator order."
  echo "  Optional: export VERIFY_VERIFICATION_REQUIRES_QA=1 before gate 10 (see coverage-verification)."
  exit 0
fi

FEATURE="${1:?Usage: run_all_gates.sh <feature> [project_root]}"
PROJECT_ROOT="${2:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Default SKILLS_ROOT: .../skills (parent of workflow-orchestrator)
SKILLS_ROOT="${SKILLS_ROOT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

resolve_script() {
  local verify_script="$1"
  local skill_dir="$2"
  local proj="$PROJECT_ROOT/scripts/$verify_script"
  local skill="$SKILLS_ROOT/$skill_dir/scripts/$verify_script"
  if [ -f "$proj" ]; then
    echo "$proj"
    return 0
  fi
  if [ -f "$skill" ]; then
    echo "$skill"
    return 0
  fi
  echo "run_all_gates.sh: cannot find $verify_script (tried $proj and $skill)" >&2
  echo "Set SKILLS_ROOT to the folder that contains android-ddd-* skill directories." >&2
  exit 1
}

run_gate() {
  local verify_script="$1"
  local skill_dir="$2"
  local path
  path="$(resolve_script "$verify_script" "$skill_dir")"
  echo "==> $verify_script ($path)"
  bash "$path" "$FEATURE" "$PROJECT_ROOT"
}

run_gate "verify_problem_frames.sh" "problem-frames"
run_gate "verify_event_storming.sh" "event-storming"
run_gate "verify_context_spec.sh" "bdd-specification"
run_gate "verify_planning.sh" "feature-planning"

# Implementation Phase Snapshots
if [ -f "$PROJECT_ROOT/scripts/gate_snapshot.sh" ]; then
  bash "$PROJECT_ROOT/scripts/gate_snapshot.sh" "pre-implementation" "$PROJECT_ROOT"
fi

run_gate "verify_domain.sh" "android-layer-implementation"
run_gate "verify_data.sh" "android-layer-implementation"
run_gate "verify_presentation.sh" "android-layer-implementation"
run_gate "verify_code_review.sh" "android-code-review"
run_gate "verify_qa.sh" "android-qa"
run_gate "verify_verification.sh" "coverage-verification"

echo '{"gate":"all","status":"passed","checks":["gates_1_through_10"]}'
