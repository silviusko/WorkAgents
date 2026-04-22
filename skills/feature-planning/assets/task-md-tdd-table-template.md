# task.md — TDD table fragment (planning gate)

> Merge into project `task.md`. Add **`## Gate trace`** per **feature-planning**.

## TDD tracking

| Component | BDD ID(s) | Happy Path | Edge Case | Error Handling | Done | Notes |
|-----------|-----------|------------|-----------|----------------|------|-------|
| … | SC-… | ☐ | ☐ | ☐ | ☐ | `Tests: …Test`; … |

## Gate trace

- **Current gate**: …
- **Gradle pins**: `GRADLE_DOMAIN_TASK=…` `GRADLE_DATA_TASK=…` `GRADLE_PRES_TASK=…`
- **PHASE_TOKEN** (if STRICT): …
- **Kover / coverage** (if applicable): `KOVER_EXCLUDE_PACKAGE_PREFIXES`；`KOVER_MIN_LINE` / `KOVER_MIN_BRANCH`（預設 **≥80**）；`GRADLE_KOVER_TASK`；根 **`build.gradle.kts`** 之 **`kover` excludes**（Hilt／Room 產生檔）；`scripts/coverage_supplement_tests.sh`（verify 門檻第二次嘗試前補跑）。
