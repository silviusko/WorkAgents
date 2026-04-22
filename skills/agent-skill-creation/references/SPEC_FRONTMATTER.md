# Agent Skill Creation — SKILL.md Format

Detailed rules for YAML frontmatter and discovery metadata.

## YAML Frontmatter Rules

Every `SKILL.md` MUST start with a YAML frontmatter block:

```yaml
---
name: skill-name
description: A description of what this skill does and when to use it.
license: Proprietary
compatibility: Requirements and environment details.
metadata:
  author: Luke Kao
  version: "1.0"
  pattern: tool-wrapper
---
```

### Required Fields

| Field | Constraints |
|-------|-------------|
| **name** | 1–64 chars. Lowercase, numbers, hyphens only. No leading/trailing hyphen. No consecutive hyphens. |
| **description** | 1–1024 chars. Non-empty. Optimized for agent discovery. |

### Optional Fields

- **license**: Reference to license name or file.
- **compatibility**: Max 500 chars (environment requirements).
- **metadata**: Arbitrary key-value mapping. **Recommended**: include `metadata.pattern` (tool-wrapper, generator, reviewer, inversion, pipeline).
- **allowed-tools**: Space-delimited list of pre-approved tools.

## Description Best Practices

- **Triggering**: The description drives when the agent activates this skill.
- **discovery keywords**: Include specific contexts and user intents.
- **discovery phrases**: "Use when...", "Apply if user mentions...", "Applies even if...".
- **Language**: English only (descriptions are indexed and searched).

For examples of good vs. poor descriptions, see [EXAMPLES.md](EXAMPLES.md).
