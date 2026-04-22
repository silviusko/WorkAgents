# Agent Skill Creation — Specification & Principles

Detailed core principles and directory structure rules based on the [Agent Skills Specification](https://agentskills.io/specification).

## Core Principles

- ✅ **Directory**: A skill is a directory containing at minimum a `SKILL.md` file.
- ✅ **Frontmatter**: `SKILL.md` must contain YAML frontmatter with required `name` and `description`.
- ✅ **name**: Max 64 characters. Lowercase letters, numbers, and hyphens only. Must match parent directory name.
- ✅ **description**: Max 1024 characters. Drives skill discovery and activation.
- ✅ **Body**: No format restrictions. Keep main `SKILL.md` under **500 lines** (progressive disclosure).
- ✅ **File references**: Relative paths from skill root, one level deep.
- ✅ **Use English**: All descriptions, documentation, and code comments MUST be in English.

## Directory Structure

### Minimum Required
```
skill-name/
└── SKILL.md          # Required: YAML frontmatter + Markdown body
```

### Recommended
```
skill-name/
├── SKILL.md          # Main skill file
├── scripts/          # Executable code (Python, Bash, JS)
├── references/       # Additional documentation
└── assets/           # Static resources (templates, images)
```

For more details on scripts and file length management, see [REFERENCE.md](REFERENCE.md).
