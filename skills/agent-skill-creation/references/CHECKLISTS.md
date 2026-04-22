# Agent Skill Creation — Checklists

Comprehensive checklists for validating skill compliance and quality.

## Validation Checklist (Compliance)

- [ ] **name**: 1–64 chars, lowercase/numbers/hyphens only, matches parent directory.
- [ ] **description**: 1–1024 chars, non-empty, contains trigger keywords.
- [ ] **compatibility**: Max 500 chars (if present).
- [ ] **Directory**: Contains `SKILL.md`; optional `scripts/`, `references/`, `assets/` follow spec.
- [ ] **Length**: Main `SKILL.md` under 500 lines.
- [ ] **References**: one level deep relative paths.
- [ ] **English**: ALL content (descriptions, rules, comments) is in English.

## Quality Checklist (Design)

- [ ] **When to Use**: Clear activation triggers included.
- [ ] **How It Works**: High-level workflow explained.
- [ ] **Examples**: At least 2 realistic cases with Input/Output.
- [ ] **Progressive Disclosure**: Detailed sections moved to `references/`.
- [ ] **Pattern**: `metadata.pattern` matches one of the 5 standard types.
- [ ] **Scripts**: Executable, non-interactive, includes `--help`.
- [ ] **Tooling**: Pass `bash validate_skill.sh <skill-folder>`.

For pattern definitions and troubleshooting, see [REFERENCE.md](REFERENCE.md).
