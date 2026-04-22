#!/usr/bin/env bash
# Symlink canonical skills/, agents/, and rules/ into tool-specific locations.
# Does not use npx skills.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

SKILLS_REPO_ROOT="${DEFAULT_REPO_ROOT}"
TARGET_PROJECT_ROOT="$(pwd)"
SCOPE="${SKILLS_SCOPE:-}"
PROVIDERS="${SKILLS_PROVIDERS:-}"
WITH_SKILLS=true
WITH_AGENTS=false
WITH_RULES=false
DRY_RUN=false
YES=false
UNINSTALL=false

# Portable absolute canonical path (resolves symlinks). Requires Python 3.
_realpath() {
  python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$1"
}

usage() {
  cat <<'EOF'
Usage: setup.sh [OPTIONS]

Canonical layout (under --repo-root):
  skills/<name>/SKILL.md
  agents/*.md
  rules/*.mdc (and other rule files; README.md is skipped)

Commands:
  (default)     Install / refresh symlinks
  --uninstall   Remove only symlinks that point into this repo (skills/,
                agents/, rules/)

Options:
  --repo-root PATH     Repository root (default: parent of scripts/). Any path
                       (absolute or relative to cwd); normalized with realpath.
  --scope project|global
  --providers LIST     Comma-separated: cursor,claude-code,gemini-cli,antigravity
  --with-skills        Link skills (default on)
  --without-skills     Skip skills
  --with-agents     Link agents (see docs for vendor paths)
  --with-rules         Link rules/ -> --rules-target (default: .agent/rules) and,
                       when --providers lists them, .cursor/rules / .claude/rules
  --agents-target   Relative to repo root (default: .agent/agents)
  --rules-target       Relative to repo root (default: .agent/rules); see docs
  --dry-run            Print actions only
  -y, --yes            Non-interactive; skip overwrite confirmation
  -h, --help           This help

Environment:
  SKILLS_SCOPE, SKILLS_PROVIDERS, SETUP_DRY_RUN=1
EOF
}

log() { printf '%s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

command -v python3 >/dev/null 2>&1 || die "python3 is required for path checks (realpath)."

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo-root) SKILLS_REPO_ROOT="${2:?}"; shift 2 ;;
    --scope) SCOPE="${2:?}"; shift 2 ;;
    --providers) PROVIDERS="${2:?}"; shift 2 ;;
    --with-skills) WITH_SKILLS=true; shift ;;
    --without-skills) WITH_SKILLS=false; shift ;;
    --with-agents) WITH_AGENTS=true; shift ;;
    --with-rules) WITH_RULES=true; shift ;;
    --agents-target) AGENTS_TARGET="${2:?}"; shift 2 ;;
    --rules-target) RULES_TARGET="${2:?}"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    -y|--yes) YES=true; shift ;;
    --uninstall) UNINSTALL=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown option: $1" ;;
  esac
done

[[ "${SETUP_DRY_RUN:-}" == "1" ]] && DRY_RUN=true

# Resolve skills repo root: where the canonical skills/agents/rules live.
SKILLS_REPO_ROOT="$(_realpath "$SKILLS_REPO_ROOT")"
SKILLS_SRC="${SKILLS_REPO_ROOT}/skills"
AGENTS_SRC="${SKILLS_REPO_ROOT}/agents"
RULES_SRC="${SKILLS_REPO_ROOT}/rules"

# Resolve target project root: where symlinks should be created for Project scope.
if [[ -n "$TARGET_PROJECT_ROOT" && -d "$TARGET_PROJECT_ROOT" ]]; then
  TARGET_PROJECT_ROOT="$(_realpath "$TARGET_PROJECT_ROOT")"
else
  TARGET_PROJECT_ROOT="$(pwd)"
fi

agents_vendor_dest_for_provider() {
  local p="$1"
  if [[ "$SCOPE" == "global" ]]; then
    case "$p" in
      cursor) printf '%s' "${HOME}/.cursor/agents" ;;
      claude-code) printf '%s' "${HOME}/.claude/agents" ;;
      gemini-cli) printf '%s' "${HOME}/.gemini/agents" ;;
      codex) printf '%s' "${HOME}/.codex/agents" ;;
      *) printf '' ;;
    esac
  else
    case "$p" in
      cursor) printf '%s' "${TARGET_PROJECT_ROOT}/.cursor/agents" ;;
      claude-code) printf '%s' "${TARGET_PROJECT_ROOT}/.claude/agents" ;;
      gemini-cli) printf '%s' "${TARGET_PROJECT_ROOT}/.gemini/agents" ;;
      codex) printf '%s' "${TARGET_PROJECT_ROOT}/.codex/agents" ;;
      *) printf '' ;;
    esac
  fi
}

agent_targets_collect() {
  local d="$1"
  local x
  for x in "${AGENT_TARGETS[@]:-}"; do
    [[ "$x" == "$d" ]] && return 0
  done
  AGENT_TARGETS+=("$d")
}

RULES_TARGETS=()
rules_targets_collect() {
  local d="$1"
  local x
  for x in "${RULES_TARGETS[@]:-}"; do
    [[ "$x" == "$d" ]] && return 0
  done
  RULES_TARGETS+=("$d")
}

# Cursor: .cursor/rules (e.g. *.mdc). Claude Code: .claude/rules (*.md).
# Gemini / Antigravity use GEMINI.md-style context, not a shared multi-file rules dir — see docs.
rules_dest_for_provider() {
  local p="$1"
  if [[ "$SCOPE" == "global" ]]; then
    case "$p" in
      cursor) printf '%s' "${HOME}/.cursor/rules" ;;
      claude-code) printf '%s' "${HOME}/.claude/rules" ;;
      gemini-cli) printf '%s' "${HOME}/.gemini/rules" ;;
      *) printf '' ;;
    esac
  else
    case "$p" in
      cursor) printf '%s' "${TARGET_PROJECT_ROOT}/.cursor/rules" ;;
      claude-code) printf '%s' "${TARGET_PROJECT_ROOT}/.claude/rules" ;;
      gemini-cli) printf '%s' "${TARGET_PROJECT_ROOT}/.gemini/rules" ;;
      *) printf '' ;;
    esac
  fi
}

skills_dest_for_provider() {
  local p="$1"
  if [[ "$SCOPE" == "global" ]]; then
    case "$p" in
      gemini-cli) printf '%s' "${HOME}/.gemini/skills" ;;
      cursor) printf '%s' "${HOME}/.cursor/skills" ;;
      claude-code) printf '%s' "${HOME}/.claude/skills" ;;
      codex) printf '%s' "${HOME}/.codex/skills" ;;
      antigravity) printf '%s' "${HOME}/.agents/skills" ;;
      *) printf '' ;;
    esac
  else
    case "$p" in
      gemini-cli) printf '%s' "${TARGET_PROJECT_ROOT}/.gemini/skills" ;;
      cursor) printf '%s' "${TARGET_PROJECT_ROOT}/.cursor/skills" ;;
      claude-code) printf '%s' "${TARGET_PROJECT_ROOT}/.claude/skills" ;;
      codex) printf '%s' "${TARGET_PROJECT_ROOT}/.codex/skills" ;;
      antigravity) printf '%s' "${TARGET_PROJECT_ROOT}/.agents/skills" ;;
      *) printf '' ;;
    esac
  fi
}

# Returns 0 if dest already correct (skip), 1 if must create/overwrite, 2 if conflict (needs confirm unless -y)
# Sets global LAST_CONFLICT_MSG for batching.
LAST_CONFLICT_MSG=""
classify_install_dest() {
  local dest="$1" src="$2" mode="${3:-link}"
  local dest_real src_real
  LAST_CONFLICT_MSG=""
  if [[ ! -e "$dest" && ! -L "$dest" ]]; then
    return 1
  fi
  if [[ -L "$dest" ]]; then
    dest_real="$(_realpath "$dest")"
    src_real="$(_realpath "$src")"
    if [[ "$dest_real" == "$src_real" ]]; then
      return 0
    fi
    LAST_CONFLICT_MSG="symlink points elsewhere: ${dest} -> ${dest_real} (expected -> ${src_real})"
    return 2
  fi
  # Physical file
  if [[ "$mode" == "copy" ]]; then
    if cmp -s "$src" "$dest"; then
      return 0
    fi
    LAST_CONFLICT_MSG="physical file exists and differs: ${dest}"
    return 2
  fi
  LAST_CONFLICT_MSG="exists and is not a symlink: ${dest}"
  return 2
}

CONFIRM_BATCH_DONE=false
confirm_overwrites() {
  [[ "$YES" == true ]] && return 0
  [[ ${#PENDING_OVERWRITES[@]} -eq 0 ]] && return 0
  [[ "$CONFIRM_BATCH_DONE" == true ]] && return 0
  log ""
  log "The following paths need overwrite (wrong symlink, or non-symlink in the way):"
  local line
  for line in ${PENDING_OVERWRITES[@]+"${PENDING_OVERWRITES[@]}"}; do
    log "  - ${line}"
  done
  log ""
  read -r -p "Proceed with overwrite? [y/N] " ans || true
  if [[ "${ans:-}" != "y" && "${ans:-}" != "Y" ]]; then
    die "Aborted by user (use -y to skip this prompt)."
  fi
  CONFIRM_BATCH_DONE=true
}

PENDING_OVERWRITES=()
queue_overwrite() {
  PENDING_OVERWRITES+=("$1")
}

PRECONFIRMED=false

install_skill_tree() {
  local src="$1" dest="$2"
  local st
  if classify_install_dest "$dest" "$src"; then
    st=0
  else
    st=$?
  fi
  if [[ "$st" -eq 0 ]]; then
    log "[skip ok] ${dest}"
    return 0
  fi
  if [[ "$st" -eq 2 && "$PRECONFIRMED" != true ]]; then
    queue_overwrite "${LAST_CONFLICT_MSG}"
    confirm_overwrites
  fi
  if [[ "$DRY_RUN" == true ]]; then
    log "[dry-run] ln -sfn '${src}' '${dest}'"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  ln -sfn "$src" "$dest"
}

install_file_or_link() {
  local src="$1" dest="$2" mode="${3:-link}"
  local st
  if classify_install_dest "$dest" "$src" "$mode"; then
    st=0
  else
    st=$?
  fi
  if [[ "$st" -eq 0 ]]; then
    log "[skip ok] ${dest}"
    return 0
  fi
  if [[ "$st" -eq 2 && "$PRECONFIRMED" != true ]]; then
    queue_overwrite "${LAST_CONFLICT_MSG}"
    confirm_overwrites
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ "$mode" == "copy" ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      log "[dry-run] cp '${src}' '${dest}'"
      return 0
    fi
    cp "$src" "$dest"
    log "Copied file: ${dest}"
  else
    if [[ "$DRY_RUN" == true ]]; then
      log "[dry-run] ln -sfn '${src}' '${dest}'"
      return 0
    fi
    ln -sfn "$src" "$dest"
  fi
}

prompt_yes() {
  local msg="$1"
  [[ "$YES" == true ]] && return 0
  read -r -p "${msg} [y/N] " ans || true
  [[ "${ans:-}" == "y" || "${ans:-}" == "Y" ]]
}

interactive_scope() {
  [[ -n "$SCOPE" ]] && return 0
  log "Select installation scope:"
  log "  1) Project (Local Workspace: ${TARGET_PROJECT_ROOT})"
  log "  2) Global  (User Settings: ${HOME})"
  read -r -p "Choice [1]: " choice || true
  choice="${choice:-1}"
  case "$choice" in
    1|project) SCOPE="project" ;;
    2|global) SCOPE="global" ;;
    *) SCOPE="project" ;;
  esac
  log "Scope set to: $SCOPE"
}

interactive_providers() {
  log "Select providers (space-separated numbers, default 1):"
  log "  1) cursor"
  log "  2) claude-code"
  log "  3) gemini-cli"
  log "  4) antigravity"
  log "  5) codex (skills only)"
  read -r -p "Choice: " choice || true
  choice="${choice:-1}"
  local out=()
  local tok
  for tok in $choice; do
    case "$tok" in
      1|cursor) out+=("cursor") ;;
      2|claude-code) out+=("claude-code") ;;
      3|gemini-cli) out+=("gemini-cli") ;;
      4|antigravity) out+=("antigravity") ;;
      5|codex) out+=("codex") ;;
    esac
  done
  if [[ ${#out[@]} -eq 0 ]]; then
    out=("cursor")
  fi
  PROVIDERS=$(IFS=,; echo "${out[*]}")
}

# --- Uninstall: remove only symlinks whose target is under SKILLS_REPO_ROOT/{skills,agents,rules} ---
is_ours_symlink() {
  local dest="$1"
  if [[ -L "$dest" ]]; then
    local t
    t="$(_realpath "$dest")"
    case "$t" in
      "${SKILLS_REPO_ROOT}/skills/"*|"${SKILLS_REPO_ROOT}/agents/"*|"${SKILLS_REPO_ROOT}/rules/"*) return 0 ;;
      *) return 1 ;;
    esac
  fi
  # For Gemini agents might be copies (physical files).
  # We check if they are in a known Gemini agent path and match one of our agent files.
  if [[ ! -L "$dest" && -f "$dest" ]]; then
    # Must be in a path ending in .gemini/agents
    if [[ "$dest" == *".gemini/agents/"* ]]; then
      local base_name="$(basename "$dest")"
      if [[ -f "${AGENTS_SRC}/${base_name}" ]]; then
        # Last safety: check if content is identical
        if cmp -s "${AGENTS_SRC}/${base_name}" "$dest"; then
           return 0
        fi
      fi
    fi
  fi
  return 1
}

PENDING_REMOVALS=()
SCAN_ONLY=false

uninstall_one_file() {
  local dest="$1"
  if [[ ! -e "$dest" && ! -L "$dest" ]]; then
    return 0
  fi
  if is_ours_symlink "$dest"; then
    if [[ "$SCAN_ONLY" == true ]]; then
      PENDING_REMOVALS+=("${dest}")
    elif [[ "$DRY_RUN" == true ]]; then
      log "[dry-run] rm -f '${dest}'"
    else
      rm -f "$dest"
      if [[ -L "$dest" ]]; then
        log "Removed symlink: ${dest}"
      else
        log "Removed physical file: ${dest}"
      fi
    fi
    return 0
  fi
}

run_uninstall() {
  if [[ "$SCAN_ONLY" != true ]]; then
    log "Uninstalling repository-linked symlinks..."
  fi
  local ALL_P=(cursor claude-code gemini-cli codex antigravity)
  local ALL_S=(project global)
  local p s base name skill_dir f base_name vd rd target_root
  local SEEN="|"

  _run_per_scope() {
    local cur_scope="$1"
    local SCOPE="$cur_scope" # Override local scope for destination getters

    # Skills: target-based scanning (exhaustive)
    for p in "${ALL_P[@]}"; do
      base="$(skills_dest_for_provider "$p")"
      [[ -z "$base" ]] && continue
      [[ "$SEEN" == *"|${base}|"* ]] && continue
      SEEN="${SEEN}${base}|"
      [[ -d "$base" ]] || continue
      
      while IFS= read -r -d '' f; do
        uninstall_one_file "$f"
      done < <(find "$base" -maxdepth 1 \( -type l -o -type f \) -print0 2>/dev/null || true)
    done

    # Agents: target-based scanning (exhaustive)
    AGENT_TARGETS=()
    for p in "${ALL_P[@]}"; do
      vd="$(agents_vendor_dest_for_provider "$p")"
      [[ -n "$vd" ]] && agent_targets_collect "$vd"
    done
    for target_root in ${AGENT_TARGETS[@]+"${AGENT_TARGETS[@]}"}; do
      [[ -d "$target_root" ]] || continue
      
      local find_depth=1
      if [[ "$target_root" == *"/skills" ]]; then
        find_depth=2
      fi

      while IFS= read -r -d '' f; do
        uninstall_one_file "$f"
        # If it was a wrapped skill, try cleaning the subdirectory
        if [[ "$target_root" == *"/skills" ]]; then
           rmdir "$(dirname "$f")" 2>/dev/null || true
        fi
      done < <(find "$target_root" -maxdepth "$find_depth" \( -type l -o -type f \) -print0 2>/dev/null || true)
    done

    # Rules: target-based scanning (exhaustive)
    RULES_TARGETS=()
    for p in "${ALL_P[@]}"; do
      rd="$(rules_dest_for_provider "$p")"
      [[ -n "$rd" ]] && rules_targets_collect "$rd"
    done
    for target_root in ${RULES_TARGETS[@]+"${RULES_TARGETS[@]}"}; do
      [[ -d "$target_root" ]] || continue
      while IFS= read -r -d '' f; do
        uninstall_one_file "$f"
      done < <(find "$target_root" -maxdepth 1 -type l -print0 2>/dev/null || true)
    done
  }

  for s in "${ALL_S[@]}"; do
    _run_per_scope "$s"
  done

  if [[ "$SCAN_ONLY" != true ]]; then
    log "Uninstall done."
  fi
}

# --- Install path: pre-scan conflicts (optional second pass) ---
# We use queue + confirm inside each install_* after classify - but first call may need batch.
# Simpler: collect ALL pending overwrites in a first pass, then confirm once, then second pass install.
# For brevity, we use on-demand confirm when first overwrite is needed (flush queue once).

if [[ "$UNINSTALL" == true ]]; then
  # Phase 1: Scan
  SCAN_ONLY=true
  run_uninstall
  
  if [[ ${#PENDING_REMOVALS[@]} -eq 0 ]]; then
    log "No repository-linked symlinks found to uninstall."
    exit 0
  fi

  log ""
  log "The following symlinks will be removed (All scopes/providers):"
  for line in ${PENDING_REMOVALS[@]+"${PENDING_REMOVALS[@]}"}; do
    log "  - ${line}"
  done
  log ""

  if [[ "$YES" != true ]]; then
    read -r -p "Proceed with exhaustive uninstall? [y/N] " ans || true
    if [[ "${ans:-}" != "y" && "${ans:-}" != "Y" ]]; then
      log "Uninstall cancelled."
      exit 0
    fi
  fi

  # Phase 2: Action
  SCAN_ONLY=false
  run_uninstall
  exit 0
fi

if [[ "$WITH_SKILLS" == true && ! -d "$SKILLS_SRC" ]]; then
  die "Missing skills directory: ${SKILLS_SRC}"
fi

if [[ "$YES" != true ]]; then
  interactive_scope
  if [[ -z "$PROVIDERS" && "$WITH_SKILLS" == true ]]; then
    interactive_providers
  fi
else
  PROVIDERS="${PROVIDERS:-cursor}"
fi

if [[ -n "$PROVIDERS" ]]; then
  WITH_AGENTS=true
  WITH_RULES=true
fi

if [[ -z "$SCOPE" ]]; then
  SCOPE="project"
fi

PROV_ARR=()
_s="${PROVIDERS// /}"
if [[ -n "$_s" ]]; then
  _oifs="$IFS"
  IFS=','
  # shellcheck disable=SC2206
  PROV_ARR=($_s)
  IFS="$_oifs"
fi

# --- Pre-scan: collect all overwrites before touching anything ---
PENDING_OVERWRITES=()
scan_skill_conflicts() {
  local p base name skill_dir dest st
  local SEEN="|"
  for p in ${PROV_ARR[@]+"${PROV_ARR[@]}"}; do
    [[ -z "$p" ]] && continue
    base="$(skills_dest_for_provider "$p")"
    [[ -z "$base" ]] && die "Unknown provider or scope: ${p} / ${SCOPE}"
    [[ "$SEEN" == *"|${base}|"* ]] && continue
    SEEN="${SEEN}${base}|"
    while IFS= read -r -d '' skill_dir; do
      name="$(basename "$skill_dir")"
      [[ -f "${skill_dir}/SKILL.md" ]] || continue
      dest="${base}/${name}"
      if classify_install_dest "$dest" "$skill_dir"; then
        st=0
      else
        st=$?
      fi
      if [[ "$st" -eq 2 ]]; then
        queue_overwrite "${LAST_CONFLICT_MSG}"
      fi
    done < <(find "$SKILLS_SRC" -mindepth 1 -maxdepth 1 -type d -print0)
  done
}

scan_agent_conflicts() {
  [[ "$WITH_AGENTS" == true ]] || return 0
  [[ -d "$AGENTS_SRC" ]] || die "Missing agents directory: ${AGENTS_SRC}"
  AGENT_TARGETS=()
  for p in ${PROV_ARR[@]+"${PROV_ARR[@]}"}; do
    [[ -z "$p" ]] && continue
    vd="$(agents_vendor_dest_for_provider "$p")"
    [[ -n "$vd" ]] && agent_targets_collect "$vd"
  done
  local target_root f base st dest
  for target_root in ${AGENT_TARGETS[@]+"${AGENT_TARGETS[@]}"}; do
    while IFS= read -r -d '' f; do
      base="$(basename "$f")"
      [[ "$base" == README.md ]] && continue
      
      dest="${target_root}/${base}"
      if [[ "$target_root" == *"/skills" ]]; then
        dest="${target_root}/${base%.*}/SKILL.md"
      fi

      if classify_install_dest "$dest" "$f"; then
        st=0
      else
        st=$?
      fi
      if [[ "$st" -eq 2 ]]; then
        queue_overwrite "${LAST_CONFLICT_MSG}"
      fi
    done < <(find "$AGENTS_SRC" -maxdepth 1 -type f \( -name '*.md' -o -name '*.mdc' -o -name '*.toml' \) -print0)
  done
}

scan_rules_conflicts() {
  [[ "$WITH_RULES" == true ]] || return 0
  [[ -d "$RULES_SRC" ]] || die "Missing rules directory: ${RULES_SRC}"
  RULES_TARGETS=()
  for p in ${PROV_ARR[@]+"${PROV_ARR[@]}"}; do
    [[ -z "$p" ]] && continue
    rd="$(rules_dest_for_provider "$p")"
    [[ -n "$rd" ]] && rules_targets_collect "$rd"
  done
  local target_root f base st
  for target_root in ${RULES_TARGETS[@]+"${RULES_TARGETS[@]}"}; do
    while IFS= read -r -d '' f; do
      base="$(basename "$f")"
      [[ "$base" == README.md ]] && continue
      if classify_install_dest "${target_root}/${base}" "$f"; then
        st=0
      else
        st=$?
      fi
      if [[ "$st" -eq 2 ]]; then
        queue_overwrite "${LAST_CONFLICT_MSG}"
      fi
    done < <(find "$RULES_SRC" -maxdepth 1 -type f \( -name '*.mdc' -o -name '*.md' \) -print0)
  done
}

if [[ "$YES" != true ]]; then
  if [[ "$WITH_SKILLS" == true ]]; then
    scan_skill_conflicts
  fi
  scan_agent_conflicts
  scan_rules_conflicts
  if [[ ${#PENDING_OVERWRITES[@]} -gt 0 ]]; then
    log ""
    log "Review before install:"
    for line in ${PENDING_OVERWRITES[@]+"${PENDING_OVERWRITES[@]}"}; do
      log "  - ${line}"
    done
    log ""
    read -r -p "Proceed with overwrite? [y/N] " ans || true
    if [[ "${ans:-}" != "y" && "${ans:-}" != "Y" ]]; then
      die "Aborted by user (use -y to skip this prompt)."
    fi
    CONFIRM_BATCH_DONE=true
  fi
fi

[[ "$YES" == true ]] && PRECONFIRMED=true
[[ "$CONFIRM_BATCH_DONE" == true ]] && PRECONFIRMED=true

# Install
SKILL_BASE_SEEN="|"
if [[ "$WITH_SKILLS" == true ]]; then
  for p in ${PROV_ARR[@]+"${PROV_ARR[@]}"}; do
    [[ -z "$p" ]] && continue
    base="$(skills_dest_for_provider "$p")"
    [[ -z "$base" ]] && die "Unknown provider or scope: ${p} / ${SCOPE}"
    [[ "$SKILL_BASE_SEEN" == *"|${base}|"* ]] && continue
    SKILL_BASE_SEEN="${SKILL_BASE_SEEN}${base}|"
    if [[ "$DRY_RUN" != true ]]; then
      mkdir -p "$base"
    fi
    log "Skills -> ${p}: ${base}"
    while IFS= read -r -d '' skill_dir; do
      name="$(basename "$skill_dir")"
      [[ -f "${skill_dir}/SKILL.md" ]] || continue
      dest="${base}/${name}"
      install_skill_tree "$skill_dir" "$dest"
    done < <(find "$SKILLS_SRC" -mindepth 1 -maxdepth 1 -type d -print0)
  done
fi

if [[ "$WITH_AGENTS" == true ]]; then
  [[ -d "$AGENTS_SRC" ]] || die "Missing agents directory: ${AGENTS_SRC}"
  AGENT_TARGETS=()
  for p in ${PROV_ARR[@]+"${PROV_ARR[@]}"}; do
    [[ -z "$p" ]] && continue
    vd="$(agents_vendor_dest_for_provider "$p")"
    [[ -n "$vd" ]] || continue
    agent_targets_collect "$vd"
  done
  for target_root in ${AGENT_TARGETS[@]+"${AGENT_TARGETS[@]}"}; do
    log "Agents -> ${target_root}"
    if [[ "$DRY_RUN" != true ]]; then
      mkdir -p "$target_root"
    fi
    
    agent_mode="link"
    if [[ "$target_root" == *".gemini/agents"* ]]; then
      agent_mode="copy"
    fi

    while IFS= read -r -d '' f; do
      base="$(basename "$f")"
      [[ "$base" == README.md ]] && continue
      
      # For codex targets, link .toml; for others, link .md (and .mdc for rules context)
      if [[ "$target_root" == *".codex/agents"* ]]; then
        [[ "$base" == *.toml ]] || continue
      else
        [[ "$base" == *.md || "$base" == *.mdc ]] || continue
      fi

      if [[ "$target_root" == *"/skills" ]]; then
        skill_name="${base%.*}"
        if [[ "$DRY_RUN" != true ]]; then
          mkdir -p "${target_root}/${skill_name}"
        fi
        install_file_or_link "$f" "${target_root}/${skill_name}/SKILL.md" "link"
      else
        install_file_or_link "$f" "${target_root}/${base}" "$agent_mode"
      fi
    done < <(find "$AGENTS_SRC" -maxdepth 1 -type f \( -name '*.md' -o -name '*.mdc' -o -name '*.toml' \) -print0)
  done
fi

if [[ "$WITH_RULES" == true ]]; then
  [[ -d "$RULES_SRC" ]] || die "Missing rules directory: ${RULES_SRC}"
  RULES_TARGETS=()
  for p in ${PROV_ARR[@]+"${PROV_ARR[@]}"}; do
    [[ -z "$p" ]] && continue
    rd="$(rules_dest_for_provider "$p")"
    [[ -n "$rd" ]] && rules_targets_collect "$rd"
  done
  for target_root in ${RULES_TARGETS[@]+"${RULES_TARGETS[@]}"}; do
    log "Rules -> ${target_root}"
    while IFS= read -r -d '' f; do
      base="$(basename "$f")"
      [[ "$base" == README.md ]] && continue
      install_file_or_link "$f" "${target_root}/${base}"
    done < <(find "$RULES_SRC" -maxdepth 1 -type f \( -name '*.mdc' -o -name '*.md' \) -print0)
  done
fi

log "Done. scope=${SCOPE} dry-run=${DRY_RUN}"
