---
name: feature-planning
description: "Gate planning — implementation_plan + task.md TDD table; tests should map to business rules, edge cases, critical path. DoD via verify_planning.sh. Trigger for: implementation plan, task.md, planning, 實作計畫."
license: Proprietary
compatibility: Android DDD flow; requires context_spec and event_storming gates passed.
metadata:
  author: Luke Kao
  version: "3.4"
  pattern: pipeline + generator
  domain: android-ddd
---

# Android DDD Planning (Gate `planning`)

Produces the implementation plan and the per-component TDD tracking table. **DoD is not checked manually**: the **orchestrator** runs **`scripts/verify_planning.sh [feature]`**.

## When to Use This Skill

- After **bdd-specification** (gate `context_spec`).
- Input: `event_storming.md`, `context_spec.md`.
- Output: `implementation_plan.md`, `task.md`.

## How It Works

### 1. Implementation Plan
- **File**: `document/<feature>/implementation_plan.md`.
- **BDD Mapping**: Every plan item MUST reference a BDD ID (e.g., `SC-WEATHER-01`).
- Group by layer (Domain → Data → Use Case → Presentation).
- ViewModels call **only** Use Cases.

### 2. task.md & TDD Table
- **File**: `task.md`.
- **TDD Requirement**: Every BDD ID must include tests for **Happy Path**, **Edge Cases**, and **Error Handling**.
- **Naming**: Map components to primary test classes (e.g. `MyRepoTest`).
- **Gate Trace**: Required section documenting `Current gate`, `PHASE_TOKEN`, and `GRADLE_*_TASK` pins.

## DoD (Automated Check)

The orchestrator runs `scripts/verify_planning.sh [feature]`. It checks:
- **impl_plan_exists**: Required file presence.
- **task_has_table**: Correct TDD table structure.
- **plan_has_bdd_ref**: BDD IDs (SC-*) presence in plan.
- **gradle_pins**: Verifies `GRADLE_DOMAIN_TASK`, `GRADLE_DATA_TASK`, `GRADLE_PRES_TASK` are documented.

## Scripts

- **`scripts/verify_planning.sh`** — Updates `phase_verification.json` (gate `planning`).

## Summary

Feature complete only when `verify_planning.sh` exits 0 and `phases["planning"].status == "passed"`.
