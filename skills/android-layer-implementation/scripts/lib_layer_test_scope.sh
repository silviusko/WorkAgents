#!/usr/bin/env bash
# Sourced by verify_domain.sh, verify_data.sh, verify_presentation.sh
# Optional scoped tests: document/<feature>/layer_test_scope.json — same shape per layer:
#   { "domain": { "tests": ["*.FooTest"] }, "data": {...}, "presentation": {...} }
# When "tests" is non-empty: ./gradlew <layerTask> --tests ...
# When empty/missing: run full layer Gradle task.
#
# Synthetic placeholder ban (forbidden in tests): fail("RED gate…"), *RedGatePlaceholder*, red_gate_placeholder

# Args: project_root feature layer (domain|data|presentation)
# Prints one --tests pattern per line to stdout.
layer_scope_list_tests() {
  local root="$1"
  local feat="$2"
  local layer="$3"
  python3 << PY
import json
from pathlib import Path
root = Path("$root")
feat = "$feat"
layer = "$layer"
p = root / "document" / feat / "layer_test_scope.json"
if p.exists():
    data = json.loads(p.read_text(encoding="utf-8"))
    block = data.get(layer)
    if isinstance(block, dict):
        for t in block.get("tests") or []:
            if isinstance(t, str) and t.strip():
                print(t.strip())
PY
}

# Args: project_root layer — returns 0 if clean, 1 if forbidden placeholder patterns found.
layer_placeholder_ban() {
  local root="${1:?}"
  local layer="${2:?}"
  local bad=0
  case "$layer" in
    domain)
      _layer_scan_placeholder "$root/core/domain/src/test" || bad=1
      ;;
    data)
      _layer_scan_placeholder "$root/core/data/src/test" || bad=1
      ;;
    presentation)
      local d
      for d in "$root"/feature/*/src/test; do
        [ -d "$d" ] || continue
        _layer_scan_placeholder "$d" || bad=1
      done
      [ -d "$root/app/src/test" ] && { _layer_scan_placeholder "$root/app/src/test" || bad=1; }
      ;;
    *)
      return 0
      ;;
  esac
  return "$bad"
}

_layer_scan_placeholder() {
  local dir="$1"
  [ -d "$dir" ] || return 0
  if grep -rEn --include='*.kt' \
    -e 'fail\(\s*"(RED gate|red gate)' \
    -e 'red_gate_placeholder' \
    -e 'RedGatePlaceholder' \
    "$dir" 2>/dev/null | grep -q .; then
    echo "lib_layer_test_scope: forbidden synthetic placeholder pattern under $dir" >&2
    grep -rEn --include='*.kt' \
      -e 'fail\(\s*"(RED gate|red gate)' \
      -e 'red_gate_placeholder' \
      -e 'RedGatePlaceholder' \
      "$dir" 2>&1 | head -n 40 >&2
    return 1
  fi
  return 0
}

# Back-compat for any script still sourcing old name
red_layer_placeholder_ban() { layer_placeholder_ban "$@"; }
red_scope_list_tests() { layer_scope_list_tests "$@"; }
