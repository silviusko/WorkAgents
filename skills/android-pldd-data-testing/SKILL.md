---
name: android-pldd-data-testing
description: "Data layer tests: RepositoryImpl with MockWebServer/fakes; business rules, edge cases, critical path. Formal verify_data_* only if orchestrator runs them. Trigger for: RepositoryImpl test, Retrofit test, MockWebServer Android."
license: Proprietary
compatibility: Android Clean Architecture Data module; Kotlin, Coroutines, Hilt.
metadata:
  author: Luke Kao
  version: "1.3"
  pattern: tool-wrapper
  domain: android-pldd
---

# Android PLDD — Data Layer Testing

**Alignment**: **Orchestrator Phase 3** (TDD), **after** domain contracts exist. Complements **android-pldd-tdd** for the **Data** layer only.

## When to Use This Skill

- Before marking **RepositoryImpl** (or API client) as done in `task.md` (**Green ☑** when **`verify_data.sh`** is used).
- When implementing **Retrofit/Ktor** + DTO mappers.
- When **pldd-retrospective** or **LESSONS_LEARNED** flagged “Data layer marked Green without tests.”

**When to load which file**: Use this `SKILL.md` for PLDD alignment. Load **[references/PLDD-DATA.md](references/PLDD-DATA.md)** for tables, module placement, and RED/GREEN notes. For shared MockWebServer / Flow / Kover guidance, load **android-data-testing** [references/DATA-TESTING.md](../android-data-testing/references/DATA-TESTING.md).

## How It Works

PLDD-specific minimum bar, scope, module placement, RED/GREEN, traceability: **[references/PLDD-DATA.md](references/PLDD-DATA.md)**. For **TDD_RED_GREEN_REFACTOR_GATES.md** in **pldd-orchestrator**, follow that doc when the project uses PLDD orchestration instead of DDD scripts.

## Enforcement

When the DDD orchestrator runs **`verify_data.sh`**, that script (and **verify_task_md_tdd_sync.sh**) define the gate mechanically. Otherwise, **Data layer is done** when tests pass and meet **android-data-testing** guidance. Hilt: use constructor injection of fakes in tests or a test **@Module**—no human “sign-off” beyond passing CI.
