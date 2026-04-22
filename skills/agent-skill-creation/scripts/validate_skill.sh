#!/bin/bash
# Validate Agent Skill structure and content according to Agent Skills specification

SKILL_DIR=$1

if [ -z "$SKILL_DIR" ]; then
    echo "Usage: $0 <skill-directory>"
    echo "Example: $0 path/to/your/skills/my-skill"
    exit 1
fi

if [ ! -d "$SKILL_DIR" ]; then
    echo "Error: Directory '$SKILL_DIR' not found"
    exit 1
fi

echo "=== Checking $SKILL_DIR ==="

# Check SKILL.md exists
if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
    echo "❌ SKILL.md not found. FIX: Create SKILL.md in the root of your skill directory."
    exit 1
fi
echo "✅ SKILL.md exists"

# Check YAML frontmatter
if ! grep -q "^---$" "$SKILL_DIR/SKILL.md"; then
    echo "❌ YAML frontmatter not found. FIX: Add '---' at the top and bottom of the YAML block in SKILL.md."
    exit 1
fi
echo "✅ YAML frontmatter found"

# Extract name field from first YAML frontmatter block only
NAME=$(awk '/^---$/{flag=1; next} /^---$/{flag=0} flag && /^name:/{print $2; exit}' "$SKILL_DIR/SKILL.md" | sed 's/^[[:space:]]*//' | sed 's/[[:space:]]*$//')
DIR_NAME=$(basename "$SKILL_DIR")

if [ -z "$NAME" ]; then
    echo "❌ 'name' field not found. FIX: Add 'name: skill-folder-name' to your YAML frontmatter."
    exit 1
fi
echo "✅ 'name' field: $NAME"

# Check name matches directory
if [ "$NAME" != "$DIR_NAME" ]; then
    echo "❌ Name mismatch: '$NAME' != '$DIR_NAME'. FIX: Ensure 'name' in YAML matches the folder name exactly."
    exit 1
fi
echo "✅ Name matches directory"

# Validate name format (lowercase, hyphens only, no consecutive hyphens, no leading/trailing hyphens)
if [[ ! "$NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "❌ Name format invalid. FIX: Use lowercase, numbers, and single hyphens only (avoid leading/trailing hyphens)."
    exit 1
fi
echo "✅ Name format valid"

# Check description field from first YAML frontmatter block only
DESC=$(awk '/^---$/{flag=1; next} /^---$/{flag=0} flag && /^description:/{print substr($0, index($0,$2)); exit}' "$SKILL_DIR/SKILL.md" | sed 's/^[[:space:]]*//')
if [ -z "$DESC" ]; then
    echo "❌ 'description' field not found. FIX: Add a brief 'description: ...' to your YAML frontmatter."
    exit 1
fi
DESC_LEN=${#DESC}
if [ $DESC_LEN -gt 1024 ]; then
    echo "⚠️  Description length: $DESC_LEN chars (exceeds 1024 max)"
else
    echo "✅ 'description' field: $DESC_LEN chars"
fi

# Check file length
LINES=$(wc -l < "$SKILL_DIR/SKILL.md")
if [ $LINES -gt 500 ]; then
    echo "⚠️  File length: $LINES lines (exceeds 500 recommended)"
else
    echo "✅ File length: $LINES lines"
fi

# Check for references directory
if [ -d "$SKILL_DIR/references" ]; then
    REF_COUNT=$(find "$SKILL_DIR/references" -name "*.md" | wc -l)
    echo "✅ References directory found ($REF_COUNT files)"
fi

# Check for scripts directory
if [ -d "$SKILL_DIR/scripts" ]; then
    SCRIPT_COUNT=$(find "$SKILL_DIR/scripts" -type f | wc -l)
    echo "✅ Scripts directory found ($SCRIPT_COUNT files)"
fi

# Optional: metadata.pattern (recommended for ~/.agents/skills governance)
FM=$(sed -n '/^---$/,/^---$/p' "$SKILL_DIR/SKILL.md" | sed '1d;$d')
if echo "$FM" | grep -q '^  pattern:'; then
    PATTERN=$(echo "$FM" | grep '^  pattern:' | head -1 | sed 's/^  pattern:[[:space:]]*//')
    echo "✅ Optional metadata.pattern: $PATTERN"
else
    echo "ℹ️  Optional: add metadata.pattern (tool-wrapper | generator | reviewer | inversion | pipeline) per agent-skill-creation"
fi

echo ""
echo "=== Validation Complete ==="