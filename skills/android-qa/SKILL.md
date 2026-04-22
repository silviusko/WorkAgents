---
name: android-qa
description: "Gate qa — test case register (business rule / edge / critical path); Compose UI tests in androidTest + instrumented Gradle run (or manual all-pass). DoD via verify_qa.sh. Trigger for: QA phase, Compose UI test, instrumented, test case register, 測試清冊."
license: Proprietary
compatibility: Android DDD; runs after code_review; before verification (recommended).
metadata:
  author: Luke Kao
  version: "1.8"
  pattern: pipeline + reviewer
  domain: android-ddd
  severity-levels: error, warning, info
---

# Android DDD QA (Gate `qa`)

Final quality audit: Verify behaviors through a Test Case Register and Instrumented UI tests. **DoD is automated**: run **`scripts/verify_qa.sh [feature]`** after **`code_review`**.

## When to Use This Skill

- After code review is complete.
- When producing the **Test Case Register**.
- When running **Instrumented tests** (`androidTest`) or **Compose UI tests**.

**When to load which file**: Use this `SKILL.md` for gate status and script names. Load **[references/TEST_REGISTER_SPEC.md](references/TEST_REGISTER_SPEC.md)** for register formatting. Load **[references/QA_CLOSURE_POLICY.md](references/QA_CLOSURE_POLICY.md)** for `automated` vs `manual` sign-off rules.

## How It Works

### 1. Test Case Register (Catalog)
- **File**: `document/<feature>/test_case_register.md`.
- **Scope**: Must cover **Business Rules**, **Edge Cases**, and **Critical Path**.

For register requirements, see **[references/TEST_REGISTER_SPEC.md](references/TEST_REGISTER_SPEC.md)**.

### 2. Instrumented UI Testing (DoD)
- **Automated Mode** (Default): Runs `connected*AndroidTest`. Requires a device or emulator.
- **Manual Mode**: Skip automated run via `qa_config.json`; requires `MANUAL_QA_ALL_PASSED=1`.

For closure policies and skip markers, see **[references/QA_CLOSURE_POLICY.md](references/QA_CLOSURE_POLICY.md)**.

## DoD (Automated Check)

The orchestrator runs `scripts/verify_qa.sh [feature]`. It checks:
- **register_exists**: Catalog file presence.
- **register_sections**: Presence of Business/Edge/Critical sections.
- **pure_compose**: Mandatory Compose UI tests if configured.
- **instrumented_or_signoff**: Proves tests were executed or manually audited.

## Summary

Gate complete only when `verify_qa.sh` exits 0 and `phase_verification.json` shows status passed. No silent skips allowed.

For templates and detailed checklists, see **[references/REFERENCE.md](references/REFERENCE.md)**.
