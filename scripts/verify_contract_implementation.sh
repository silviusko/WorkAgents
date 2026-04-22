#!/usr/bin/env bash
# scripts/verify_contract_implementation.sh
# Ensures Domain layer implements DBC (Design by Contract) through require() and check().
# Usage: verify_contract_implementation.sh <project_root>

set -e

PROJECT_ROOT="${1:-.}"
PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"

echo "--- DBC Implementation Check ---"

DOMAIN_PATHS=$(find "$PROJECT_ROOT" -type d -name "domain" -not -path "*/build/*" -not -path "*/.git/*")

if [ -z "$DOMAIN_PATHS" ]; then
    echo "[INFO] No 'domain' directories found. DBC check skipped."
    exit 0
fi

for DOMAIN_DIR in $DOMAIN_PATHS; do
    echo "[CHECK] Scanning for contracts in: $DOMAIN_DIR"
    
    # Identify files that ARE likely to need contracts (UseCases, Entities, Aggregates)
    # Exclude simple DTOs/Value Objects if they are just data classes with no logic (though even they should have require)
    
    TARGET_FILES=$(find "$DOMAIN_DIR" -name "*.kt" -not -path "*/test/*" -not -path "*/androidTest/*")
    
    for FILE in $TARGET_FILES; do
        # Check if file contains a class or interface
        if grep -qE "class|interface|object" "$FILE"; then
            if ! grep -qE "require\(|check\(|assert|throw" "$FILE"; then
                echo "[WARN] Potential missing contract in: $FILE (No require/check/throw found)"
            fi
        fi
    done
done

echo "--- [RESULT] DBC Implementation Check complete ---"
exit 0
