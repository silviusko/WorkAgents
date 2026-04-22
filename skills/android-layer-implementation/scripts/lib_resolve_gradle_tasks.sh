#!/usr/bin/env bash
# Sourced by verify_domain.sh, verify_data.sh, verify_presentation.sh
# Sets RESOLVED_GRADLE_TASK and GRADLE_TASK_SOURCE_DETAIL for JSON checks.

resolve_gradle_domain_task() {
  local root="${1:-.}"
  if [ -n "${GRADLE_DOMAIN_TASK:-}" ]; then
    export RESOLVED_GRADLE_TASK="$GRADLE_DOMAIN_TASK"
    export GRADLE_TASK_SOURCE_DETAIL="explicit GRADLE_DOMAIN_TASK"
    return 0
  fi
  if (cd "$root" && ./gradlew :core:domain:test --dry-run --no-daemon -q >/dev/null 2>&1); then
    export RESOLVED_GRADLE_TASK=":core:domain:test"
    export GRADLE_TASK_SOURCE_DETAIL="default layer :core:domain:test"
  else
    export RESOLVED_GRADLE_TASK="test"
    export GRADLE_TASK_SOURCE_DETAIL="fallback whole-project test (set GRADLE_DOMAIN_TASK if no :core:domain)"
  fi
}

resolve_gradle_data_task() {
  local root="${1:-.}"
  if [ -n "${GRADLE_DATA_TASK:-}" ]; then
    export RESOLVED_GRADLE_TASK="$GRADLE_DATA_TASK"
    export GRADLE_TASK_SOURCE_DETAIL="explicit GRADLE_DATA_TASK"
    return 0
  fi
  if (cd "$root" && ./gradlew :core:data:testDebugUnitTest --dry-run --no-daemon -q >/dev/null 2>&1); then
    export RESOLVED_GRADLE_TASK=":core:data:testDebugUnitTest"
    export GRADLE_TASK_SOURCE_DETAIL="default layer :core:data:testDebugUnitTest"
  else
    export RESOLVED_GRADLE_TASK="test"
    export GRADLE_TASK_SOURCE_DETAIL="fallback whole-project test (set GRADLE_DATA_TASK if no :core:data)"
  fi
}

resolve_gradle_presentation_task() {
  local root="${1:-.}"
  if [ -n "${GRADLE_PRES_TASK:-}" ]; then
    export RESOLVED_GRADLE_TASK="$GRADLE_PRES_TASK"
    export GRADLE_TASK_SOURCE_DETAIL="explicit GRADLE_PRES_TASK"
    return 0
  fi
  export RESOLVED_GRADLE_TASK="test"
  export GRADLE_TASK_SOURCE_DETAIL="default whole-project test (set GRADLE_PRES_TASK e.g. :feature:foo:testDebugUnitTest)"
}

# STRICT_PHASE_TOKEN=1 and EXPECTED_PHASE_TOKEN=... → require substring in task.md
check_strict_phase_token() {
  local task_md="$1"
  if [ "${STRICT_PHASE_TOKEN:-0}" != "1" ]; then
    echo 1
    return 0
  fi
  if [ -z "${EXPECTED_PHASE_TOKEN:-}" ]; then
    echo 1
    return 0
  fi
  if [ ! -f "$task_md" ]; then
    echo 0
    return 0
  fi
  if grep -qF "$EXPECTED_PHASE_TOKEN" "$task_md" 2>/dev/null; then
    echo 1
  else
    echo 0
  fi
}
