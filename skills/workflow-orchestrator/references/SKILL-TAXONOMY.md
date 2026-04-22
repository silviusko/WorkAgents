# Test-related skills — naming and normalization

This document records **how test-related skills are named** in this bundle and **whether to rename** them for Android DDD.

## Decision: keep existing skill `name` and directory (no mass rename)

- **Skill identity** is the **`name:`** field in `SKILL.md` and the **directory name** under the skill root; they must match (**agent-skill-creation**).
- Renaming (e.g. `coroutine-testing` → `android-ddd-coroutine-testing`) would **break** existing installs, symlinks, CI paths, and muscle-memory triggers in descriptions.
- **Normalization** is therefore **taxonomic and documentary**: same names, clear rules for when each skill applies in the DDD pipeline.

## Two families (orthogonal)

| Family | Pattern (examples) | Role |
|--------|-------------------|------|
| **DDD-bound** | `android-ddd-*` | Tied to **orchestrator gates**, `document/<feature>/`, and `verify_*.sh` (e.g. **android-data-testing**, **android-layer-implementation**). |
| **Cross-cutting test techniques** | `*-testing`, `test-*`, `mockk-testing`, `coroutine-testing`, `coverage-*` | **Stack-agnostic** Kotlin/JVM testing skills; **gate placement** comes from **[UNIT-TEST-SKILL-MAP.md](UNIT-TEST-SKILL-MAP.md)**, not from the skill name prefix. |

## Why some skills are not prefixed `android-ddd-`

- **coroutine-testing**, **mockk-testing**: Useful on **any** Kotlin backend or library, not only Android DDD.
- **test-coverage**, **coverage-improvement-strategy**: Kover-focused but **gate 10** in DDD is only one use case.
- **test-data-builder-pattern**, **unit-test-writing-standards**: Universal patterns; DDD alignment is an **optional overlay** section in each skill.

Prefixing everything with `android-ddd-` would **falsely imply** Android-only or gate-only scope.

## Canonical map (single source of truth)

For **which skill to load at which gate**, use **[UNIT-TEST-SKILL-MAP.md](UNIT-TEST-SKILL-MAP.md)** — not the skill name alone.

## Optional future aliases (if ever needed)

If a host supports **aliases** without renaming directories, you could map e.g. `android-ddd-unit-coroutines` → `coroutine-testing` **locally**; this repo keeps **one directory per skill** as the source of truth.
