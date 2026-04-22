# Orchestrator Phase 2: Execution (Gates 5–7)

This document contains the implementation rules for **Gates 5 to 7** of the Android DDD Orchestrator.

## Layer Gates & Tasks

| Step | Name | Role | Verification script | Default Gradle task env |
|------|------|------|---------------------|-------------------------|
| 5 | Domain layer | `implementer` -> `unit-test-reviewer` | `verify_domain.sh [feature]` | `GRADLE_DOMAIN_TASK` |
| 6 | Data layer | `implementer` -> `unit-test-reviewer` | `verify_data.sh [feature]` | `GRADLE_DATA_TASK` |
| 7 | Presentation layer | `implementer` -> `unit-test-reviewer` | `verify_presentation.sh [feature]` | `GRADLE_PRES_TASK` |

## Execution Policies
1. **Gate Sequence**: You must implement `domain` → `data` → `presentation` in that strict order. Do not skip or weave them together.
2. **Done Criteria**: Advance to the next row **only** when the current layer’s `verify_<layer>.sh` exits **0**, `phase_verification.json` shows that gate **passed**, and `task.md` TDD rows for that layer are **Done ☑** (or valid `Waiver:`).
3. **Early Verification**: The Orchestrator MUST run the corresponding verification script (e.g., `verify_domain.sh`) IMMEDIATELY after a sub-agent completes its sprint. Do not wait for the next sub-task to begin.
4. **Commit per Gate**: After each layer gate is successfully verified, you MUST stop and execute a `git commit` before proceeding to the next layer or major sub-task.
5. **Tests Required**: Unit tests for the current layer must pass during its Gate. Do not defer tests to Gate 10. Follow the `UNIT-TEST-SKILL-MAP.md`.
6. **Agent Profile**: The `android-ddd-layer-implementer` agent operates here. It must work in **Hard Sprints** (one `task.md` row per git commit).
5. **Mono-module Android (`:app` only)**: In `task.md` → `## Gate trace`, document and pin all three layers, e.g., `export GRADLE_DOMAIN_TASK=:app:testDebugUnitTest`.
