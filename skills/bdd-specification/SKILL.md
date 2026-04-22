---
name: bdd-specification
description: "Gate context_spec — Pattern Language, BDD (Gherkin), DBC. Produces document/<feature>/context_spec.md. DoD via scripts/verify_context_spec.sh. Trigger for: context spec, BDD, Gherkin, DBC, specification, 規格."
license: Proprietary
compatibility: Android DDD flow; requires document/<feature>/event_storming.md (gate event_storming).
metadata:
  author: Luke Kao
  version: "2.4"
  pattern: pipeline + generator
  domain: android-ddd
---

# Android DDD Specification (Gate `context_spec`)

Produces the context specification: Pattern Language, BDD scenarios (Gherkin), and Design by Contract. **DoD is not checked manually**: the **orchestrator** runs **`scripts/verify_context_spec.sh [feature]`**; results go to `document/<feature>/phase_verification.json` under **`phases.context_spec`**.

## When to Use This Skill

- After **event-storming** (gate `event_storming`).
- Input: `document/<feature>/event_storming.md`. Output feeds **feature-planning**.

**When to load which file**: Use this `SKILL.md` for Pattern Language, BDD, and DBC rules. Seed **`document/<feature>/context_spec.md`** from **[assets/context-spec-template.md](assets/context-spec-template.md)** and keep every template section present or explicitly waived.

## How It Works

### 1. Pattern Language

- Architecture (e.g. Clean Architecture + MVVM/MVI), tech stack, JVM target.
- Bounded contexts → feature modules or packages.
- **Clean Architecture (strict)**: **ViewModels** depend only on **Use Case** ports (domain); they **do not** depend on **Repository** interfaces or **RepositoryImpl** in production code. All repository access from presentation goes **through** Use Cases.
- **Dependency injection**: **Repository implementations** are bound and injected with **Hilt** (`@Module` / `@Binds` or `@Provides` to the domain repository interface). Document any feature-level `@InstallIn` scope if not singleton.
- Rule: multi-step or multi-repository flows are owned by **Use Cases**, not ViewModels. Deviations require an **ADR** (not a casual exception in prose).

### 2. BDD (Gherkin)

- For each behavior, write full Gherkin (Given/When/Then) with a **stable scenario ID** (e.g. SC-001).
- Use **ubiquitous language** from Event Storming (same terms for commands/events).
- Derive When/Then from policies and read models.

### 3. Design by Contract (DBC)

- For every public **UseCase** and **Repository** in scope: preconditions (`require`), postconditions, invariants (`check`).
- Contract table in the spec: Component | Preconditions | Postconditions | Invariants | Linked BDD IDs.

### 4. Determinism

- Note how time, randomness, and I/O are made testable (e.g. injectable Clock, fakes).

### 5. First launch / cold start / bulk local I/O (e.g. assets → DB)

- When the machine performs **heavy local I/O** on first run (seed DB from **assets**, migration, bulk import), the spec must state **user-observable** phenomena: blocking vs **background** work, **loading** state, **idempotency** (re-run safe), and **failure** behavior (retry, empty state, error surface).
- **Testability**: tie to measurable outcomes where possible (e.g. row counts, “import completed” flag, duplicate key handling). If not yet automatable, document a **Waiver** row in **verification_matrix** with Owner / Expiry / Reason (see **traceability-matrix**).

### 6. Calendar / time-zone boundaries (forecast aggregation, “daily” views)

- If behaviors **group by calendar day** (e.g. 3-hour forecast → daily), the spec must state which **calendar** applies: e.g. **`ZoneId.systemDefault()`**, fixed **`UTC`**, or user-selected zone — and align with domain tests (`Instant.parse` anchors).
- Enforced only when **`VERIFY_CONTEXT_SPEC_TIME=1`** on **`verify_context_spec.sh`** (optional); the script then requires **ZoneId** / **calendar day** / **LocalDate** / **曆日** wording when time-grouping keywords appear.

### Deliverable

- **File**: `document/<feature>/context_spec.md`.
- **Content**: Pattern Language section; full Gherkin per scenario with IDs; contract subsection or table per UseCase/Repository; determinism notes; **first launch / bulk local I/O** (§5) when applicable; calendar/time-zone rules when aggregating by day (§6); consensus or open questions.

### DoD (automated)

The orchestrator runs **`scripts/verify_context_spec.sh [feature]`**. The script checks (no manual checklist):

- **file_exists**: `document/<feature>/context_spec.md` exists.
- **pattern_language**: Pattern Language / Tech Stack / Architecture section present.
- **gherkin**: Given/When/Then and scenario IDs present.
- **contract_table**: Precondition/Postcondition/Contract content present.
- **use_case_ownership**: Use Case and orchestration/multi-repo described.
- **calendar_time_contract** (optional): if **`VERIFY_CONTEXT_SPEC_TIME=1`**, time-grouping keywords require explicit **ZoneId** / calendar-day language (see §6 above).

Results written to `document/<feature>/phase_verification.json` under **`phases["context_spec"]`**. Advance only when status passed.

## Scripts

- **`scripts/verify_context_spec.sh`** — Updates `document/<feature>/phase_verification.json` (gate `context_spec`).
  - **Usage**: `verify_context_spec.sh <feature> [project_root]`
  - **Output**: One-line JSON to stdout (`gate` field). Exit 0 if passed, 1 otherwise. **--help** for usage.

## Enforcement

Completion is **only** `verify_context_spec.sh <feature>` exit **0** and `phases["context_spec"].status == "passed"`. Script validates file content heuristics; no human checklist.

## Contract (Input / Output / Evidence)

### Input
- Feature slug.
- Event-storming outcomes and target business scenarios.

### Output
- `document/<feature>/context_spec.md` with Pattern Language, BDD, and DBC contract details.

### Evidence
- `verify_context_spec.sh <feature>` exits `0`.
- `document/<feature>/phase_verification.json` shows `phases["context_spec"].status == "passed"`.
