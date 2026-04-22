---
name: android-data-testing
description: "Data layer tests for Android DDD: RepositoryImpl, MockWebServer/fakes; business rules, edge cases, critical path. Layer gate: verify_data.sh. Trigger for: RepositoryImpl test, MockWebServer, Retrofit test."
license: Proprietary
compatibility: Workflow Orchestrator gate 6 (Data); use with android-layer-implementation and verify_data.sh.
metadata:
  author: Luke Kao
  version: "1.9"
  pattern: tool-wrapper
  domain: android-ddd
---

# Android DDD Data Layer Testing

Defines how to test the **Data layer** (RepositoryImpl, DTO mappers). Tests should prove **business rules**, **edge cases** (transport, mapping, errors), and **critical path** behavior. When CI runs **`verify_data.sh`**, DoD includes **`scripts/verify_data.sh`** exit **0** plus **`verify_task_md_tdd_sync.sh`** (scope **`data`**) when embedded.

## When to Use This Skill

- When implementing or testing **RepositoryImpl** (or API client) for **orchestrator gate 6 (Data layer)** — i.e. before **`verify_data.sh`** passes (and after **`domain`** gate is passed when using formal gates).
- When implementing or testing the Data layer with Retrofit/Ktor or similar (with or without formal **`verify_data.sh`**).
- **Presentation (gate 7)** tests are **not** the primary scope of this skill; use **android-layer-implementation** / **TDD-GATES.md** for ViewModel/UI logic.

**Alignment with Hilt**: Production code should still **bind** `*RepositoryImpl` through **Hilt modules** (see **android-layer-implementation**). Data-layer **unit tests** may construct impls directly with test doubles; that does not replace app-module DI.

**MockK vs Robolectric**: **JVM `src/test`** for Data layer should use **MockK-first** for **collaborators** (DAO interfaces, `DataStore`, `Context`/`AssetManager` surfaces, `Api` / ports) and **MockWebServer** for **HTTP contract** (Retrofit, status codes, DTO JSON). **Robolectric** is **not** the default — use only when MockK cannot substitute a dependency and the gap is recorded (**task.md** / ADR). See **mockk-testing** and **unit-test-writing-standards**.

**When to load which file**: Keep this `SKILL.md` for trigger and DoD summary. Load **[references/DATA-TESTING.md](references/DATA-TESTING.md)** when writing, reviewing, or debugging **RepositoryImpl** / API tests (MockWebServer, DTO vs coverage, Flow `.catch`, RED/GREEN notes). Cross-skill map: **[UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md)**.

## How It Works

Minimum bar, mapper scope, Kover DTO policy, Flow transparency, task.md **Done** notes, and traceability: **[references/DATA-TESTING.md](references/DATA-TESTING.md)**.

## Enforcement

- **Without formal gates**: Ship when Data-layer tests pass and meet the minimum bar in **[references/DATA-TESTING.md](references/DATA-TESTING.md)**.
- **With formal gates**: Data layer gate is **`scripts/verify_data.sh`** exit **0** (requires **`domain`** gate passed) plus **verify_task_md_tdd_sync** when embedded.

## Contract (Input / Output / Evidence)

### Input
- Feature slug.
- Data-layer target (RepositoryImpl/API contract) and linked business rules.

### Output
- Data-layer test suite that covers business rules, edge cases, and critical path.

### Evidence
- Data tests pass in the pinned Gradle task.
- In orchestrator flow, `verify_data.sh <feature>` exits `0`.
- `document/<feature>/phase_verification.json` shows `phases["data"].status == "passed"` when formal gates are used.
