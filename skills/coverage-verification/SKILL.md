---
name: coverage-verification
description: "Gate verification — matrix, walkthrough, coverage, tests twice. DoD via scripts/verify_verification.sh. Trigger for: verification, coverage, walkthrough, 驗證."
license: Proprietary
compatibility: Android DDD flow; use with traceability-matrix for matrix columns.
metadata:
  author: Luke Kao
  version: "3.6"
  pattern: pipeline + reviewer
  domain: android-ddd
  severity-levels: error, warning, info
---

# Android DDD Verification (Gate `verification`)

Final gate: prove behaviors with tests and documentation. **DoD is not checked manually**: the **orchestrator** runs **`scripts/verify_verification.sh [feature]`**. Results go to `document/<feature>/phase_verification.json`.

## When to Use This Skill

- Last step in the DDD flow, after implementation is complete.
- When the user asks for verification, coverage, or walkthrough.

**When to load which file**: Use this `SKILL.md` for gate status and script names. Load **[references/verification-checklist.md](references/verification-checklist.md)** for reviewing readiness. Load **[references/KOVER_POLICY.md](references/KOVER_POLICY.md)** for coverage rules. Load **[references/VERIFICATION_DOCS.md](references/VERIFICATION_DOCS.md)** for matrix/walkthrough specs.

## How It Works

### 1. Automated Verification (DoD)

The orchestrator runs `scripts/verify_verification.sh [feature]`. It checks:
- **tests_twice**: Reproducible test results.
- **matrix_auto**: Valid `verification_matrix.md` (No Manual, valid Waivers).
- **walkthrough_auto**: Valid `walkthrough.md` (CI command block, no human QA).
- **coverage_threshold**: Meets 80% Kover threshold (unless waived via ADR).
- **task_md_tdd_sync**: `task.md` rows marked as Done ☑.

### 2. Coverage & Thresholds

- **Default**: line/branch ≥ 80%.
- **Exclusions**: Use `KOVER_EXCLUDE_PACKAGE_PREFIXES` in `walkthrough.md`.
- **Skip**: Emergency only; requires ADR + Owner/Expiry/Reason.

For configuration and multi-module rules, see **[references/KOVER_POLICY.md](references/KOVER_POLICY.md)**.

### 3. Documentation Requirements

- **Matrix**: BDD-to-Test mapping (`Auto` or `Waiver`).
- **Walkthrough**: Machine-oriented log with `./gradlew` execution proof.

For document format specs, see **[references/VERIFICATION_DOCS.md](references/VERIFICATION_DOCS.md)**.

## Scripts

- **`scripts/verify_verification.sh`** — Aggregates all checks.
- **`scripts/verify_kover_threshold.sh`** — Validates coverage vs threshold.
- **`scripts/verify_verification_matrix_auto.sh`** — Validates matrix policy.
- **`scripts/verify_walkthrough_auto.sh`** — Validates walkthrough machine profile.

## Summary

Advancement requires exit code **0** from the orchestrator and `status == "passed"` in `phase_verification.json`. Silent bypasses are forbidden.

For checklists and detailed troubleshooting, see **[references/REFERENCE.md](references/REFERENCE.md)**.
