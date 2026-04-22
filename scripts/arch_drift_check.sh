#!/usr/bin/env bash
# scripts/arch_drift_check.sh
# Ensures DDD layer purity by checking for illegal imports.
# Usage: arch_drift_check.sh <project_root>

set -e

PROJECT_ROOT="${1:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"

echo "--- Architecture Drift Check ---"

# 1. Locate the domain layer
DOMAIN_PATHS=$(find "$PROJECT_ROOT" -type d -name "domain" -not -path "*/build/*" -not -path "*/.git/*")

if [ -z "$DOMAIN_PATHS" ]; then
    echo "[INFO] No 'domain' directories found. Check skipped or project structure differs."
    exit 0
fi

FAILED=0

for DOMAIN_DIR in $DOMAIN_PATHS; do
    echo "[CHECK] Checking purity for: $DOMAIN_DIR"
    
    # Illegal imports for Domain layer: data, presentation, ui, di (implementation)
    # We allow some standard android imports if necessary, but typically domain is pure Kotlin.
    # Exclude tests as they might need to mock or reference other things (though ideally not).
    
    ILLEGAL_IMPORTS=$(grep -rE "import .*\.(data|presentation|ui|viewmodel|di)\." "$DOMAIN_DIR" \
        --exclude-dir="test" \
        --exclude-dir="androidTest" \
        --exclude-dir="build" || true)
    
    if [ -n "$ILLEGAL_IMPORTS" ]; then
        echo "[ERROR] Illegal outward dependencies found in Domain layer ($DOMAIN_DIR):"
        echo "$ILLEGAL_IMPORTS"
        FAILED=1
    fi
done

if [ "$FAILED" -eq 1 ]; then
    echo "--- [RESULT] Architecture Drift Check: FAILED ---"
    exit 1
else
    echo "--- [RESULT] Architecture Drift Check: PASSED ---"
    exit 0
fi
