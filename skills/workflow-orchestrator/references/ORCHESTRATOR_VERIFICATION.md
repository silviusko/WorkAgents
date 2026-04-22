# Orchestrator Phase 3: Verification (Gates 8–10)

This document contains the final review and verification rules for **Gates 8 to 10** of the Android DDD Orchestrator.

## Final Gates

| Step | Name | Role | Verification script |
|------|------|------|---------------------|
| 8 | Code review | `android-code-reviewer` | `verify_code_review.sh [feature]` |
| 9 | QA | `android-qa-runner` | `verify_qa.sh [feature]` |
| 10 | Verification | `coverage-verification-reviewer` | `verify_verification.sh [feature]` |
| 11 | Gardening | `doc-gardener` | (Conclusion / Cleanup) |

## Quality & Coverage Policies
1. **Code Review (Gate 8)**: Reviewed by the `android-code-reviewer` agent. Assesses clean architecture constraints and ANR risks.
2. **QA (Gate 9)**: Requires a populated `test_case_register.md`. By default, performs an automated `ConnectedAndroidTest` suite unless specifically overridden for pure-manual QA in `qa_config.json`.
3. **Verification (Gate 10)**: Triggers test coverage reporting (e.g., Kover). Set `VERIFY_VERIFICATION_REQUIRES_QA=1` so Gate 10 requires Gate 9. Ensure `KOVER_EXCLUDE_PACKAGE_PREFIXES` matches `walkthrough.md`. 
    - **First Frame Path Check**: Conduct a specific walkthrough to verify UI behavior during initial data loading (simulating network delay). Ensure the "Loading" state is correct and the transition to the first content frame is seamless without "Always Loading" deadlocks.
    - If thresholds are skipped, it must be documented via ADR.
