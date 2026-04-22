---
name: android-layer-implementation
description: "Android DDD implementation: layer gates domain → data → presentation (verify_domain/data/presentation.sh); tests prove business rules, edge cases, critical path. Trigger for: implementation, 實作, Clean Architecture."
license: Proprietary
compatibility: Android DDD flow; requires task.md and implementation_plan from gate planning. Data layer: android-data-testing.
metadata:
  author: Luke Kao
  version: "5.1"
  pattern: pipeline + tool-wrapper
---

# Android DDD Implementation (layer gates)

Implements features in **layer order**: Domain → Data → Presentation. **Automated gates** (when CI runs scripts): **`verify_domain.sh`** → **`verify_data.sh`** → **`verify_presentation.sh`** — each requires **tests PASS** for that layer (no separate RED/GREEN). **`task.md`**: **Done ☑** = component done for the layer gate (or **`Waiver:`**); see **verify_task_md_tdd_sync.sh**.

## When to Use This Skill

- After **feature-planning** (gate `planning`).
- When the user asks for implementation or layer-by-layer delivery.

**When to load which file**: Use this `SKILL.md` for the script index. Load **[references/TDD-GATES.md](references/TDD-GATES.md)** for layer gates, Clean Architecture, Hilt, and `SavedStateHandle`. For Data-layer tactics (MockWebServer, Flow `.catch`), load **android-data-testing** `references/DATA-TESTING.md`.

## How It Works

- **Agent default**: Co-develop tests and implementation; run Gradle until layer tests **pass**.
- **With scripts**: Run **`verify_<layer>.sh [feature]`** from project root; **`verify_data.sh`** requires **`domain`** passed in **`document/<feature>/phase_verification.json`**; **`verify_presentation.sh`** requires **`data`** passed.

### Layer completion (TDD without RED/GREEN gates)

There is **no** separate RED/GREEN script pair — but **each layer gate is still TDD-complete**:

- For **every** new or changed testable component in scope for that layer (rows in **`task.md`** / **`implementation_plan.md`** tied to the current feature), ship **tests in the same change-set** — new **`*Test.kt`** or meaningful extensions to an existing test class — before advancing.
- **`verify_domain.sh` / `verify_data.sh` / `verify_presentation.sh`** must run the pinned Gradle task and exit **0** (all tests **PASS**) before the next gate. **Do not** merge production-only changes for a layer and defer tests to a later layer or to gate `verification` only.
- **`task.md`**: **`Done ☑`** (or **`Waiver:`** in Notes) per **verify_task_md_tdd_sync.sh**. **`Waiver`** is **not** for “this layer has no tests” — only for a **named** boundary with **Owner/Expiry/Reason**-style justification in Notes. “Whole layer untested” is **not** waivable.
- **Optional repo hardening**: A project may add scripts that assert `*Test.kt` exists for each `task.md` component — not required by the default upstream scripts.

## Scripts

Each script updates `document/<feature>/phase_verification.json` for **one gate id** (`domain`, `data`, or `presentation`). Run from **project root** (or pass `project_root` as second argument). Non-interactive; **--help** prints usage.

**Layer Gradle resolution** (see **`scripts/lib_resolve_gradle_tasks.sh`**): if `GRADLE_DOMAIN_TASK` / `GRADLE_DATA_TASK` / `GRADLE_PRES_TASK` is **unset**, scripts try **`:core:domain:test`** / **`:core:data:testDebugUnitTest`** / whole-project **`test`** (presentation default) via `./gradlew <task> --dry-run`; on failure they **fallback** to **`test`** and record **`gradle_task_resolution`** in JSON. **`verify_presentation.sh`**: if scoped **`--tests`** are used (from **`layer_test_scope_*.json`** / **`red_test_scope_*.json`**) and the resolved task is bare **`test`**, the script **fails fast** — set **`GRADLE_PRES_TASK`**.

| Script | Gate id | Purpose |
|--------|---------|---------|
| **verify_domain.sh** | domain | Domain tests PASS; placeholder ban; **`verify_task_md_tdd_sync.sh` … domain** |
| **verify_data.sh** | data | Data tests PASS; requires **domain** gate passed |
| **verify_presentation.sh** | presentation | Presentation tests PASS; requires **data** gate passed |
| **lib_layer_test_scope.sh** | (lib) | Optional **`--tests`** patterns from **`document/<feature>/layer_test_scope.json`**. |
| **verify_red_placeholder_ban.sh** | (meta) | Scans test sources for banned synthetic placeholder patterns. |
| **verify_script_contract.sh** | (meta) | Ensures **`verify_domain/data/presentation.sh`** do not use `\|\| true` after **`./gradlew`**. |

**Mono-module — domain tests & placeholder ban**: **`lib_layer_test_scope.sh`** and some domain heuristics assume paths like **`core/domain/src/test`**. When the project is **`:app` only**, domain unit tests live under **`app/src/test`** and may **not** be covered by those directory-scoped scans—rely on **`verify_red_placeholder_ban.sh`** over your real test roots, **`verify_code_review.sh`**, or repo **`scripts/`** for placeholder coverage; always pin **`GRADLE_DOMAIN_TASK`** in **`task.md` → Gate trace** so **`verify_domain.sh`** runs the correct task.

- **verify_task_md_tdd_sync.sh** — Scopes: **`domain`**, **`data`**, **`presentation`** (Done ☑ per layer scope; **`Waiver:`** skips). Used by layer scripts and **`verify_verification.sh`** (presentation scope).

- **Usage**: `verify_<layer>.sh <feature> [project_root]`
- **Env — Gradle**: `GRADLE_DOMAIN_TASK`, `GRADLE_DATA_TASK`, `GRADLE_PRES_TASK` override auto-resolution.
- **Env — strict token** (optional): `STRICT_PHASE_TOKEN=1` and `EXPECTED_PHASE_TOKEN=<unique>` require that substring in **`task.md`** when supported.
- **Output**: One-line JSON to stdout with **`gate`** field; exit 0 if DoD passed, 1 otherwise.

## Enforcement

Gate script exit **0** and `phases[<gate_id>].status == "passed"` when orchestrator/CI enforces JSON. **`task.md`** sync is embedded via **verify_task_md_tdd_sync.sh** when those scripts run.

## Contract (Input / Output / Evidence)

### Input
- Feature slug and current target layer (`domain`, `data`, or `presentation`).
- Relevant rows in `task.md` TDD table and required Gradle task pin.

### Output
- Production code plus tests for the active layer.
- Layer gate artifact updates required by the verifier flow.

### Evidence
- The corresponding layer verifier exits `0` (`verify_domain.sh`, `verify_data.sh`, or `verify_presentation.sh`).
- `document/<feature>/phase_verification.json` shows the current layer gate as `passed`.
- In-scope `task.md` rows are Done or contain valid `Waiver:`.
