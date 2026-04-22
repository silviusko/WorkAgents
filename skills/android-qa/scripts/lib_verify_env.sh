#!/usr/bin/env bash
# 產物目錄：document/<feature>/（feature 為 Phase 0 選定的 slug，由 gate 腳本第一參數傳入）。
# 呼叫端須先設定 PROJECT_ROOT，再 source 本檔。
# 若已設定 FEATURE，則 VERIFY_DIR 預設為 document/<feature>/（除非已預先 export VERIFY_DIR）。
# 僅設定 PROJECT_ROOT、不設定 FEATURE 時（例如 verify_lessons_learned）：不覆寫既有 VERIFY_DIR。
# shellcheck disable=SC2034
: "${PROJECT_ROOT:?PROJECT_ROOT must be set before sourcing lib_verify_env.sh}"
if [ -n "${FEATURE:-}" ]; then
  export VERIFY_DIR="${VERIFY_DIR:-$PROJECT_ROOT/document/${FEATURE}}"
fi

auto_commit_if_passed() {
  local gate_id=$1
  local feature=$2
  local exit_code=$3
  if [ "$exit_code" -eq 0 ] && [ "${AUTO_COMMIT:-1}" = "1" ]; then
    echo "Gate $gate_id passed. Auto-committing changes..."
    git add .
    git commit -m "feat($feature): complete $gate_id gate" || echo "Nothing to commit for $gate_id."
  fi
  return "$exit_code"
}
