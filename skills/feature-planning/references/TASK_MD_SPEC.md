# Feature Planning — task.md & Gate Trace Specification

Standards for creating and managing the `task.md` artifact.

## File Location
`task.md` (root or `document/`)

## TDD Table Rules

| Component | BDD ID(s) | Done | Notes |
|-----------|-----------|------|-------|
| RepositoryImpl | SC-01 | [x] | 主測試類: MyRepoTest |

- **Naming**: Use the primary test class name (e.g. `MyRepoTest`) as the Component or in Notes.
- **Traceability**: Link to `verification_matrix.md` row types.
- **Waivers**: Rows with `Waiver:` in Notes must remain `Done ☐` (checked by scripts).

## Gate Trace Requirements

Every `task.md` must have a `## Gate trace` section with:

1.  **Current Gate**: e.g. `domain`, `data`, `presentation`.
2.  **PHASE_TOKEN**: e.g. `PHASE_TOKEN=GATE_DOMAIN_GREEN_OK_YYYYMMDD`.
3.  **Gradle Pins (REQUIRED)**:
    - `GRADLE_DOMAIN_TASK`: e.g. `:core:domain:test`
    - `GRADLE_DATA_TASK`: e.g. `:core:data:testDebugUnitTest`
    - `GRADLE_PRES_TASK`: e.g. `:feature:weather:testDebugUnitTest`
    - **Mono-module Android**: Pin all three to `:app:testDebugUnitTest`.

## Verification Scripts

- **`verify_planning.sh`**: Validates `implementation_plan.md` and `task.md` table/trace.
- **`verify_task_md_tdd_sync.sh`**: Enforces that all rows in the current layer are marked as Done.
