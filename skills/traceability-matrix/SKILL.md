---
name: traceability-matrix
description: "Verification matrix rules for gate verification. BDD ID → Auto test or Waiver only (no Manual). Enforced by verify_verification_matrix_auto.sh. Trigger for: verification matrix, BDD traceability, SC-EDGE."
license: Proprietary
compatibility: workflow gate verification; works with coverage-verification and verify_verification.sh.
metadata:
  author: Luke Kao
  version: "2.8"
  pattern: pipeline + reviewer
  domain: android-ddd
  severity-levels: error, warning, info
---

# Android DDD Traceability (Gate `verification` — Matrix Rules)

Defines the **verification matrix** format and rules so that the **`verification`** gate DoD (checked by **`scripts/verify_verification.sh`**) can be satisfied. Scenario IDs in the matrix are the executable face of storming-derived behaviors; wording should align with **context_spec** Gherkin.

## When to Use This Skill

- When creating or reviewing **document/<feature>/verification_matrix.md** for the verification gate.
- Together with **coverage-verification** before marking the feature done.

**When to load which file**: Use this `SKILL.md` for matrix column rules and enforcement mapping. When **reviewing** traceability, load **[references/traceability-matrix-checklist.md](references/traceability-matrix-checklist.md)** and report **Summary** → **Findings** (**error** / **warning** / **info**) → **Top 3** actions.

## How It Works

### Matrix columns

Include at least:

| BDD ID | Scenario | Test | Type | Contract |
|--------|----------|------|------|----------|
| SC-001 | … | FooTest#bar | Auto | GetFooUseCase |
| SC-002 | … | BarViewModelTest#… | Auto | … |

- **Type**: **`Auto` | `Waiver` only**. **`Manual` is forbidden** — **`verify_verification.sh`** runs **scripts/verify_verification_matrix_auto.sh**, which fails on any `Manual` type. Replace former “manual QA” with JVM/instrumented tests, MockWebServer, or a **Waiver** row (see below).

### Automation priority

- **SC-EDGE-*** (e.g. 401, network failure): map to **Auto** (RepositoryImpl + MockWebServer, ViewModel + fakes) whenever possible.
- Core journeys: **Auto** via unit or instrumented tests referenced in the **Test** column.

### Critical path ↔ `androidTest` ↔ matrix

- **Critical-path** scenarios (primary user journey / **Then** in Gherkin) should have at least one row whose **Test** column points to an **`androidTest`** anchor (**`Class#method`** or test class) when the team’s **test_case_register.md** maps **Critical path** to instrumented tests — the same **BDD ID** should appear in **verification_matrix** as **Type = Auto** unless a documented **Waiver** (Owner / Expiry / Reason) applies.
- Keep **test_case_register.md** **Mapped test**, **verification_matrix** **Test**, and **task.md** **Component** **bidirectionally traceable** for that scenario (see *Matrix ↔ task.md Component* above).

### Waiver row (when Type = Waiver)

Per BDD ID or in a footnote:

- **Owner**, **Expiry** (date or release), **Reason** (e.g. "Maps SDK needs device").

Without **Owner**, **Expiry**, and **Reason** on the same matrix row (case-insensitive substring match), **verify_verification_matrix_auto.sh** fails the **`verification`** gate.

### task.md alignment

For **task.md** TDD rows: use **`Waiver:`** in **Notes** when a row is exempt from **Done ☑** (same spirit as matrix Waiver). **verify_task_md_tdd_sync.sh** scopes **`domain`**, **`data`**, **`presentation`** (and **`verify_verification.sh`** uses **`presentation`** = all layers): non-waiver rows must have **Done ☑**; legacy **Red/Green/Refactor** columns are not used.
Waiver policy is **bidirectional**: matrix `Type = Waiver` and task `Notes: Waiver:` must both exist for the same BDD/component anchor. One-sided waiver declarations are invalid traceability and must be corrected before gate `verification`.

### Matrix ↔ task.md Component (列名漂移)

- **Test** column and **task.md** **Component** must be **bidirectionally traceable**: a reader should find the same primary automated test anchor from either artifact. Prefer **renaming** the **Component** row (or matrix row label) to match the real test class over leaving a misleading name + **Waiver**.
- **CI**: enable **`MATRIX_VERIFY_TEST_CLASS=1`** on **`verify_verification_matrix_auto.sh`** when the repo is ready so **Auto** rows must reference existing test classes (see **coverage-verification** for “列名漂移” anti-pattern).

### Component row ↔ matrix **Test** (bidirectional)

- **task.md** **Component** should name the **primary class under test** (or the **anchor test class** if production type differs — see **feature-planning**).
- **verification_matrix** **Test** column must reference a test that **actually exercises** that component for the BDD row (class or `Class#method`).
- **CI**: enable **`MATRIX_VERIFY_TEST_CLASS=1`** when you want the script to assert **Auto** rows resolve to a real `*Test.kt` / `*Tests.kt` class — this pairs naturally with aligned Component/Test naming.

### Test naming

- Automated tests should reference the BDD ID in KDoc or method name (e.g. `/** SC-EDGE-002 */`).

### Optional: Test class existence (`MATRIX_VERIFY_TEST_CLASS=1`)

- When **`MATRIX_VERIFY_TEST_CLASS=1`** is set for **`verify_verification_matrix_auto.sh`**, each **Type = Auto** row’s **Test** column (e.g. `FooTest` or `FooTest#bar`) must resolve to a **`class FooTest`** declaration in some **`*Test.kt` / `*Tests.kt`** under the project root. **Waiver** rows are skipped. False positives: use simpler class names or **Waiver** with Owner/Expiry/Reason.

### CI command

- **walkthrough.md** must contain a fenced code block with `./gradlew` (enforced by **scripts/verify_walkthrough_auto.sh**). The command must execute the tests referenced by **Auto** rows (typically `./gradlew test` or a documented variant). For **layer-pinned** runs, document **`GRADLE_DOMAIN_TASK` / `GRADLE_DATA_TASK` / `GRADLE_PRES_TASK`** (see **workflow-orchestrator**).

## Enforcement (no human checklist)

| Rule | Script / gate |
|------|----------------|
| No `Manual` in matrix Type column | `verify_verification_matrix_auto.sh` → **`verify_verification.sh`** |
| Waiver rows include Owner, Expiry, Reason | `verify_verification_matrix_auto.sh` |
| Auto row Test class exists under project (optional) | `MATRIX_VERIFY_TEST_CLASS=1` + `verify_verification_matrix_auto.sh` |
| Walkthrough is CI-oriented, no human QA phrases | `verify_walkthrough_auto.sh` → **`verify_verification.sh`** |
| task.md Done sync | `verify_task_md_tdd_sync.sh` (**`domain`**, **`data`**, **`presentation`**; **`verify_verification.sh`** uses **`presentation`** scope = all layers) |

## Contract (Input / Output / Evidence)

### Input
- Feature slug.
- Verification matrix and walkthrough draft.

### Output
- Matrix rows compliant with `Auto`/`Waiver` policy and waiver tokens.
- Walkthrough aligned to executable CI command profile.

### Evidence
- `verify_verification_matrix_auto.sh` passes for the feature matrix.
- `verify_walkthrough_auto.sh` passes for walkthrough policy.
- In full flow, `verify_verification.sh` includes these checks and gate `verification` becomes `passed`.
