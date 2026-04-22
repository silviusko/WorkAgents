---
name: agent-skill-creation
description: "Standards and validation for Agent Skills (create, update, compliance). Use when editing SKILL.md or checking spec compliance. Trigger for: update skill, modify skill, skill compliance, skill validation, create skill, refactor skill, SKILL.md, skill structure, progressive disclosure."
license: Proprietary
compatibility: Requires understanding of Agent Skills specification. Designed for agent skill management.
metadata:
  author: Luke Kao
  version: "1.5"
  pattern: tool-wrapper
---

# Agent Skill Creation & Compliance Guide

This guide aligns with the [Agent Skills Specification](https://agentskills.io/specification). All skills under your **skill root** (e.g. `~/.agents/skills/`, `~/.gemini/skills/`, or `~/.cursor/skills/` when symlinked) MUST comply with that specification.

> **Trigger rule**: When **updating, modifying, or changing any skill** (including other skills in the same skill root), **apply this skill** to validate compliance. Run the validation checklist and fix gaps before finishing.

## When to Use This Skill

**Always apply (no exception) when:**
- The task **updates, modifies, or changes** any skill — e.g. "update unit-test-writing-standards", "modify skill X", "change SKILL.md", "update skill"
- You are editing any file under the skill root (e.g. `~/.agents/skills/<skill-name>/` or `~/.gemini/skills/<skill-name>/`) (SKILL.md, references, etc.)
- The output changes an existing skill's content or structure
- User asks to **check** or **review** whether a skill **complies** with agent-skill-creation / skill standards

**Also use when:**
- User asks to **create a new skill** or **create SKILL.md**
- User asks about **skill structure**, **skill format**, or **skill organization**
- User mentions **Agent Skills**, **skill creation**, or **SKILL.md file**
- User needs to **refactor existing skills** or **organize skill content**
- User asks about **progressive disclosure**, **file length management**, or **skill validation**
- User wants to understand **skill directories** (`scripts/`, `references/`, `assets/`)
- User needs **validation** or **quality checks** for skills

**Rule of thumb**: If the task touches any skill under your skill root, load this skill and run compliance checks.

**When to load which file (this skill)**: Use the main `SKILL.md` for checklists, frontmatter rules, and quick reference. Load [references/REFERENCE.md](references/REFERENCE.md) for workflows, directory layout, **design-pattern vocabulary**, pattern-selection and architecture diagrams. Load [references/EXAMPLES.md](references/EXAMPLES.md) for extended examples. Load [references/SPEC_STRUCTURE.md](references/SPEC_STRUCTURE.md) for directory and structure rules. Load [references/SPEC_FRONTMATTER.md](references/SPEC_FRONTMATTER.md) for YAML rules. Load [references/CHECKLISTS.md](references/CHECKLISTS.md) for validation.



## How It Works

### When Updating an Existing Skill

1. **Load** this skill when the task updates or modifies any skill.
2. **Run** the validation script: `bash <skill-root>/agent-skill-creation/scripts/validate_skill.sh <skill-directory>`.
3. **Check** the skill against the **[references/CHECKLISTS.md](references/CHECKLISTS.md)**.
4. **Fix** any gaps (e.g. add "How It Works", link to references/, add trigger keywords to description).

### When Creating a New Skill

Follow these steps:

#### Step 1: Plan Your Skill
1. Identify the skill's purpose and scope.
2. Determine what content belongs in main file vs references (Progressive Disclosure).
3. Plan directory structure (scripts, references, assets).

#### Step 2: Create Skill Structure
1. Create skill directory with name matching skill name.
2. Create `SKILL.md` with YAML frontmatter.
3. Write main content following [references/SPEC_STRUCTURE.md](references/SPEC_STRUCTURE.md).

#### Step 3: Validate & Deploy
1. Run `bash scripts/validate_skill.sh <skill-directory>`.
2. Ensure the skill is correctly linked to the target agent/tool paths.

## Examples

### Example 1: Creating a Simple Skill
**Input**: "Create a skill for PDF processing"
**Output**: [references/EXAMPLES.md#example-1](references/EXAMPLES.md)

### Example 2: Refactoring Long Skill
**Input**: "My skill is 600 lines, how to optimize it?"
**Output**: Move detailed content to `references/` and link from `SKILL.md`. See [references/EXAMPLES.md#refactoring](references/EXAMPLES.md).

## Core Principles & Format

All skills MUST comply with the [Agent Skills Specification](https://agentskills.io/specification).

- **Structure**: A directory with `SKILL.md` + optional `scripts/`, `references/`, `assets/`.
- **Frontmatter**: Required YAML `name` and `description` fields.
- **Progressive Disclosure**: Keep instructions focused; move details to `references/`.
- **English Only**: Mandatory for all descriptions, documentation, and logic.

For detailed structure and format rules, see:
- [references/SPEC_STRUCTURE.md](references/SPEC_STRUCTURE.md) — Directory layout and core principles.
- [references/SPEC_FRONTMATTER.md](references/SPEC_FRONTMATTER.md) — YAML rules and description discovery.

## Design Patterns & Content

- **Metadata Pattern**: Classify each skill as `tool-wrapper`, `generator`, `reviewer`, `inversion`, or `pipeline`.
- **Length**: Target < 500 lines for the main file.
- **Scripts**: Design for non-interactive agentic use with `--help` and structured output.

For patterns, architecture diagrams (Mermaid), and organization strategies, see:
- [references/REFERENCE.md](references/REFERENCE.md) — Patterns, architecture, and advanced workflows.
- [references/EXAMPLES.md](references/EXAMPLES.md) — Detailed refactoring and creation examples.

## Validation & Compliance

**Always validate** when updating or creating a skill:
1.  Run `bash scripts/validate_skill.sh <path-to-skill>`.
2.  Check compliance against the **[references/CHECKLISTS.md](references/CHECKLISTS.md)**.
3.  Fix all ❌ errors before finishing.

For troubleshooting and external resources, see:
- [references/CHECKLISTS.md](references/CHECKLISTS.md) — Full validation and quality checklists.
- [references/RESOURCES.md](references/RESOURCES.md) — Official spec/guides and internal tools.
- [references/REVIEW-OFFICIAL-DOCS.md](references/REVIEW-OFFICIAL-DOCS.md) — Latest spec changes and diffs.

## Summary

Creating effective Agent Skills requires following the specification, implementing progressive disclosure, and using the English language exclusively. Focus on clear triggers and automated validation loops.

For the full detailed manual, see [references/REFERENCE.md](references/REFERENCE.md).